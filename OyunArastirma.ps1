function Read-SteamValue([string]$document,[string]$key) {
    $match=[regex]::Match($document,'(?im)^\s*"'+[regex]::Escape($key)+'"\s+"((?:\\.|[^"\\])*)"')
    if ($match.Success) { $match.Groups[1].Value.Replace('\\','\').Replace('\"','"') }
}

function Get-SteamRoot {
    $keys=@('HKCU:\Software\Valve\Steam','HKLM:\SOFTWARE\WOW6432Node\Valve\Steam','HKLM:\SOFTWARE\Valve\Steam')
    foreach ($key in $keys) {
        $record=Get-ItemProperty -LiteralPath $key -ErrorAction SilentlyContinue
        foreach ($candidate in @($record.SteamPath,$record.InstallPath)) {
            if ($candidate -and (Test-Path -LiteralPath ([IO.Path]::Combine($candidate,'steamapps')) -PathType Container)) {
                return [IO.Path]::GetFullPath($candidate)
            }
        }
    }
    $programs=[Environment]::GetFolderPath([Environment+SpecialFolder]::ProgramFilesX86)
    if ($programs) {
        $candidate=Join-Path $programs 'Steam'
        if (Test-Path -LiteralPath ([IO.Path]::Combine($candidate,'steamapps')) -PathType Container) { $candidate }
    }
}

function Get-SteamGames([string]$steamRoot) {
    if (-not $steamRoot) { return }
    $libraries=[Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
    $null=$libraries.Add($steamRoot)
    $inventory=Join-Path $steamRoot 'steamapps\libraryfolders.vdf'
    if (Test-Path -LiteralPath $inventory -PathType Leaf) {
        try {
            $document=[IO.File]::ReadAllText($inventory)
            foreach ($path in [regex]::Matches($document,'(?im)^\s*"path"\s+"((?:\\.|[^"\\])*)"')) {
                $null=$libraries.Add($path.Groups[1].Value.Replace('\\','\'))
            }
        } catch [IO.IOException] { }
    }
    $seen=[Collections.Generic.HashSet[string]]::new()
    foreach ($library in $libraries) {
        if (-not [IO.Path]::IsPathRooted($library)) { continue }
        $steamapps=[IO.Path]::Combine($library,'steamapps')
        if (-not [IO.Directory]::Exists($steamapps)) { continue }
        foreach ($manifest in (Get-ChildItem -LiteralPath $steamapps -Filter 'appmanifest_*.acf' -File -ErrorAction SilentlyContinue)) {
            try {
                $document=[IO.File]::ReadAllText($manifest.FullName)
                $id=Read-SteamValue $document 'appid'
                $name=Read-SteamValue $document 'name'
                $folder=Read-SteamValue $document 'installdir'
                if ($id -notmatch '^\d+$' -or $id -eq '228980' -or -not $name -or -not $folder -or
                    $folder -in '.','..' -or $folder -match '[\\/:]') { continue }
                $gamePath=Join-Path $steamapps ('common\'+$folder)
                if ((Test-Path -LiteralPath $gamePath -PathType Container) -and $seen.Add($id)) {
                    [pscustomobject]@{ Name=$name; Platform='Steam'; Path=$gamePath; SteamId=$id }
                }
            } catch [IO.IOException] { }
        }
    }
}

function Get-InstalledGames {
    Get-SteamGames (Get-SteamRoot)
    $epic=Join-Path ([Environment]::GetFolderPath([Environment+SpecialFolder]::CommonApplicationData)) 'Epic\EpicGamesLauncher\Data\Manifests'
    foreach ($manifest in (Get-ChildItem -LiteralPath $epic -Filter '*.item' -File -ErrorAction SilentlyContinue)) {
        try {
            $game=[IO.File]::ReadAllText($manifest.FullName) | ConvertFrom-Json
            if ($game.DisplayName -and $game.InstallLocation -and $game.LaunchExecutable -and -not $game.bIsIncompleteInstall -and
                (Test-Path -LiteralPath $game.InstallLocation -PathType Container)) {
                [pscustomobject]@{ Name=$game.DisplayName; Platform='Epic'; Path=$game.InstallLocation; SteamId=$null }
            }
        } catch { continue }
    }
    foreach ($key in 'HKLM:\SOFTWARE\WOW6432Node\GOG.com\Games','HKLM:\SOFTWARE\GOG.com\Games') {
        foreach ($item in (Get-ChildItem -LiteralPath $key -ErrorAction SilentlyContinue)) {
            $game=Get-ItemProperty -LiteralPath $item.PSPath -ErrorAction SilentlyContinue
            if ($game.gameName -and $game.path -and (Test-Path -LiteralPath $game.path -PathType Container)) {
                [pscustomobject]@{ Name=$game.gameName; Platform='GOG'; Path=$game.path; SteamId=$null }
            }
        }
    }
}

function Read-SteamLanguage([string]$json,[string]$id) {
    $record=(ConvertFrom-Json -InputObject $json).PSObject.Properties[$id]
    if (-not $record -or -not $record.Value.success -or -not $record.Value.data.supported_languages) {
        return 'Steam dil bilgisi alınamadı.'
    }
    $languages=[Net.WebUtility]::HtmlDecode(($record.Value.data.supported_languages -replace '<[^>]+>',' '))
    if ($languages -match '\b(?:Turkish|Türkçe)\b') { 'Steam dil listesinde Türkçe var.' }
    else { 'Steam dil listesinde Türkçe görünmüyor.' }
}

function Read-CommunityMatches([string]$json,[string]$gameName) {
    $results=ConvertFrom-Json -InputObject $json
    $gameKey=([ScreenTools]::Normalize($gameName) -replace ' ','')
    foreach ($repo in @($results.items)) {
        if (-not $repo) { continue }
        $name=([ScreenTools]::Normalize(($repo.name+' '+$repo.description)) -replace ' ','')
        $link=$null
        if (-not $name.Contains($gameKey) -or $name -notmatch 'turkish|turkce' -or
            -not [Uri]::TryCreate($repo.html_url,[UriKind]::Absolute,[ref]$link) -or
            $link.Scheme -ne 'https' -or $link.Host -ne 'github.com') { continue }
        [pscustomobject]@{ Label=$repo.full_name; Url=$link.AbsoluteUri }
    }
}

function Get-GameLinks($game) {
    if ($game.SteamId) {
        [pscustomobject]@{ Label='Steam mağazası ve dil tablosu'; Url=('https://store.steampowered.com/app/'+$game.SteamId+'/?l=turkish') }
    }
    if ($game.SteamId -eq '2057760' -or $game.Name -eq 'Esoteric Ebb') {
        [pscustomobject]@{ Label='Esoteric Ebb · KRANYEN topluluk çevirisi'; Url='https://github.com/KRANYEN/EsotericEbb-Turkce-Yama' }
        [pscustomobject]@{ Label='Averia Serif Libre · yazı tipi bilgisi'; Url='https://fonts.google.com/specimen/Averia+Serif+Libre' }
    }
    [pscustomobject]@{ Label='Türkçe yama için web araması'; Url=('https://www.google.com/search?q='+[Uri]::EscapeDataString('"'+$game.Name+'" Türkçe yama')) }
    [pscustomobject]@{ Label='Oyun fontu için web araması'; Url=('https://www.google.com/search?q='+[Uri]::EscapeDataString('"'+$game.Name+'" game font typeface')) }
}

function Show-GameResearch {
    param([Windows.Forms.Form]$owner,[switch]$SmokeTest)
    $dialog=[Windows.Forms.Form]::new()
    $dialog.Text='Kurulu oyunlar · Font ve çeviri araştırması'
    $dialog.StartPosition='CenterParent'
    $dialog.ClientSize=[Drawing.Size]::new(850,515)
    $dialog.FormBorderStyle='FixedDialog'
    $dialog.MaximizeBox=$false
    $dialog.Font=$owner.Font
    $list=Add-Control $dialog ([Windows.Forms.ListBox]::new()) '' 16 52 282 443
    $null=Add-Control $dialog ([Windows.Forms.Label]::new()) 'Kurulu oyunlar' 16 17 155 29
    $refresh=Add-Control $dialog ([Windows.Forms.Button]::new()) 'Yenile' 196 14 102 30
    $local=Add-Control $dialog ([Windows.Forms.Button]::new()) 'Yerel fontları tara' 319 14 175 32
    $online=Add-Control $dialog ([Windows.Forms.Button]::new()) 'İnternette ara' 503 14 165 32
    $detail=Add-Control $dialog ([Windows.Forms.TextBox]::new()) '' 319 67 515 199
    $detail.Multiline=$true
    $detail.ReadOnly=$true
    $detail.ScrollBars='Vertical'
    $null=Add-Control $dialog ([Windows.Forms.Label]::new()) 'Kaynaklar ve arama bağlantıları' 319 282 500 26
    $links=Add-Control $dialog ([Windows.Forms.ListBox]::new()) '' 319 312 515 137
    $open=Add-Control $dialog ([Windows.Forms.Button]::new()) 'Bağlantıyı aç' 319 460 170 33
    $note=Add-Control $dialog ([Windows.Forms.Label]::new()) 'İnternette ara, yalnızca seçilen oyunun adını ve Steam kimliğini kullanır.' 499 457 333 45
    $state=@{ Games=@(); Selected=$null; Links=@(); LocalTask=$null; WebTasks=@(); LocalText=''; WebText=''; Cache=@{}; ProjectLinks=@() }
    $http=[Net.Http.HttpClient]::new()
    $http.Timeout=[TimeSpan]::FromSeconds(7)
    $http.DefaultRequestHeaders.UserAgent.ParseAdd('OyunSozlugu/4.3')
    $timer=[Windows.Forms.Timer]::new()
    $timer.Interval=100

    function Render-GameResearch {
        $game=$state.Selected
        $local.Enabled=[bool]$game -and -not $state.LocalTask
        $online.Enabled=[bool]$game -and -not $state.WebTasks.Count
        $open.Enabled=$links.SelectedIndex -ge 0
        if ($game) {
            $detail.Text=@($game.Name,$game.Platform,$game.Path,'',$state.LocalText,'',$state.WebText) -join [Environment]::NewLine
        } else { $detail.Text='Steam, Epic Games ve GOG kurulumları listelenir.' }
    }
    function Refresh-GameLinks {
        $links.Items.Clear()
        $state.Links=@()
        if ($state.Selected) {
            $state.Links=@(@(Get-GameLinks $state.Selected)+@($state.ProjectLinks) | Sort-Object Url -Unique)
            foreach ($link in $state.Links) { [void]$links.Items.Add($link.Label) }
        }
        Render-GameResearch
    }
    function Load-ResearchGames {
        $state.Games=@(Get-InstalledGames | Sort-Object Name,Platform -Unique)
        $list.Items.Clear()
        foreach ($game in $state.Games) { [void]$list.Items.Add("$($game.Name)  [$($game.Platform)]") }
        if ($list.Items.Count) { $list.SelectedIndex=0 } else { Refresh-GameLinks }
    }

    $list.Add_SelectedIndexChanged({
        $state.Selected=if ($list.SelectedIndex -ge 0) { $state.Games[$list.SelectedIndex] }
        $state.LocalTask=$null
        if ($state.Cancel) { $state.Cancel.Cancel(); $state.Cancel.Dispose(); $state.Cancel=$null }
        $state.WebTasks=@()
        $state.LocalText='Yerel font taraması hazır.'
        $state.WebText=''
        $state.ProjectLinks=@()
        Refresh-GameLinks
    })
    $local.Add_Click({
        if (-not $state.Selected) { return }
        $state.LocalTask=[GameTypeface]::DiscoverAsync($state.Selected.Path)
        $state.LocalText='Font dosyaları ve Unity varlıkları taranıyor…'
        Render-GameResearch
    })
    $online.Add_Click({
        if (-not $state.Selected) { return }
        $key=$state.Selected.Platform+'|'+$state.Selected.Name
        if ($state.Cache.ContainsKey($key)) {
            $entry=$state.Cache[$key]
            $state.WebText=$entry.Text
            $state.ProjectLinks=$entry.Links
            Refresh-GameLinks
            return
        }

        $state.Cancel=[Threading.CancellationTokenSource]::new()
        $state.WebTasks=@(
            if ($state.Selected.SteamId) {
                $id=$state.Selected.SteamId
                $url='https://store.steampowered.com/api/appdetails?appids='+$id+'&l=english'
                @{ Kind='Steam'; Id=$id; Task=$http.GetAsync($url,$state.Cancel.Token) }
            }
            foreach ($term in 'Turkish','Türkçe') {
                $query='"'+($state.Selected.Name -replace '"','')+'" "'+$term+'" in:name,description,readme'
                $url='https://api.github.com/search/repositories?per_page=6&q='+[Uri]::EscapeDataString($query)
                @{ Kind='GitHub'; Task=$http.GetAsync($url,$state.Cancel.Token) }
            }
        )
        $state.WebText='İnternet kaynakları sorgulanıyor…'
        Render-GameResearch
    })
    $links.Add_SelectedIndexChanged({ $open.Enabled=$links.SelectedIndex -ge 0 })
    $openLink={
        if ($links.SelectedIndex -ge 0) { Start-Process -FilePath $state.Links[$links.SelectedIndex].Url }
    }
    $open.Add_Click($openLink)
    $links.Add_DoubleClick($openLink)
    $refresh.Add_Click({ Load-ResearchGames })
    $timer.Add_Tick({
        if ($state.LocalTask -and $state.LocalTask.IsCompleted) {
            try {
                $names=$state.LocalTask.GetAwaiter().GetResult()
                $state.LocalText=if ($names.Count) { 'Yerelde bulunan fontlar'+[Environment]::NewLine+($names -join [Environment]::NewLine) }
                else { 'Taranan dosyalarda font adı bulunamadı.' }
            } catch { $state.LocalText='Yerel tarama tamamlanamadı.' }
            $state.LocalTask=$null
            Render-GameResearch
        }
        if (-not $state.WebTasks.Count -or @($state.WebTasks | Where-Object { -not $_.Task.IsCompleted }).Count) { return }

        $steamText=''
        $githubSuccess=$false
        $matched=@(foreach ($request in $state.WebTasks) {
            $response=$null
            try {
                $response=$request.Task.GetAwaiter().GetResult()
                $null=$response.EnsureSuccessStatusCode()
                $json=$response.Content.ReadAsStringAsync().GetAwaiter().GetResult()
                if ($request.Kind -eq 'Steam') { $steamText=Read-SteamLanguage $json $request.Id }
                else {
                    Read-CommunityMatches $json $state.Selected.Name
                    $githubSuccess=$true
                }
            } catch {
                if ($request.Kind -eq 'Steam') { $steamText='Steam dil bilgisi alınamadı. Mağaza bağlantısı açık.' }
            } finally { if ($response) { $response.Dispose() } }
        })
        $state.ProjectLinks=@($matched | Sort-Object Url -Unique)
        $githubText=if (-not $githubSuccess) { 'GitHub sorgusu tamamlanamadı. Web arama bağlantıları açık.' }
        elseif ($state.ProjectLinks.Count) { "$($state.ProjectLinks.Count) olası Türkçe çeviri bağlantısı bulundu. Sürüm uyumluluğunu kaynak sayfasından kontrol et." }
        else { 'GitHub sorgusunda eşleşen Türkçe çeviri bulunamadı.' }
        $state.WebText=@($steamText,$githubText).Where({$_}) -join [Environment]::NewLine
        if ($githubSuccess) {
            $key=$state.Selected.Platform+'|'+$state.Selected.Name
            $state.Cache[$key]=@{ Text=$state.WebText; Links=$state.ProjectLinks }
        }
        $state.Cancel.Dispose()
        $state.Cancel=$null
        $state.WebTasks=@()
        Refresh-GameLinks
    })

    try {
        Load-ResearchGames
        if ($SmokeTest) {
            if ($list.Items.Count -lt 1 -or $links.Items.Count -lt 2 -or -not $local.Enabled -or -not $online.Enabled) {
                throw 'Game research window did not load its controls and sources.'
            }
            $dialog.Add_Shown({ $dialog.Close() })
        }
        $timer.Start()
        [void]$dialog.ShowDialog($owner)
    } finally {
        $timer.Dispose()
        if ($state.Cancel) { $state.Cancel.Cancel(); $state.Cancel.Dispose() }
        $http.Dispose()
        $dialog.Dispose()
    }
}