$panel=[Windows.Forms.Form]::new()
$panel.Text='Oyun Sözlüğü 5.1'
$panel.ClientSize=[Drawing.Size]::new(590,655)
$panel.StartPosition='CenterScreen'
$panel.FormBorderStyle='FixedDialog'
$panel.MaximizeBox=$false
$panel.Font=[Drawing.Font]::new('Segoe UI',10)
function Add-Control([Windows.Forms.Control]$parent,[Windows.Forms.Control]$control,[string]$label,[int]$x,[int]$y,[int]$w,[int]$h) {
    $control.Text=$label
    $control.SetBounds($x,$y,$w,$h)
    $parent.Controls.Add($control)
    $control
}
$null=Add-Control $panel ([Windows.Forms.Label]::new()) 'Oyun sözlüğü' 18 19 115 24
$profile=Add-Control $panel ([Windows.Forms.ComboBox]::new()) '' 135 16 430 30
$profile.DropDownStyle='DropDownList'
$profile.Items.AddRange($profiles)
$profile.SelectedItem=$settings.Profile
$hover=Add-Control $panel ([Windows.Forms.CheckBox]::new()) 'Fare metnin üzerindeyken otomatik çevir' 18 57 377 30
$hover.Checked=$settings.Hover
$toggleButton=Add-Control $panel ([Windows.Forms.Button]::new()) '' 404 55 161 34
$online=Add-Control $panel ([Windows.Forms.CheckBox]::new()) 'İnternetle tam metin çevirisi (OCR metni Google servisine gönderilir)' 18 145 548 26
$online.Checked=$settings.Online
$hotkey=Add-Control $panel ([Windows.Forms.Button]::new()) '' 18 98 220 36
$custom=Add-Control $panel ([Windows.Forms.Button]::new()) 'Kelimelerim…' 246 98 150 36
$import=Add-Control $panel ([Windows.Forms.Button]::new()) 'Sözlük ekle…' 404 98 161 36
$null=Add-Control $panel ([Windows.Forms.Label]::new()) 'Oyunu kenarlıksız pencerede aç. Çeviri için fareyi metnin üzerinde beklet.' 18 171 380 41
$researchButton=Add-Control $panel ([Windows.Forms.Button]::new()) 'Oyunları tara…' 404 174 161 34
$status=Add-Control $panel ([Windows.Forms.Label]::new()) '' 18 212 548 32
$null=Add-Control $panel ([Windows.Forms.Label]::new()) 'Son okunan kaynak metin' 18 469 545 26
$ocrLog=Add-Control $panel ([Windows.Forms.TextBox]::new()) '' 18 494 548 112
$ocrLog.Multiline=$true
$ocrLog.ReadOnly=$true
$ocrLog.ScrollBars='Vertical'

$footer=Add-Control $panel ([Windows.Forms.Label]::new()) '2026 < ChatGpt tarafından yapıldı. Herhangi bir sorumluluk kabul edilmemektedir. > M.D' 18 616 548 30
$footerFont=[Drawing.Font]::new('Segoe UI',8.5)
$footer.Font=$footerFont
$footer.TextAlign='MiddleCenter'

$appearance=Add-Control $panel ([Windows.Forms.GroupBox]::new()) 'Çeviri görünümü' 18 247 548 178
$null=Add-Control $appearance ([Windows.Forms.Label]::new()) 'Yerleşim' 13 28 116 25
$placement=Add-Control $appearance ([Windows.Forms.ComboBox]::new()) '' 132 24 401 28
$placement.DropDownStyle='DropDownList'
$placement.Items.AddRange(@('Metnin altında göster','Orijinal yazının üstünü kapat'))
$placement.SelectedIndex=[int]($settings.Placement -eq 'Replace')
$autoFont=Add-Control $appearance ([Windows.Forms.CheckBox]::new()) 'Oyun yazı tipi ve boyutu' 13 62 250 29
$autoFont.Checked=$settings.AutoFont
$fontButton=Add-Control $appearance ([Windows.Forms.Button]::new()) 'Yazı tipi seç…' 268 60 265 29
$autoColors=Add-Control $appearance ([Windows.Forms.CheckBox]::new()) 'Renkleri oyundan al' 13 99 250 29
$autoColors.Checked=$settings.AutoColors
$foregroundButton=Add-Control $appearance ([Windows.Forms.Button]::new()) 'Yazı rengi…' 268 97 128 29
$backgroundButton=Add-Control $appearance ([Windows.Forms.Button]::new()) 'Zemin rengi…' 405 97 128 29

$null=Add-Control $appearance ([Windows.Forms.Label]::new()) 'Çeviri boyutu (%)' 13 141 132 25
$scaleBox=Add-Control $appearance ([Windows.Forms.NumericUpDown]::new()) '' 150 138 80 29
$scaleBox.Minimum=60
$scaleBox.Maximum=200
$scaleBox.Increment=10
$scaleBox.Value=$settings.Scale
$null=Add-Control $appearance ([Windows.Forms.Label]::new()) 'Ctrl + PgUp / PgDn' 250 141 269 25
$toggleSounds=Add-Control $panel ([Windows.Forms.CheckBox]::new()) 'Açma ve kapama sesi' 18 433 263 29
$toggleSounds.Checked=$settings.ToggleSounds
$startup=Add-Control $panel ([Windows.Forms.CheckBox]::new()) 'Windows ile başlat' 304 433 260 29
$startupPath=Get-OyunStartupPath
$startup.Checked=[bool]($startupPath -and (Test-Path -LiteralPath $startupPath -PathType Leaf))
$startup.Enabled=[bool]$startupPath

$panel.ClientSize=[Drawing.Size]::new(590,718)
$panel.BackColor=[Drawing.ColorTranslator]::FromHtml('#F1F5FA')
$panel.ForeColor=[Drawing.ColorTranslator]::FromHtml('#152442')
$navy=[Drawing.ColorTranslator]::FromHtml('#06063B')
$mint=[Drawing.ColorTranslator]::FromHtml('#49F4CE')
foreach ($ctrl in $panel.Controls) { $ctrl.Top+=62 }
$banner=Add-Control $panel ([Windows.Forms.Panel]::new()) '' 0 0 590 60
$banner.BackColor=$navy
$logo=Add-Control $banner ([Windows.Forms.PictureBox]::new()) '' 14 7 46 46
$logo.Image=[Drawing.Image]::FromFile((Join-Path $PSScriptRoot 'Simge.png'))
$logo.SizeMode='Zoom'
$title=Add-Control $banner ([Windows.Forms.Label]::new()) 'Oyun Sözlüğü' 68 10 250 40
$titleFont=[Drawing.Font]::new('Segoe UI Semibold',16)
$title.Font=$titleFont
$title.ForeColor=[Drawing.Color]::White
$title.TextAlign='MiddleLeft'
$badge=Add-Control $banner ([Windows.Forms.Label]::new()) 'EN  →  TR     /     5.1' 370 12 195 36
$badge.ForeColor=$mint
$badge.TextAlign='MiddleRight'
foreach ($ctrl in $panel.Controls) { if ($ctrl -ne $banner) { $ctrl.Top+=48 } }
$panel.ClientSize=[Drawing.Size]::new(590,766)
$null=Add-Control $panel ([Windows.Forms.Label]::new()) 'Kaynak / OCR' 18 77 111 25
$sourceBox=Add-Control $panel ([Windows.Forms.ComboBox]::new()) '' 135 72 165 30
$sourceBox.DropDownStyle='DropDownList'
$sourceBox.FlatStyle='Flat'
$null=Add-Control $panel ([Windows.Forms.Label]::new()) 'Hedef' 316 77 60 25
$targetBox=Add-Control $panel ([Windows.Forms.ComboBox]::new()) '' 380 72 185 30
$targetBox.DropDownStyle='DropDownList'
$targetBox.FlatStyle='Flat'
$sourceCodes=@('auto')+@($translationLanguages.Keys)
$targetCodes=@($translationLanguages.Keys)
$sourceBox.Items.Add('Otomatik (Latin)') | Out-Null
foreach ($code in $targetCodes) {
    $sourceBox.Items.Add($translationLanguages[$code]) | Out-Null
    $targetBox.Items.Add($translationLanguages[$code]) | Out-Null
}
$sourceBox.SelectedIndex=[array]::IndexOf($sourceCodes,$settings.SourceLanguage)
$targetBox.SelectedIndex=[array]::IndexOf($targetCodes,$settings.TargetLanguage)
foreach ($ctrl in $panel.Controls) { if ($ctrl.Top -ge 110) { $ctrl.Top+=44 } }
$panel.ClientSize=[Drawing.Size]::new(590,810)
$null=Add-Control $panel ([Windows.Forms.Label]::new()) 'Tarama modu' 18 120 115 25
$scanMode=Add-Control $panel ([Windows.Forms.ComboBox]::new()) '' 135 115 430 30
$scanMode.DropDownStyle='DropDownList'
$scanMode.FlatStyle='Flat'
$scanModes=@('Auto','Pointer','Center','Subtitle','Right')
$scanMode.Items.AddRange(@('Otomatik (imleç veya nişangâh)','Fare imleci','Nişangâh / ekran merkezi','Altyazı / ekran altı','Sağ panel'))
$scanMode.SelectedIndex=[array]::IndexOf($scanModes,$settings.ScanMode)
$appearance.BackColor=[Drawing.Color]::White
$appearance.ForeColor=$panel.ForeColor
$profile.FlatStyle='Flat'
$placement.FlatStyle='Flat'
$ocrLog.BorderStyle='FixedSingle'
$ocrLog.BackColor=[Drawing.Color]::White
$ocrLog.ForeColor=$panel.ForeColor
$ocrLog.Height=85
$footer.ForeColor=[Drawing.Color]::SlateGray
$status.BackColor=[Drawing.ColorTranslator]::FromHtml('#D6F5EE')
$status.ForeColor=[Drawing.ColorTranslator]::FromHtml('#07594F')
$status.TextAlign='MiddleLeft'
$status.Padding=[Windows.Forms.Padding]::new(8,0,4,0)
$remember=Add-Control $panel ([Windows.Forms.CheckBox]::new()) 'Çevirileri sonraki açılışlar için hatırla' 18 735 334 31
$remember.Checked=$settings.Remember
$forget=Add-Control $panel ([Windows.Forms.Button]::new()) 'Belleği temizle' 404 737 161 29
$remember.Add_CheckedChanged({
    $settings.Remember=$remember.Checked
    Reset-TranslationView
    Open-Memory
})
$forget.Add_Click({
    Reset-TranslationView
    $cache.Clear()
    $history.Clear()
    $script:lastOcr=$null
    $script:lastPixels=$null
    try { [IO.File]::Delete($memoryPath); $status.Text='Çeviri belleği temizlendi.' }
    catch { $status.Text='Bellek dosyası silinemedi.' }
})
foreach ($button in @($hotkey,$custom,$import,$toggleButton,$researchButton,$fontButton,$foregroundButton,$backgroundButton,$forget)) {
    $button.FlatStyle='Flat'
    $button.FlatAppearance.BorderColor=[Drawing.ColorTranslator]::FromHtml('#C7D5E7')
    $button.BackColor=[Drawing.Color]::White
    $button.Cursor=[Windows.Forms.Cursors]::Hand
}
$toggleButton.BackColor=$mint
$hotkey.BackColor=$navy
$hotkey.ForeColor=[Drawing.Color]::White
$tray=[Windows.Forms.NotifyIcon]::new()
$tray.Text='Oyun Sözlüğü'
$appIcon=[Drawing.Icon]::new((Join-Path $PSScriptRoot 'Oyun.ico'),32,32)
$panel.Icon=$appIcon
$tray.Icon=$appIcon
$trayMenu=[Windows.Forms.ContextMenuStrip]::new()
$trayOpen=$trayMenu.Items.Add('Ayarları aç')
$trayExit=$trayMenu.Items.Add('Çıkış')
$tray.ContextMenuStrip=$trayMenu
$script:restoringFromTray=$false
$restoreWindow={
    $script:restoringFromTray=$true
    try {
        $panel.Show()
        $panel.WindowState='Normal'
        $panel.Activate()
        $tray.Visible=$false
    } finally {
        $script:restoringFromTray=$false
    }
}
$trayOpen.Add_Click($restoreWindow)
$tray.Add_DoubleClick($restoreWindow)
$trayExit.Add_Click({ $panel.Close() })
$panel.Add_Resize({
    if (-not $script:restoringFromTray -and $panel.WindowState -eq 'Minimized') {
        $tray.Visible=$true
        $panel.Hide()
    }
})
$panel.Add_FormClosed({ $tray.Visible=$false })

$overlay=[InlineOverlay]::new()
$listener=[GlobalShortcut]::new()
$toggleListener=[GlobalShortcut]::new()
$largerListener=[GlobalShortcut]::new()
$smallerListener=[GlobalShortcut]::new()
$timer=[Windows.Forms.Timer]::new()
$timer.Interval=15
$expiry=[Windows.Forms.Timer]::new()
$expiry.Interval=9500
$expiry.Add_Tick({ $overlay.Hide(); $script:choiceRefresh=$null; $expiry.Stop() })
$script:lastPoint=[Windows.Forms.Cursor]::Position
$script:nextFixedScan=[DateTime]::MinValue
$script:previousFixed=$false
$script:fixedWindow=[IntPtr]::Zero
$script:stationary=0
$script:attempts=0
$script:editing=$false
$script:active=$false
$script:tracking=$false
$script:shownBounds=[Drawing.Rectangle]::Empty
$script:pending=$null
$script:clickPaused=$false
$script:resumeManual=$false
$script:lastTranslation=$null
$script:choiceIndex=-1
$script:choiceRefresh=$null
$cache=[Collections.Generic.Dictionary[string,object]]::new([StringComparer]::Ordinal)
[Net.ServicePointManager]::DefaultConnectionLimit=8
$script:client=[Net.Http.HttpClient]::new()
$client.Timeout=[TimeSpan]::FromSeconds(5)

function Key-Name([int]$modifiers,[int]$key) {
    $parts=@()
    if ($modifiers -band 2) { $parts+='Ctrl' }
    if ($modifiers -band 1) { $parts+='Alt' }
    if ($modifiers -band 4) { $parts+='Shift' }
    $parts+=(([Windows.Forms.Keys]$key).ToString() -replace '^D(?=\d$)','')
    $parts -join ' + '
}
function Update-Status {
    $badge.Text=('{0} → {1}  /  5.1' -f $settings.SourceLanguage.ToUpperInvariant(),$settings.TargetLanguage.ToUpperInvariant())
    $custom.Enabled=Test-EnglishTurkishDictionary
    $import.Enabled=Test-EnglishTurkishDictionary
    $mode=if ($online.Checked) { 'Tam metin çevirisi etkin.' } else { 'Çevrimdışı sözlük etkin.' }
    $hoverState=if ($hover.Checked) { 'Otomatik tarama açık.' } else { 'Otomatik tarama kapalı.' }
    $status.Text=if (Test-SameLanguage $settings.SourceLanguage $settings.TargetLanguage) { 'Kaynak ve hedef aynı. Çeviri yapılmayacak.' } else { "$hoverState $mode" }
}

function Stop-PendingTranslation {
    if (-not $script:pending) { return }
    $script:pending.Cancel.Cancel()
    $script:pending.Cancel.Dispose()
    $script:pending=$null
}

function Get-GameAppearance([string]$process=[ScreenTools]::ForegroundProcess()) {
    if ($process -match '(?i)car.?flipp') { return 'Car Flipper' }
    if ($process -match '(?i)esoteric.?ebb') { return 'Esoteric Ebb' }
    if ($process -match '(?i)^bg3|baldur') { return "Baldur's Gate 3" }
    if ($process -match '(?i)zero.?parades') { return 'Zero Parades' }
    if ($settings.Profile -eq 'Car Flipper') { return 'Car Flipper' }
    'Generic'
}
function Get-CapturedStyle([Drawing.Bitmap]$bitmap,[Drawing.Rectangle]$capture,[Drawing.Rectangle]$bounds,[string]$text='') {
    $local=[Drawing.Rectangle]::new($bounds.X-$capture.X,$bounds.Y-$capture.Y,$bounds.Width,$bounds.Height)
    $palette=$null
    if ($settings.AutoColors) {
        try { $palette=[GamePalette]::Sample($bitmap,$local) }
        catch [System.Management.Automation.MethodInvocationException] { $palette=$null }
    }
    @{ Height=$bounds.Height; Width=$bounds.Width; Text=$text; Game=$script:appearanceGame; Palette=$palette }
}

$gameFontReady=$false
if ($env:ProgramFiles) {
    $programsX86=[Environment]::GetFolderPath([Environment+SpecialFolder]::ProgramFilesX86)
    if ($programsX86) {
        $gameAsset=Join-Path $programsX86 'Steam\steamapps\common\Esoteric Ebb\Esoteric Ebb_Data\sharedassets0.assets'
        $gameFontReady=[GameTypeface]::TryLoad($gameAsset)
    }
}

function Get-BlockSamples($block,[Drawing.Bitmap]$image,[Drawing.Rectangle]$capture) {
    if ($block.Items) {
        foreach ($item in $block.Items) { Get-CapturedStyle $image $capture $item.SampleBounds $item.SampleText }
    } else {
        Get-CapturedStyle $image $capture $block.SampleBounds $block.SampleText
    }
}

function Get-OverlayStyle($sample) {
    $style=[OverlayStyle]::new()
    if ($settings.AutoFont -and $sample) {
        $style=[GameTypeface]::Estimate([string]$sample.Text,[int]$sample.Width,[int]$sample.Height,[string]$sample.Game,[bool]$gameFontReady)
    } else {
        $style.Family=$settings.FontFamily
        $style.Size=[single]($settings.FontSize*$panel.DeviceDpi/72.0)
        $style.Weight=[Drawing.FontStyle]$settings.FontStyle
    }
    $style.UserScale=[single]($settings.Scale/100.0)
    $style.Size=[single]($style.Size*$style.UserScale)
    $style.Foreground=[Drawing.Color]::FromArgb($settings.TextColor)
    $style.Background=[Drawing.Color]::FromArgb($settings.BoxColor)
    if ($settings.AutoColors -and $sample.Palette) {
        $style.Foreground=$sample.Palette.Foreground
        $style.Background=$sample.Palette.Background
    }
    $style
}

function Update-ClickPause([Drawing.Point]$point,[bool]$pressed,[DateTime]$now) {
    if ($pressed) {
        $inside=($overlay.Visible -or $script:choiceRefresh) -and ($script:shownBounds.Contains($point) -or $overlay.Bounds.Contains($point))
        $pendingInside=$script:pending -and $script:pending.Block.Bounds.Contains($point)
        if ($inside -or $pendingInside) {
            $script:resumeManual=($inside -and -not $script:tracking) -or ($pendingInside -and $script:pending.Manual)
            $script:clickPaused=$true
            $script:choiceRefresh=$null
            $overlay.Hide()
            $expiry.Stop()
            Stop-PendingTranslation
        }
        if ($script:clickPaused) { $script:clickUntil=$now.AddMilliseconds(180) }
        return $true
    }
    if (-not $script:clickPaused) { return $false }
    if ($now -lt $script:clickUntil) { return $true }

    $script:clickPaused=$false
    $script:attempts=0
    $script:stationary=0
    $script:lastPoint=$point
    $manual=$script:resumeManual
    $script:resumeManual=$false
    if ($manual -and -not $script:editing -and (-not $panel.Visible -or -not $panel.Bounds.Contains($point))) {
        Scan-At $point $true
        return $true
    }
    return $false
}

function Invoke-ToggleSound([bool]$enabled) {
    if (-not $settings.ToggleSounds -or $UiTest) { return }
    $player=if ($enabled) { $soundOn } else { $soundOff }
    if ($player) { try { $player.Play() } catch [System.Exception] {} }
}

function New-TogglePlayer([string]$name,[string]$windowsSound) {
    $file=Join-Path $PSScriptRoot ('Sounds\'+$name)
    if (-not (Test-Path -LiteralPath $file -PathType Leaf)) {
        $file=Join-Path $env:WINDIR ('Media\'+$windowsSound)
    }
    if (Test-Path -LiteralPath $file -PathType Leaf) {
        $player=[Media.SoundPlayer]::new($file)
        try {
            $player.LoadAsync()
            return $player
        } catch {
            $player.Dispose()
        }
    }
}

$soundOn=New-TogglePlayer 'Ac.wav' 'Windows Navigation Start.wav'
$soundOff=New-TogglePlayer 'Kapat.wav' 'Windows Menu Command.wav'
function Show-Translation($result,$screen,[bool]$manual,[bool]$block) {
    $script:tracking=-not $manual
    $script:choiceRefresh=$null
    $script:shownBounds=if ($result.TriggerBounds) { $result.TriggerBounds } else { $result.Bounds }
    $script:lastTranslation=@{ Result=$result; Screen=$screen; Manual=$manual; IsBlock=$block }
    $below=$settings.Placement -eq 'Below'
    $anchor=$result.Bounds
    if ($below -and $result.TriggerBounds -and $result.TriggerBounds.Bottom -gt $anchor.Bottom) {
        $anchor.Offset(0,$result.TriggerBounds.Bottom-$anchor.Bottom)
    }
    $style=Get-OverlayStyle $result.Sample
    if ($result.Colors) {
        $parts=[string[]]@($result.Colors | ForEach-Object { $_.Text })
        $colors=[Drawing.Color[]]@($result.Colors | ForEach-Object { $_.Color })
        $overlay.Place($result.Text,$anchor,$screen,$below,$style,$parts,$colors)
    } else {
        $overlay.Place($result.Text,$anchor,$screen,$below,$style)
    }
    $script:displayedText=@([ScreenTools]::Normalize($result.Text))
    $script:displayedBounds=$overlay.Bounds
    if ($manual) { $expiry.Start() }
    $status.Text=if ($block) { 'Tam metin çevrildi.' } else { "$($result.Source) → $($result.Text)" }
}

function Show-BlockTranslation($block,$translation,$samples,$screen,[bool]$manual,$plan,[switch]$Refresh) {
    if (-not $block.Items) {
        $colored=$null
        $plain=$translation
        if ($translation -isnot [string] -and $plan) {
            $colored=@(foreach ($part in $translation) {
                @{ Text=$part.Text; Color=$plan.Runs[$part.Index].Color }
            })
            $plain=($colored | ForEach-Object { $_.Text }) -join ' '
        } elseif ($plan -and $samples.Palette) {
            $colored=@(Get-KnownColorHighlight $translation $plan $plan.BaseColor)
        }
        Show-Translation @{ Text=$plain; Bounds=$block.Bounds; TriggerBounds=$block.TriggerBounds; Sample=$samples; Colors=$colored } $screen $manual $true
        return
    }
    $text=for ($i=0; $i -lt $block.Items.Count; $i++) {
        if ($block.IsTypography) { [string]$translation[$i] } else { "$($block.Items[$i].Number). $($translation[$i])" }
    }
    if (-not $Refresh) {
        $script:choiceRefresh=$null
        $script:choiceIndex=Get-ChoiceIndex $block ([Windows.Forms.Cursor]::Position)
    }
    $styles=for ($i=0; $i -lt $samples.Count; $i++) {
        $style=Get-OverlayStyle $samples[$i]
        if (-not $block.IsTypography -and -not $settings.AutoColors -and $i -eq $script:choiceIndex) {
            $style.Foreground=[Windows.Forms.ControlPaint]::LightLight($style.Foreground)
        }
        $style
    }
    $anchors=foreach ($item in $block.Items) { $item.Bounds }
    $script:tracking=-not $manual
    $script:shownBounds=$block.Bounds
    $script:lastTranslation=@{ Block=$block; Translation=$translation; Samples=$samples; Screen=$screen; Manual=$manual }
    $overlay.PlaceList([string[]]$text,[Drawing.Rectangle[]]$anchors,$screen,($settings.Placement -eq 'Below'),[OverlayStyle[]]$styles,[bool]$block.IsTypography)
    $script:displayedText=@([ScreenTools]::Normalize(($text -join ' ')))+@($translation | ForEach-Object { [ScreenTools]::Normalize($_) })
    $script:displayedBounds=$overlay.Bounds
    if ($manual -and -not $Refresh) { $expiry.Start() }
    $status.Text=if ($block.IsTypography) { 'Metinler kendi boyutlarında çevrildi.' } else { "$($block.Items.Count) diyalog seçeneği çevrildi." }
}

function Get-ChoiceIndex($block,[Drawing.Point]$point) {
    if (-not ([Drawing.Rectangle]::Inflate($block.Bounds,10,6).Contains($point))) { return -1 }
    for ($i=$block.Items.Count-1; $i -ge 0; $i--) {
        if ($point.Y -ge $block.Items[$i].Bounds.Top-4) { return $i }
    }
    -1
}

function Update-ChoiceHighlight([Drawing.Point]$point,[DateTime]$now) {
    $last=$script:lastTranslation
    if ($last.Block.IsTypography -or -not $last.Block.Items -or (-not $overlay.Visible -and -not $script:choiceRefresh)) { return $false }
    $index=Get-ChoiceIndex $last.Block $point
    if ($index -lt 0 -and $script:tracking) {
        if ($script:choiceRefresh) {
            $script:choiceRefresh=$null
            $script:attempts=0
            $script:stationary=0
        }
        return $false
    }
    if ($index -ne $script:choiceIndex) {
        $script:choiceIndex=$index
        if (-not $settings.AutoColors) {
            Show-BlockTranslation $last.Block $last.Translation $last.Samples $last.Screen $last.Manual -Refresh
            return $true
        }
        $script:choiceRefresh=$now.AddMilliseconds(55)
        if ($overlay.Visible -and $overlay.Bounds.IntersectsWith($last.Block.Bounds)) { $overlay.Hide() }
        return $true
    }
    if (-not $script:choiceRefresh) { return $false }
    if ($now -lt $script:choiceRefresh) { return $true }
    $script:choiceRefresh=$null

    $capture=[Drawing.Rectangle]::Inflate($last.Block.Bounds,5,5)
    $screen=[Windows.Forms.Screen]::FromRectangle($last.Block.Bounds).Bounds
    $capture=[Drawing.Rectangle]::Intersect($capture,$screen)
    $image=$null
    $graphics=$null
    $samples=$last.Samples
    try {
        $image=[Drawing.Bitmap]::new($capture.Width,$capture.Height)
        $graphics=[Drawing.Graphics]::FromImage($image)
        $graphics.CopyFromScreen($capture.Location,[Drawing.Point]::Empty,$capture.Size)
        $samples=@(Get-BlockSamples $last.Block $image $capture)
    } catch {
        $samples=$last.Samples
    } finally {
        if ($graphics) { $graphics.Dispose() }
        if ($image) { $image.Dispose() }
    }
    Show-BlockTranslation $last.Block $last.Translation $samples $last.Screen $last.Manual -Refresh
    return $true
}

function Start-TranslationRequest([string]$text,$cancel) {
    $url='https://translate.googleapis.com/translate_a/single?client=gtx&sl=auto&tl='+[Uri]::EscapeDataString($settings.TargetLanguage)+'&dt=t&q='+[Uri]::EscapeDataString($text)
    $client.GetAsync($url,$cancel.Token)
}

function Get-TranslationResult($task) {
    $response=$task.GetAwaiter().GetResult()
    try {
        if ([int]$response.StatusCode -eq 429) { throw [InvalidOperationException]::new('İstek sınırı') }
        $null=$response.EnsureSuccessStatusCode()
        Convert-TranslationResponse ($response.Content.ReadAsStringAsync().GetAwaiter().GetResult()) $settings.TargetLanguage
    } finally { $response.Dispose() }
}

function Start-PersonalTermFallback($pending) {
    $texts=if ($pending.Block.Items) { $pending.Block.Items | ForEach-Object { $_.Text } } else { $pending.Block.Text }
    $requests=[Collections.Generic.Dictionary[string,object]]::new([StringComparer]::Ordinal)
    $pending.Results=[Collections.Generic.Dictionary[string,string]]::new([StringComparer]::Ordinal)
    $pending.Fallback=@(foreach ($text in $texts) {
        $parts=@(Get-PersonalFallbackParts $text $pending.Heading)
        foreach ($part in $parts) {
            if ($part.Core -and -not $requests.ContainsKey($part.Core) -and -not $pending.Results.ContainsKey($part.Core)) {
                $sectionKey='Section:'+$part.Core
                $known=if ($pending.Block.IsTypography) { $script:terms[[ScreenTools]::Normalize($part.Core)] }
                if ($known) { $pending.Results[$part.Core]=$known }
                elseif ($pending.Block.IsTypography -and $cache.ContainsKey($sectionKey)) { $pending.Results[$part.Core]=[string]$cache[$sectionKey] }
                else { $requests[$part.Core]=Start-TranslationRequest $part.Core $pending.Cancel }
            }
        }
        @{ Parts=$parts }
    })
    $pending.Requests=$requests
    $pending.Task=if ($requests.Count) { [Threading.Tasks.Task]::WhenAll([Threading.Tasks.Task[]]@($requests.Values)) } else { [Threading.Tasks.Task]::FromResult($true) }
    $script:pending=$pending
}

function Complete-PersonalTermFallback($pending) {
    $results=$pending.Results
    foreach ($key in $pending.Requests.Keys) {
        try { $results[$key]=Get-TranslationResult $pending.Requests[$key] }
        catch {
            if ($pending.Block.IsTypography -and $_.Exception.Message -eq 'AlreadyTargetLanguage') { $results[$key]=$key }
            else { throw }
        }
        if ($pending.Block.IsTypography) { $cache['Section:'+$key]=$results[$key] }
    }
    foreach ($scope in $pending.Fallback) {
        $text=foreach ($part in $scope.Parts) {
            if ($part.ContainsKey('Fixed')) { $part.Fixed }
            else { $part.Before+$results[$part.Core]+$part.After }
        }
        $text -join ''
    }
}

function Get-ScanContext {
    $window=[ScreenTools]::ForegroundWindow()
    $mode=$settings.ScanMode
    if ($mode -eq 'Auto') { $mode=if ([ScreenTools]::CursorVisible()) { 'Pointer' } else { 'Center' } }
    $fixed=$mode -ne 'Pointer'
    $area=if ($fixed) { [ScreenTools]::ForegroundArea($window) }
    $point=if ($fixed) { [ScreenTools]::ScanAnchor($area,$mode) } else { [Windows.Forms.Cursor]::Position }
    $radius=if ($fixed) { [int][Math]::Min(360,[Math]::Max(120,$area.Height*0.29)) } else { 24 }
    @{ Point=$point; Fixed=$fixed; Window=$window; Mode=$mode; Radius=$radius }
}
function Complete-PendingTranslation([Drawing.Point]$point) {
    $pending=$script:pending
    if (-not $pending) { return }
    $trigger=if ($pending.Block.TriggerBounds) { $pending.Block.TriggerBounds } else { $pending.Block.Bounds }
    if ($pending.Context -and $pending.Context.Fixed) {
        if ([ScreenTools]::ForegroundWindow() -ne $pending.Context.Window) { Stop-PendingTranslation; return }
        $trigger=[Drawing.Rectangle]::new($pending.Context.Point.X,$pending.Context.Point.Y,1,1)
    }
    if (-not $pending.Manual -and [ScreenTools]::Distance($trigger,$point) -gt 24) {
        Stop-PendingTranslation
        return
    }
    if (-not $pending.Task.IsCompleted) { return }
    $script:pending=$null
    try {
        if ($pending.Prefix) {
            $body=Get-TranslationResult $pending.Task
            if ($pending.Plan) {
                $translated=@(@{Text=$pending.Prefix; Index=0},@{Text=$body; Index=1})
            } else { $translated=$pending.Prefix+' '+$body }
        } elseif ($pending.Fallback) {
            $translated=@(Complete-PersonalTermFallback $pending)
            if (-not $pending.Block.Items) { $translated=$translated -join '' }
        } else {
            $reply=Get-TranslationResult $pending.Task
            $translated=Restore-PersonalTerms $reply $pending.Personal
            if ($pending.Personal -and -not $translated) {
                Start-PersonalTermFallback $pending
                return
            }
            if ($pending.Plan -and -not $pending.PlainRetry) {
                $mapped=@(Read-ColoredTranslation $translated $pending.Plan.Runs.Count)
                if ($mapped.Count) { $translated=$mapped }
                else {
                    $pending.PlainRetry=$true
                    $pending.Personal=$pending.PlainPersonal
                    $plain=if ($pending.Personal) { $pending.Personal.Text } else { $pending.Block.Text }
                    if (-not $pending.Personal) { $pending.Key=$pending.Block.Text }
                    $pending.Task=Start-TranslationRequest $plain $pending.Cancel
                    $script:pending=$pending
                    return
                }
            }
            if ($pending.Block.Items) {
                $translated=@(Get-TranslatedChoices $translated $pending.Block.Items)
                if (-not $translated.Count) {
                    Start-PersonalTermFallback $pending
                    return
                }
            }
        }
    } catch {
        $status.Text=if ($_.Exception.Message -eq 'AlreadyTargetLanguage') {
            'Metin zaten hedef dilde. Çeviri atlandı.'
        } elseif ($_.Exception.Message -eq 'İstek sınırı') {
            'Çeviri servisi istek sınırına ulaştı. Biraz sonra yeniden dene.'
        } else {
            'Tam metin çevrilemedi. Bağlantıyı kontrol edip tekrar tara.'
        }
        return
    } finally {
        if (-not $script:pending) { $pending.Cancel.Dispose() }
    }

    if ($pending.Block.IsTypography) {
        $hasChange=$false
        for ($i=0;$i -lt $pending.Block.Items.Count;$i++) {
            if ([ScreenTools]::Normalize($translated[$i]) -ne [ScreenTools]::Normalize($pending.Block.Items[$i].Text)) { $hasChange=$true; break }
        }
        if (-not $hasChange) { $status.Text='Metin zaten hedef dilde. Çeviri atlandı.'; return }
    }
    if ($cache.Count -ge 1500) { foreach ($old in @($cache.Keys | Select-Object -First 100)) { [void]$cache.Remove($old) } }
    $cache[$pending.Key]=$translated
    Show-BlockTranslation $pending.Block $translated $pending.Sample $pending.Screen $pending.Manual $pending.Plan
    Save-Translation $pending.MemoryKey $translated
}

function Scan-At([Drawing.Point]$point,[bool]$manual,$context) {
    if ($script:active -or $script:editing) { return }
    if (Test-SameLanguage $settings.SourceLanguage $settings.TargetLanguage) { $overlay.Hide(); return }
    if (-not $UiTest -and $panel.Visible -and $(if ($context) { $context.Window -eq $panel.Handle } else { $panel.Bounds.Contains($point) })) { return }
    $fixed=$context -and $context.Fixed
    $radius=if ($fixed) { $context.Radius } else { 24 }
    Stop-PendingTranslation
    $script:active=$true
    $bitmap=$null
    $graphics=$null
    try {
        if ($overlay.Visible) {
            $overlay.Hide()
            [ScreenTools]::FlushDesktop()
            [Threading.Thread]::Sleep(35)
        }
        [ScreenTools]::FlushDesktop()
        $expiry.Stop()
        $display=[Windows.Forms.Screen]::FromPoint($point)
        $fullHeight=[Math]::Min($display.Bounds.Height,[Math]::Max(800,[Math]::Round($display.Bounds.Height*0.76)))
        $height=[Math]::Min($fullHeight, $(if ($fixed) { [Math]::Max(680,$radius*2+150) } else { 680 }))
        $top=[Math]::Max($display.Bounds.Top,[Math]::Min($point.Y-[Math]::Round($height/2),$display.Bounds.Bottom-$height))
        $desired=[Drawing.Rectangle]::new($point.X-680,$top,1360,$height)
        $capture=[Drawing.Rectangle]::Intersect($display.Bounds,$desired)
        $bitmap=[Drawing.Bitmap]::new($capture.Width,$capture.Height)
        $graphics=[Drawing.Graphics]::FromImage($bitmap)
        $graphics.CopyFromScreen($capture.Location,[Drawing.Point]::Empty,$capture.Size)
        $script:appearanceGame=Get-GameAppearance
        $separateTypography=$script:appearanceGame -notin @('Esoteric Ebb',"Baldur's Gate 3",'Zero Parades')
        $zoom=1
        $ocr=Read-GameText $bitmap $zoom
        $ocrCapture=$capture
        $block=Get-CachedDialogueBlock $ocr $capture $zoom $point $radius $separateTypography
        # If a paragraph reaches either edge, restore the wide scan rather than trimming it.
        $edgeY=$block -and $height -lt $fullHeight -and
            (($capture.Top -gt $display.Bounds.Top -and $block.Bounds.Top-$capture.Top -lt 65) -or
             ($capture.Bottom -lt $display.Bounds.Bottom -and $capture.Bottom-$block.Bounds.Bottom -lt 65))
        $edgeX=$block -and
            (($capture.Left -gt $display.Bounds.Left -and $block.Bounds.Left-$capture.Left -lt 55) -or
             ($capture.Right -lt $display.Bounds.Right -and $capture.Right-$block.Bounds.Right -lt 55))
        if ($edgeY -or $edgeX) {
            $expandedHeight=if ($edgeY) { $fullHeight } else { $height }
            $wideTop=[Math]::Max($display.Bounds.Top,[Math]::Min($point.Y-[Math]::Round($expandedHeight/2),$display.Bounds.Bottom-$expandedHeight))
            $wideWidth=if ($edgeX) { 1900 } else { 1360 }
            $wideCapture=[Drawing.Rectangle]::Intersect($display.Bounds,[Drawing.Rectangle]::new($point.X-[int]($wideWidth/2),$wideTop,$wideWidth,$expandedHeight))
            $wideBitmap=[Drawing.Bitmap]::new($wideCapture.Width,$wideCapture.Height)
            try {
                $wideGraphics=[Drawing.Graphics]::FromImage($wideBitmap)
                try { $wideGraphics.CopyFromScreen($wideCapture.Location,[Drawing.Point]::Empty,$wideCapture.Size) }
                finally { $wideGraphics.Dispose() }
                $wideOcr=Read-GameText $wideBitmap 1
                $wideBlock=Get-CachedDialogueBlock $wideOcr $wideCapture 1 $point $radius $separateTypography
                if ($wideBlock -and $wideBlock.WordCount -ge $block.WordCount) {
                    $graphics.Dispose(); $graphics=$null; $bitmap.Dispose()
                    $bitmap=$wideBitmap; $wideBitmap=$null; $capture=$wideCapture; $ocrCapture=$capture; $ocr=$wideOcr; $block=$wideBlock
                }
            } finally { if ($wideBitmap) { $wideBitmap.Dispose() } }
        }
        if (-not $block -or ($online.Checked -and $block.SampleBounds.Height -lt 12)) {
            $retryHalfWidth=if ($fixed) { [Math]::Max(470,$radius+150) } else { 480 }
            $retryHalfHeight=if ($fixed) { [Math]::Max(260,$radius+95) } else { 270 }
            $retryArea=[Drawing.Rectangle]::Intersect($capture,[Drawing.Rectangle]::new($point.X-$retryHalfWidth,$point.Y-$retryHalfHeight,2*$retryHalfWidth,2*$retryHalfHeight))
            # Include the full detected paragraph when only the glyph size is small.
            if ($block) { $retryArea=[Drawing.Rectangle]::Intersect($capture,[Drawing.Rectangle]::Union($retryArea,[Drawing.Rectangle]::Inflate($block.Bounds,40,40))) }
            $local=[Drawing.Rectangle]::new($retryArea.X-$capture.X,$retryArea.Y-$capture.Y,$retryArea.Width,$retryArea.Height)
            $crop=$bitmap.Clone($local,[Drawing.Imaging.PixelFormat]::Format32bppArgb)
            try { $enlarged=Read-GameText $crop 2 }
            finally { $crop.Dispose() }
            $alternate=Get-CachedDialogueBlock $enlarged $retryArea 2 $point $radius $separateTypography
            if ($alternate -and (($retryArea.Left -gt $capture.Left -and $alternate.Bounds.Left-$retryArea.Left -lt 30) -or
                ($retryArea.Right -lt $capture.Right -and $retryArea.Right-$alternate.Bounds.Right -lt 30) -or
                ($retryArea.Top -gt $capture.Top -and $alternate.Bounds.Top-$retryArea.Top -lt 30) -or
                ($retryArea.Bottom -lt $capture.Bottom -and $retryArea.Bottom-$alternate.Bounds.Bottom -lt 30))) {
                $largeOcr=Read-GameText $bitmap 2
                $largeBlock=Get-CachedDialogueBlock $largeOcr $capture 2 $point $radius $separateTypography
                if ($largeBlock -and $largeBlock.WordCount -ge $alternate.WordCount) {
                    $alternate=$largeBlock; $enlarged=$largeOcr; $retryArea=$capture
                }
            }
            if ($alternate -and (-not $block -or $alternate.WordCount -gt $block.WordCount)) {
                $zoom=2; $ocr=$enlarged; $ocrCapture=$retryArea; $block=$alternate
            }
        }
        $ocrLog.Text=if ($block) { if ($block.OriginalText) { $block.OriginalText } else { $block.Text } } else { $ocr.Text }
        if (-not $manual -and -not $fixed -and [ScreenTools]::Distance([Drawing.Rectangle]::new($point.X,$point.Y,1,1),[Windows.Forms.Cursor]::Position) -gt 9) { return }

        if ($block -and ((Test-AlreadyDisplayed $block.Text $block.Bounds) -or
            ($settings.TargetLanguage -eq 'tr' -and (Test-TurkishText $block.Text)))) {
            $status.Text='Metin zaten hedef dilde veya önceki çeviri. Tarama atlandı.'
            return
        }

        $sample=$null
        if ($block -and -not $block.Items) {
            $sourceKey=[ScreenTools]::Normalize($block.Text)
            $known=$script:terms[$sourceKey]
            if (-not $known -and (Test-EnglishTurkishDictionary) -and $script:starDict -and $sourceKey -notmatch ' ') { $known=$script:starDict.Lookup($sourceKey) }
            if ($known) {
                $sample=Get-CapturedStyle $bitmap $capture $block.SampleBounds $block.SampleText
                Show-Translation @{ Text=$known; Bounds=$block.Bounds; Source=$block.Text; Sample=$sample } $display.WorkingArea $manual $false
                return
            }
        }
        if ($online.Checked -and -not $block) {
            $status.Text='İmlecin yakınında okunabilir bir metin satırı bulunamadı.'
            return
        }
        if (-not $online.Checked) {
            if (-not (Test-EnglishTurkishDictionary)) { $status.Text='Bu dil çifti için internetle çeviri gerekli.'; return }
            $term=Find-Matches $ocr $ocrCapture $zoom $point | Where-Object { $_.Distance -le $radius } | Sort-Object Distance | Select-Object -First 1
            if ($term) {
                if (-not $sample) { $sample=Get-CapturedStyle $bitmap $capture $term.Bounds $term.Source }
                Show-Translation @{ Text=$term.Text; Bounds=$term.Bounds; Source=$term.Source; Sample=$sample } $display.WorkingArea $manual $false
            }
            elseif (-not $block) { $status.Text='İmlecin yakınında okunabilir metin bulunamadı.' }
            else { $status.Text='Sözlükte eşleşme yok. Tam metin için internetle çeviriyi aç.' }
            return
        }
        $sample=Get-BlockSamples $block $bitmap $capture
        $plan=if ($settings.AutoColors -and -not $block.Items) {
            Get-ColorPlan $block $bitmap $capture $sample.Palette
        }
        $heading=Get-GameSkillHeading $block $plan
        $plainPersonal=New-PersonalTermPlan $block.Text $heading
        $personal=$plainPersonal
        if ($plainPersonal -and $plan) {
            $colorPersonal=New-PersonalTermPlan $plan.Text $heading
            if ($colorPersonal -and ($colorPersonal.Values -join [char]31) -ceq ($plainPersonal.Values -join [char]31)) {
                $personal=$colorPersonal
            } else { $plan=$null }
        }
        $source=if ($plan) { $plan.Text } else { $block.Text }
        $requestText=if ($personal) { $personal.Text } else { $source }
        $key=if ($personal) { 'Personal:{0}:{1}' -f $script:personalRevision,$source } else { $source }
        if ($block.IsTypography) { $key='Layout:'+$key }
        if ($cache.ContainsKey($key)) {
            Show-BlockTranslation $block $cache[$key] $sample $display.WorkingArea $manual $plan
            return
        }
        if ($plan -and -not $personal -and $cache.ContainsKey($block.Text)) {
            Show-BlockTranslation $block $cache[$block.Text] $sample $display.WorkingArea $manual $plan
            return
        }

        $memoryKey=if ($settings.Remember) { Get-MemoryKey $block $source $personal }
        if ($memoryKey) {
            $hit=Read-Translation $memoryKey
            if ($hit) {
                Show-BlockTranslation $block $hit $sample $display.WorkingArea $manual $plan
                return
            }
        }
        $prefix=$null
        if ($heading -and $plainPersonal.Values.Count -eq 1 -and $plainPersonal.Text -cmatch '^QZMD0DMZQ\s+(.+)$' -and
            (-not $plan -or ($plan.Runs.Count -eq 2 -and [ScreenTools]::Normalize($plan.Runs[0].Text) -eq [ScreenTools]::Normalize($heading.Source)))) {
            $requestText=$Matches[1]
            $prefix=$plainPersonal.Values[0]
        }
        $cancel=[Threading.CancellationTokenSource]::new()
        try {
            $pending=@{ Context=$context; MemoryKey=$memoryKey; Prefix=$prefix; Cancel=$cancel; Block=$block; Key=$key; Plan=$plan; Heading=$heading; Personal=$personal; PlainPersonal=$plainPersonal; Screen=$display.WorkingArea; Manual=$manual; Sample=$sample }
            if ($block.IsTypography) {
                # One concurrent request wave for independent UI sections; avoid marker loss and a second round trip.
                Start-PersonalTermFallback $pending
            } else {
                $pending.Task=Start-TranslationRequest $requestText $cancel
                $script:pending=$pending
            }
        } catch {
            $cancel.Cancel()
            $cancel.Dispose()
            throw
        }
        $status.Text='Metin çevriliyor…'
    } catch {
        $status.Text='Tarama hatası. Ayrıntı aşağıda.'
        $ocrLog.Text=$_.Exception.GetBaseException().Message
    } finally {
        if ($graphics) { $graphics.Dispose() }
        if ($bitmap) { $bitmap.Dispose() }
        $script:active=$false
    }
}

function Switch-AutoScan {
    if (-not $script:editing) { $hover.Checked=-not $hover.Checked }
}
$toggleListener.add_Pressed({ Switch-AutoScan })
$toggleMenu=[Windows.Forms.ContextMenuStrip]::new()
foreach ($key in $toggleKeys) {
    $item=$toggleMenu.Items.Add((Key-Name 0 $key))
    $item.Tag=$key
    $item.Add_Click({
        param($sender,$event)
        $key=[int]$sender.Tag
        if ($toggleListener.Bind(0,$key)) {
            $settings.ToggleKey=$key
            $toggleButton.Text='Aç/kapat: '+(Key-Name 0 $key)
            Save-Settings
            Update-Status
        } else {
            $status.Text='Bu tuş kullanımda. Otomatik tarama için başka bir tuş seç.'
        }
    })
}
$toggleButton.Text='Aç/kapat: '+(Key-Name 0 $settings.ToggleKey)
$toggleButton.Add_Click({ $toggleMenu.Show($toggleButton,[Drawing.Point]::new(0,$toggleButton.Height)) })

$listener.add_Pressed({
    $context=Get-ScanContext
    $script:previousFixed=$context.Fixed
    $script:fixedWindow=$context.Window
    Scan-At $context.Point $true $context
    $script:nextFixedScan=[DateTime]::UtcNow.AddMilliseconds(650)
})
function Invoke-FixedScan($context,[DateTime]$now) {
    Complete-PendingTranslation $context.Point
    if (-not $hover.Checked -or $script:editing -or $script:active -or $script:pending -or
        ($panel.Visible -and $context.Window -eq $panel.Handle)) { return }
    if ($now -lt $script:nextFixedScan) { return }
    $interval=if ($overlay.Visible) { 650 } else { 300 }
    $script:nextFixedScan=$now.AddMilliseconds($interval)
    Scan-At $context.Point $false $context
    if ($script:nextFixedScan -lt [DateTime]::UtcNow.AddMilliseconds(150)) {
        $script:nextFixedScan=[DateTime]::UtcNow.AddMilliseconds(150)
    }
}
$timer.Add_Tick({
    if ($script:feedTask) { Complete-WordUpdate }
    $context=Get-ScanContext
    $point=$context.Point
    $now=[DateTime]::UtcNow
    if ($context.Fixed -ne $script:previousFixed -or ($context.Fixed -and $context.Window -ne $script:fixedWindow)) {
        $overlay.Hide()
        Stop-PendingTranslation
        $script:choiceRefresh=$null
        $script:clickPaused=$false
        $script:attempts=0
        $script:stationary=0
        $script:nextFixedScan=[DateTime]::MinValue
        $script:previousFixed=$context.Fixed
        $script:fixedWindow=$context.Window
    }
    if ($context.Fixed) {
        Invoke-FixedScan $context $now
        return
    }
    if (Update-ClickPause $point ([ScreenTools]::LeftMouseDown()) ([DateTime]::UtcNow)) { return }
    if (Update-ChoiceHighlight $point ([DateTime]::UtcNow)) { return }
    Complete-PendingTranslation $point
    if (-not $hover.Checked -or $script:editing -or $script:active) { return }
    if ([Math]::Abs($point.X-$script:lastPoint.X) -gt 7 -or [Math]::Abs($point.Y-$script:lastPoint.Y) -gt 7) {
        $script:lastPoint=$point
        $script:stationary=0
        $script:attempts=0
        if ($script:tracking -and [ScreenTools]::Distance($script:shownBounds,$point) -gt 12) { $overlay.Hide() }
        return
    }
    if ($panel.Visible -and $panel.Bounds.Contains($point)) { return }
    if ($script:pending -or $overlay.Visible -or $script:attempts -ge 1) { return }
    $script:stationary++
    if ($script:stationary -ge 2) {
        $script:attempts++
        Scan-At $point $false $context
    }
})
$hover.Add_CheckedChanged({
    $settings.Hover=$hover.Checked
    $script:stationary=0
    $script:attempts=0
    $overlay.Hide()
    Stop-PendingTranslation
    Invoke-ToggleSound $hover.Checked
    Update-Status
    Save-Settings
})
$online.Add_CheckedChanged({
    $settings.Online=$online.Checked
    $script:stationary=0
    $script:attempts=0
    $overlay.Hide()
    Stop-PendingTranslation
    Update-Status
    Save-Settings
})
$toggleSounds.Add_CheckedChanged({
    $settings.ToggleSounds=$toggleSounds.Checked
    Save-Settings
})
$startup.Add_CheckedChanged({
    try { Set-OyunStartup $startup.Checked $startupPath (Join-Path $PSScriptRoot 'OyunSozlugu.ps1') }
    catch { $status.Text='Windows başlangıç kısayolu değiştirilemedi.' }
})
$scaleBox.Add_ValueChanged({
    $settings.Scale=[int]$scaleBox.Value
    if ($overlay.Visible -and $script:lastTranslation) {
        $last=$script:lastTranslation
        if ($last.Block) { Show-BlockTranslation $last.Block $last.Translation $last.Samples $last.Screen $last.Manual }
        else { Show-Translation $last.Result $last.Screen $last.Manual $last.IsBlock }
    }
    Save-Settings
})
$largerListener.add_Pressed({
    if (-not $script:editing) { $scaleBox.Value=[Math]::Min([double]$scaleBox.Maximum,[double]$scaleBox.Value+10) }
})
$smallerListener.add_Pressed({
    if (-not $script:editing) { $scaleBox.Value=[Math]::Max([double]$scaleBox.Minimum,[double]$scaleBox.Value-10) }
})

function Reset-TranslationView {
    $script:nextFixedScan=[DateTime]::MinValue
    $script:choiceRefresh=$null
    $overlay.Hide()
    $expiry.Stop()
    Stop-PendingTranslation
    $script:attempts=0
    $script:stationary=0
    Save-Settings
}

function Sync-AppearanceSettings {
    $settings.Placement=if ($placement.SelectedIndex -eq 1) { 'Replace' } else { 'Below' }
    $settings.AutoFont=$autoFont.Checked
    $settings.AutoColors=$autoColors.Checked
    $fontButton.Text=if ($settings.AutoFont) { 'Yazı tipi seç…' } else { "$($settings.FontFamily) · $($settings.FontSize) nk…" }
    Reset-TranslationView
}
$placement.Add_SelectedIndexChanged({ Sync-AppearanceSettings })
$autoFont.Add_CheckedChanged({ Sync-AppearanceSettings })
$autoColors.Add_CheckedChanged({ Sync-AppearanceSettings })

$fontButton.Add_Click({
    $script:editing=$true
    $overlay.Hide()
    $dialog=[Windows.Forms.FontDialog]::new()
    $current=$null
    $selected=$null
    try {
        $dialog.MinSize=8
        $dialog.MaxSize=48
        $current=[Drawing.Font]::new($settings.FontFamily,[single]$settings.FontSize,[Drawing.FontStyle]$settings.FontStyle)
        $dialog.Font=$current
        if ($dialog.ShowDialog($panel) -eq 'OK') {
            $selected=$dialog.Font
            $settings.FontFamily=$selected.Name
            $settings.FontSize=$selected.SizeInPoints
            $settings.FontStyle=[int]$selected.Style
            $autoFont.Checked=$false
            Sync-AppearanceSettings
        }
    } finally {
        $dialog.Dispose()
        if ($selected -and $selected -ne $current) { $selected.Dispose() }
        if ($current) { $current.Dispose() }
        $script:editing=$false
    }
})
function Select-OverlayColor([string]$key) {
    $script:editing=$true
    $overlay.Hide()
    $dialog=[Windows.Forms.ColorDialog]::new()
    try {
        $dialog.FullOpen=$true
        $dialog.Color=[Drawing.Color]::FromArgb($settings[$key])
        if ($dialog.ShowDialog($panel) -eq 'OK') {
            $settings[$key]=$dialog.Color.ToArgb()
            $autoColors.Checked=$false
            Sync-AppearanceSettings
        }
    } finally { $dialog.Dispose(); $script:editing=$false }
}
$foregroundButton.Add_Click({ Select-OverlayColor 'TextColor' })
$backgroundButton.Add_Click({ Select-OverlayColor 'BoxColor' })
if (-not $settings.AutoFont) { $fontButton.Text="$($settings.FontFamily) · $($settings.FontSize) nk…" }

$researchButton.Add_Click({
    $script:editing=$true
    Reset-TranslationView
    try { Show-GameResearch $panel }
    finally { $script:editing=$false }
})

$scanMode.Add_SelectedIndexChanged({
    if ($scanMode.SelectedIndex -lt 0) { return }
    $settings.ScanMode=$scanModes[$scanMode.SelectedIndex]
    Reset-TranslationView
    Update-Status
})
$sourceBox.Add_SelectedIndexChanged({
    if ($script:changingLanguage -or $sourceBox.SelectedIndex -lt 0) { return }
    $code=$sourceCodes[$sourceBox.SelectedIndex]
    $newEngine=Get-InstalledOcr $code
    if (-not $newEngine) {
        $script:changingLanguage=$true
        try { $sourceBox.SelectedIndex=[array]::IndexOf($sourceCodes,$settings.SourceLanguage) }
        finally { $script:changingLanguage=$false }
        $status.Text='Bu OCR dili kurulu değil. Windows dil paketini ekle.'
        return
    }
    Reset-TranslationView
    $settings.SourceLanguage=$code
    $script:engine=$newEngine
    $script:lastOcr=$null
    $script:lastPixels=$null
    $script:displayedText=$null
    Refresh-Terms
    $cache.Clear()
    Update-Status
    Save-Settings
})
$targetBox.Add_SelectedIndexChanged({
    if ($targetBox.SelectedIndex -lt 0) { return }
    Reset-TranslationView
    $settings.TargetLanguage=$targetCodes[$targetBox.SelectedIndex]
    $script:displayedText=$null
    Refresh-Terms
    $cache.Clear()
    Update-Status
    Save-Settings
})
$profile.Add_SelectedIndexChanged({
    Reset-TranslationView
    $cache.Clear()
    $settings.Profile=$profile.SelectedItem.ToString()
    Refresh-Terms
    Update-Status
    Save-Settings
})
$hotkey.Add_Click({
    $script:editing=$true
    $overlay.Hide()
    $dialog=[Windows.Forms.Form]::new()
    try {
        $dialog.Text='Tarama tuşunu değiştir'
        $dialog.ClientSize=[Drawing.Size]::new(475,100)
        $dialog.StartPosition='CenterParent'
        $dialog.KeyPreview=$true
        $dialog.Font=$panel.Font
        $help=Add-Control $dialog ([Windows.Forms.Label]::new()) 'Harf, rakam veya F1–F12 ile birlikte Ctrl, Alt ya da Shift kullan. Esc iptal eder.' 15 15 440 70
        $chosen=@{}
        $dialog.Add_KeyDown({
            param($sender,$event)
            if ($event.KeyCode -eq 'Escape') { $dialog.Close(); return }
            $key=[int]$event.KeyCode
            $mod=[int]$event.Alt+2*[int]$event.Control+4*[int]$event.Shift
            if (-not $mod -or $key -notin $allowedKeys) { return }
            $event.SuppressKeyPress=$true
            if (-not $listener.Bind($mod,$key)) { $help.Text='Bu kombinasyon kullanımda. Başka bir tuş dene.'; return }
            $chosen.Key=$key
            $chosen.Modifiers=$mod
            $dialog.DialogResult=[Windows.Forms.DialogResult]::OK
        }.GetNewClosure())
        if ($dialog.ShowDialog($panel) -eq 'OK') {
            $settings.Key=$chosen.Key
            $settings.Modifiers=$chosen.Modifiers
            $hotkey.Text='Tarama: '+(Key-Name $settings.Modifiers $settings.Key)
            Save-Settings
        }
    } finally { $dialog.Dispose(); $script:editing=$false }
})
$custom.Add_Click({
    $script:editing=$true
    $overlay.Hide()
    $dialog=[Windows.Forms.Form]::new()
    try {
        $dialog.Text='Kelimelerim'
        $dialog.ClientSize=[Drawing.Size]::new(540,335)
        $dialog.StartPosition='CenterParent'
        $dialog.Font=$panel.Font
        $null=Add-Control $dialog ([Windows.Forms.Label]::new()) 'Her satıra İngilizce = Türkçe yaz. Örnek: Strength = Güç' 15 12 510 25
        $editor=Add-Control $dialog ([Windows.Forms.TextBox]::new()) '' 15 45 510 230
        $editor.Multiline=$true
        $editor.AcceptsReturn=$true
        $editor.ScrollBars='Vertical'
        if (Test-Path -LiteralPath $customPath) { $editor.Text=[IO.File]::ReadAllText($customPath) }
        $save=Add-Control $dialog ([Windows.Forms.Button]::new()) 'Kaydet' 410 287 115 35
        $save.Add_Click({
            [IO.File]::WriteAllText($customPath,$editor.Text,$utf8)
            $dialog.DialogResult=[Windows.Forms.DialogResult]::OK
        }.GetNewClosure())
        if ($dialog.ShowDialog($panel) -eq 'OK') {
            Refresh-Terms
            $cache.Clear()
            Reset-TranslationView
            Update-Status
        }
    } finally { $dialog.Dispose(); $script:editing=$false }
})
$importMenu=[Windows.Forms.ContextMenuStrip]::new()
$feedItem=$importMenu.Items.Add('Açılışta sözlük güncelle…')
$stopFeed=$importMenu.Items.Add('Çevrim içi sözlük kaynağını kaldır')
$stopFeed.Enabled=[bool]$settings.SourceUrl
$feedItem.Add_Click({
    $script:editing=$true
    try {
        $url=[Microsoft.VisualBasic.Interaction]::InputBox("Güvendiğin UTF-8 metin dosyasının doğrudan HTTPS adresini gir.`r`nHer satır İngilizce = Türkçe biçiminde olmalı. Kişisel sözlüğün önceliklidir.",'Açılışta sözlük güncelle',$settings.SourceUrl).Trim()
        if (-not $url) { return }
        if (-not (Test-SourceUrl $url)) { $status.Text='Geçerli bir HTTPS adresi gir.'; return }
        $settings.SourceUrl=$url
        Save-Settings
        $stopFeed.Enabled=$true
        $status.Text='Sözlük denetleniyor…'
        Start-WordUpdate
    } finally { $script:editing=$false }
})
$stopFeed.Add_Click({
    if ($script:feedClient) { $feedClient.Dispose() }
    $script:feedTask=$null
    $settings.SourceUrl=''
    $stopFeed.Enabled=$false
    Refresh-Terms
    $cache.Clear()
    Reset-TranslationView
    Update-Status
})
$starItem=$importMenu.Items.Add('StarDict (.ifo) aç…')
$ebbItem=$importMenu.Items.Add('Esoteric Ebb yerel yamasından terim al…')
$import.Add_Click({ $importMenu.Show($import,[Drawing.Point]::new(0,$import.Height)) })
$starItem.Add_Click({
    $script:editing=$true
    $dialog=[Windows.Forms.OpenFileDialog]::new()
    try {
        $dialog.Filter='StarDict (*.ifo)|*.ifo'
        if ($dialog.ShowDialog($panel) -eq 'OK') {
            $script:starDict=[StarDictionary]::new($dialog.FileName)
            $status.Text="$($script:starDict.Count) StarDict başlığı açıldı. Bu oturumda kullanılır."
        }
    } catch { $status.Text=$_.Exception.GetBaseException().Message }
    finally { $dialog.Dispose(); $script:editing=$false }
})
function Choose-Folder([string]$message) {
    $folder=[Windows.Forms.FolderBrowserDialog]::new()
    try {
        $folder.ShowNewFolderButton=$false
        $folder.Description=$message
        if ($folder.ShowDialog($panel) -eq 'OK') { $folder.SelectedPath }
    } finally { $folder.Dispose() }
}
$ebbItem.Add_Click({
    $script:editing=$true
    try {
        $en=Choose-Folder 'Esoteric Ebb: İngilizce kaynak CSV klasörünü seç (ör. Localization altındaki TEMPLATE).'
        if (-not $en) { return }
        $tr=Choose-Folder 'Türkçe yamadan çıkardığın Turkish CSV klasörünü seç.'
        if (-not $tr) { return }
        $pairs=Import-Ebb $en $tr
        $lines=@($pairs.Keys | Sort-Object | Where-Object { $pairs[$_] } | ForEach-Object { "$_ = $($pairs[$_])" })
        if (-not $lines.Count) { $status.Text='Eşleşen kısa etiket yok. Aynı dosya adları ve satır anahtarlarını kullanan İngilizce ve Türkçe CSV klasörlerini seç.'; return }
        [IO.File]::WriteAllLines($importPath,$lines,$utf8)
        $profile.SelectedItem='Esoteric Ebb'
        Refresh-Terms
        $cache.Clear()
        $status.Text="$($lines.Count) yerel Esoteric Ebb terimi eklendi."
    } catch { $status.Text=$_.Exception.GetBaseException().Message }
    finally { $script:editing=$false }
})
$hotkey.Text='Tarama: '+(Key-Name $settings.Modifiers $settings.Key)
Update-Status
$script:uiPassed=$false
if ($UiTest) {
    Add-Type -ReferencedAssemblies System,System.Net.Http -TypeDefinition @"
using System.Net;
using System.Net.Http;
using System.Threading;
using System.Threading.Tasks;

public sealed class DialogueTestTransport : HttpMessageHandler
{
    [System.Runtime.InteropServices.StructLayout(System.Runtime.InteropServices.LayoutKind.Sequential)]
    private struct Point { public int X, Y; }
    [System.Runtime.InteropServices.DllImport("user32.dll")]
    private static extern System.IntPtr WindowFromPoint(Point point);
    [System.Runtime.InteropServices.DllImport("user32.dll")]
    private static extern bool IsChild(System.IntPtr parent, System.IntPtr child);

    public static bool HitReachesFixture(int x, int y, System.IntPtr overlay, System.IntPtr fixture)
    {
        var target = WindowFromPoint(new Point { X = x, Y = y });
        return target != overlay && (target == fixture || IsChild(fixture, target));
    }

    public string Query;
    public bool Fail;
    public int GlossaryMode;
    public string ListResponse;
    public bool TypographyMode;
    public int RequestCount;

    protected override Task<HttpResponseMessage> SendAsync(HttpRequestMessage request, CancellationToken token)
    {
        Interlocked.Increment(ref RequestCount);
        Query = System.Uri.UnescapeDataString(request.RequestUri.Query);
        var response = new HttpResponseMessage(Fail ? HttpStatusCode.ServiceUnavailable : HttpStatusCode.OK);
        string body = ListResponse ?? "[[[\"Diyalog cevirisi.\"]],null,\"en\"]";
        if (TypographyMode)
        {
            if(Query.Contains("LEVEL 2 WORKSHOP")) body="[[[\"Seviye 2 atolye\"]],null,\"en\"]";
            else if(Query.Contains("Two bays")) body="[[[\"Iki bolme, genis arac yolu\"]],null,\"en\"]";
            else body="[[[\"Araclar icin daha fazla yer\"]],null,\"en\"]";
        }
        if (GlossaryMode != 0)
        {
            if (Query.Contains("QZMD0DMZQ"))
                body = GlossaryMode == 1 ? "[[[\"QZMD0DMZQ onemlidir.\"]],null,\"en\"]" : "[[[\"Anayasa onemlidir.\"]],null,\"en\"]";
            else
                body = "[[[\"onemlidir\"]],null,\"en\"]";
        }
        response.Content = new StringContent(body);
        return Task.FromResult(response);
    }
}
"@
}
$panel.Add_Shown({
    $registered=$listener.Bind($settings.Modifiers,$settings.Key)
    $toggleRegistered=$toggleListener.Bind(0,$settings.ToggleKey)
    $largerRegistered=$largerListener.Bind(2,33)
    $smallerRegistered=$smallerListener.Bind(2,34)
    if (-not ($largerRegistered -and $smallerRegistered)) { $status.Text='Boyut kısayolu kullanımda. Yüzde alanından boyutu değiştirebilirsin.' }
    if ($StartMinimized) { $panel.WindowState='Minimized' }
    if (-not $registered) { $status.Text='Tarama kısayolu kullanımda. Tarama düğmesinden başka bir tuş seç.' }
    if (-not $toggleRegistered) { $status.Text='Otomatik aç/kapat tuşu kullanımda. Aç/kapat düğmesinden başka bir tuş seç.' }
    if ($UiTest) {
        $hoverWasEnabled=$hover.Checked
        Switch-AutoScan
        $toggleOff=$hover.Checked -ne $hoverWasEnabled
        Switch-AutoScan
        $toggleOk=$toggleRegistered -and $toggleListener.Bind(0,120) -and $toggleOff -and $hover.Checked -eq $hoverWasEnabled
        [Console]::WriteLine("Single-key toggle and rebind: $toggleOk")
        $overlay.Place('Güç',[Drawing.Rectangle]::new(120,120,60,19),[Windows.Forms.Screen]::PrimaryScreen.Bounds)
        $visible=$overlay.Visible -and $overlay.Bounds.Contains([Drawing.Rectangle]::new(120,120,60,19))
        $overlay.Hide()
        for ($i=0; $i -lt 20; $i++) {
            $overlay.Place('Birden fazla satıra yayılan bir diyalog çevirisi. Türkçe karakterler: ğüşöçıİ.',[Drawing.Rectangle]::new(120,120,320,40),[Windows.Forms.Screen]::PrimaryScreen.Bounds,$true)
            $overlay.Hide()
        }
        $firstBound=$registered -or $listener.Bind(3,123)
        $secondBound=$listener.Bind(2,122)
        [Console]::WriteLine("Overlay=$visible, Bounds=$($overlay.Bounds), Display=$([Windows.Forms.Screen]::PrimaryScreen.Bounds), Shortcut=$firstBound, Rebind=$secondBound, Fallback=$($listener.UsingFallback)")
        $fixture=[Windows.Forms.Form]::new()
        $fixture.StartPosition='Manual'
        $fixture.FormBorderStyle='None'
        $fixture.Bounds=[Drawing.Rectangle]::new(450,200,720,440)
        $fixture.BackColor=[Drawing.Color]::White
        $fixture.TopMost=$true
        $label=Add-Control $fixture ([Windows.Forms.Label]::new()) 'Strength' 315 190 240 55
        $label.Font=[Drawing.Font]::new('Arial',24)
        $fixture.Show()
        $fixture.Refresh()
        [Windows.Forms.Application]::DoEvents()
        try {
            $point=$fixture.PointToScreen([Drawing.Point]::new(365,210))
            Scan-At $point $true
            $screenOk=$ocrLog.Text -match 'Strength' -and $overlay.Visible -and $overlay.Top -gt $point.Y -and $status.Text -eq ('Strength '+[char]0x2192+' G'+[char]0xfc+[char]0xe7)
            [Console]::WriteLine("Desktop capture and inline display: $screenOk")
            if (-not $screenOk) { [Console]::WriteLine("Capture test result: " + ($ocrLog.Text -match 'Strength') + " / " + $status.Text) }
            $client.Dispose()
            $transport=[DialogueTestTransport]::new()
            $script:client=[Net.Http.HttpClient]::new($transport)
            $label.Text='Strength comes from practice.'
            $label.SetBounds(28,190,610,42)
            $nextLine=Add-Control $fixture ([Windows.Forms.Label]::new()) 'It takes time.' 29 231 610 42
            $nextLine.Font=$label.Font
            $fixture.Refresh()
            [Windows.Forms.Application]::DoEvents()
            [Threading.Thread]::Sleep(45)
            [ScreenTools]::FlushDesktop()

            $point=$fixture.PointToScreen([Drawing.Point]::new(63,208))
            $dialogue='Strength comes from practice. It takes time.'
            $elapsed=[Diagnostics.Stopwatch]::StartNew()
            Scan-At $point $true
            $target=$script:pending.Block.Bounds
            Complete-PendingTranslation $point
            $dialogueOk=$transport.Query -like ('*q='+$dialogue) -and $ocrLog.Text -ceq $dialogue -and
                $cache[$dialogue] -ceq 'Diyalog cevirisi.' -and $overlay.Visible -and $overlay.Top -gt $target.Bottom
            [Console]::WriteLine("Screen dialogue sent as one request: $dialogueOk")
            if (-not $dialogueOk) { [Console]::WriteLine("OCR=$($ocrLog.Text) / Query=$($transport.Query) / Status=$($status.Text)") }

            $firstMs=$elapsed.ElapsedMilliseconds
            $elapsed.Restart()
            $transport.Query=''
            Scan-At $point $true
            $repeatMs=$elapsed.ElapsedMilliseconds
            $dialogueOk=$dialogueOk -and $overlay.Visible -and -not $transport.Query -and -not $script:pending
            [Console]::WriteLine("Dialogue (mock HTTP) first $firstMs ms / repeat $repeatMs ms, no extra request: $dialogueOk")
            $cache.Clear()
            $transport.Fail=$true
            Scan-At $point $true
            Complete-PendingTranslation $point
            $failureOk=-not $overlay.Visible -and $status.Text.StartsWith('Tam metin çevrilemedi') -and $ocrLog.Text -ceq $dialogue
            [Console]::WriteLine("Service error preserves the whole dialogue without a word overlay: $failureOk")
            $transport.Fail=$false
            $transport.GlossaryMode=1
            $script:personalTerms=@{constitution='Bony'}
            $script:personalMaxWords=1
            $script:personalRevision++
            $label.Text='Constitution matters.'
            $fixture.Controls.Remove($nextLine)
            $fixture.Refresh()
            [Windows.Forms.Application]::DoEvents()
            [Threading.Thread]::Sleep(45)
            [ScreenTools]::FlushDesktop()
            Scan-At $point $true
            Complete-PendingTranslation $point
            $personalOk=$transport.Query -like '*QZMD0DMZQ matters.*' -and $script:lastTranslation.Result.Text -ceq 'Bony onemlidir.'
            $cache.Clear()
            $transport.GlossaryMode=2
            Scan-At $point $true
            Complete-PendingTranslation $point
            Complete-PendingTranslation $point
            for ($retry=0;$retry -lt 10 -and $script:pending;$retry++) {
                [Threading.Thread]::Sleep(15)
                Complete-PendingTranslation $point
            }
            $personalFallbackOk=$script:lastTranslation.Result.Text -ceq 'Bony onemlidir.' -and $transport.Query -like '*q=matters'
            if (-not $personalFallbackOk) { [Console]::WriteLine("Fallback OCR=$($ocrLog.Text); result=$($script:lastTranslation.Result.Text); query=$($transport.Query); status=$($status.Text)") }
            [Console]::WriteLine("Personal word in full dialogue: $personalOk / provider marker loss recovery: $personalFallbackOk")
            $transport.GlossaryMode=0
            $script:personalTerms=@{}
            $label.Text='WISDOM Deep breaths.'
            $fixture.Refresh()
            [Windows.Forms.Application]::DoEvents()
            [Threading.Thread]::Sleep(45)
            [ScreenTools]::FlushDesktop()
            Scan-At $point $true
            Complete-PendingTranslation $point
            $headingOk=$transport.Query -like '*q=Deep breaths.*' -and $script:lastTranslation.Result.Text -ceq 'Bilgelik Diyalog cevirisi.'
            [Console]::WriteLine("Wisdom title kept local: $headingOk / $($ocrLog.Text) / $($transport.Query)")
            $dialogueOk=$dialogueOk -and $headingOk
            $selfOk=Test-AlreadyDisplayed 'Bilgelik Diyalog cevirisi.' $overlay.Bounds
            $label.Text='Derin nefesler. Burada bir sey var.'
            $fixture.Refresh()
            [Windows.Forms.Application]::DoEvents()
            [Threading.Thread]::Sleep(45)
            [ScreenTools]::FlushDesktop()
            $transport.Query=''
            Scan-At $point $true
            $localSkip=-not $overlay.Visible -and -not $transport.Query -and -not $script:pending
            if (-not $localSkip) { [Console]::WriteLine("Local target OCR=$($ocrLog.Text); query=$($transport.Query)") }

            $label.Text='Merhaba dostum.'
            $fixture.Refresh()
            [Windows.Forms.Application]::DoEvents()
            [Threading.Thread]::Sleep(45)
            [ScreenTools]::FlushDesktop()
            $transport.ListResponse='[[["Merhaba dostum."]],null,"tr"]'
            Scan-At $point $true
            Complete-PendingTranslation $point
            $providerSkip=-not $overlay.Visible -and $status.Text.StartsWith('Metin zaten hedef dilde')
            $targetBox.SelectedIndex=[array]::IndexOf($targetCodes,'de')
            $label.Text='Strength comes from practice.'
            $fixture.Refresh()
            [Windows.Forms.Application]::DoEvents()
            [Threading.Thread]::Sleep(45)
            [ScreenTools]::FlushDesktop()
            $transport.ListResponse='[[["Kraft kommt durch Übung."]],null,"en"]'
            Scan-At $point $true
            Complete-PendingTranslation $point
            $germanOk=$transport.Query -like '*sl=auto&tl=de*' -and $overlay.Visible -and $script:lastTranslation.Result.Text -ceq 'Kraft kommt durch Übung.' -and -not $custom.Enabled
            $targetBox.SelectedIndex=[array]::IndexOf($targetCodes,'en')
            $transport.Query=''
            Scan-At $point $true
            $samePairOk=-not $transport.Query -and -not $overlay.Visible
            $targetBox.SelectedIndex=[array]::IndexOf($targetCodes,'tr')
            $transport.ListResponse=$null
            $dialogueOk=$dialogueOk -and $selfOk -and $localSkip -and $providerSkip -and $germanOk -and $samePairOk
            [Console]::WriteLine("Overlay guard: $selfOk / Turkish local skip: $localSkip / detected language skip: $providerSkip / German target: $germanOk / same pair skip: $samePairOk")
            $nextLine.Dispose()
            $scanMode.SelectedIndex=2
            $fixture.Activate()
            $fixture.Refresh()
            [Windows.Forms.Application]::DoEvents()
            $fixedContext=Get-ScanContext
            $fixedContext.Point=$fixture.PointToScreen([Drawing.Point]::new(300,335))
            $fixedContext.Radius=185
            $savedCursor=[Windows.Forms.Cursor]::Position
            $transport.ListResponse='[[["Motoru kontrol et."]],null,"en"]'
            $label.Text='Inspect the engine.'
            $fixture.Refresh()
            [Windows.Forms.Application]::DoEvents()
            [Threading.Thread]::Sleep(45)
            [ScreenTools]::FlushDesktop()
            $transport.Query=''
            $script:nextFixedScan=[DateTime]::MinValue
            Invoke-FixedScan $fixedContext ([DateTime]::UtcNow)
            Complete-PendingTranslation $fixedContext.Point
            $fixedFirst=$fixedContext.Fixed -and $transport.Query -like '*q=Inspect the engine.*' -and $overlay.Visible
            [Console]::WriteLine("First fixed: mode=$($fixedContext.Mode), fg=$([ScreenTools]::ForegroundWindow()), ctx=$($fixedContext.Window), q=$($transport.Query), overlay=$($overlay.Visible), status=$($status.Text), ocr=$($ocrLog.Text)")
            $transport.ListResponse='[[["Tekerlekleri kontrol et."]],null,"en"]'
            $label.Text='Check the wheels.'
            $fixture.Refresh()
            [Windows.Forms.Application]::DoEvents()
            [Threading.Thread]::Sleep(45)
            [ScreenTools]::FlushDesktop()
            $transport.Query=''
            $script:nextFixedScan=[DateTime]::MinValue
            Invoke-FixedScan $fixedContext ([DateTime]::UtcNow)
            Complete-PendingTranslation $fixedContext.Point
            $fixedNext=$transport.Query -like '*q=Check the wheels.*' -and $overlay.Visible -and $fixedContext.Fixed
            [Console]::WriteLine("Next fixed: q=$($transport.Query), overlay=$($overlay.Visible), status=$($status.Text), cursor=$([Windows.Forms.Cursor]::Position), was=$savedCursor")
            $scanMode.SelectedIndex=0
            $dialogueOk=$dialogueOk -and $fixedFirst -and $fixedNext
            [Console]::WriteLine("Fixed scan away from text and refresh without pointer movement: $fixedFirst / $fixedNext; OCR=$($ocrLog.Text)")
            $fontCheck=Get-OverlayStyle @{Height=22; Palette=$null; Game='Esoteric Ebb'}
            $gameFont=[GameTypeface]::Create($fontCheck,26)
            $fontOk=-not (Test-Path -LiteralPath $gameAsset) -or ($fontCheck.UseGameFont -and $gameFont.Name -eq 'Averia Serif Libre')
            [Console]::WriteLine("Game typeface auto-selected: $fontOk ($($gameFont.Name))")

            $transport.Fail=$false
            $overlay.Hide()
            $profile.SelectedItem='Car Flipper'
            $placement.SelectedIndex=1
            $fixture.Controls.Clear()
            $fixture.Bounds=[Drawing.Rectangle]::new(450,130,850,510)
            $fixture.BackColor=[Drawing.Color]::FromArgb(239,232,213)
            $header1=Add-Control $fixture ([Windows.Forms.Label]::new()) 'LEVEL 2 WORKSHOP' 30 80 600 32
            $header2=Add-Control $fixture ([Windows.Forms.Label]::new()) 'Two bays, wide driveway' 30 114 785 66
            $header3=Add-Control $fixture ([Windows.Forms.Label]::new()) 'More room for cars. Less lawn to mow.' 30 181 785 40
            $header1.Font=[Drawing.Font]::new('Bahnschrift',18,[Drawing.FontStyle]::Regular)
            $header2.Font=[Drawing.Font]::new('Bahnschrift',36,[Drawing.FontStyle]::Bold)
            $header3.Font=[Drawing.Font]::new('Segoe UI',20,[Drawing.FontStyle]::Regular)
            $fixture.Refresh()
            [Windows.Forms.Application]::DoEvents()
            [Threading.Thread]::Sleep(45)
            [ScreenTools]::FlushDesktop()
            $transport.TypographyMode=$true
            $countBeforeLayout=$transport.RequestCount
            $layoutPoint=$fixture.PointToScreen([Drawing.Point]::new(115,140))
            for ($trial=0;$trial -lt 4;$trial++) {
                $fixture.Refresh()
                [Windows.Forms.Application]::DoEvents()
                [Threading.Thread]::Sleep(70)
                [ScreenTools]::FlushDesktop()
                Scan-At $layoutPoint $true
                if ($script:pending.Block.IsTypography -and $script:pending.Block.Items.Count -eq 3) { break }
                Stop-PendingTranslation
            }
            $mixedBlock=$script:pending.Block
            $mixedSamples=$script:pending.Sample
            Complete-PendingTranslation $layoutPoint
            for ($retry=0;$retry -lt 10 -and $script:pending;$retry++) { [Threading.Thread]::Sleep(10); Complete-PendingTranslation $layoutPoint }
            $sizes=@($overlay.RenderedSizes)
            $layoutRequests=$transport.RequestCount-$countBeforeLayout
            $layoutOk=$mixedBlock.IsTypography -and $mixedBlock.Items.Count -eq 3 -and $overlay.Visible -and
                $overlay.Bounds.Height -le $mixedBlock.Bounds.Height+4 -and $sizes.Count -eq 3 -and $sizes[1] -gt $sizes[0] -and $sizes[1] -gt $sizes[2] -and
                $mixedSamples[0].Game -eq 'Car Flipper' -and -not (Get-OverlayStyle $mixedSamples[1]).UseGameFont -and (Get-GameAppearance 'CarFlipping-Win64-Shipping') -eq 'Car Flipper'
            [Console]::WriteLine("Workshop heading / title / description: $layoutOk; source=$($mixedBlock.Bounds); overlay=$($overlay.Bounds); fonts=$($sizes -join ','); OCR=$($ocrLog.Text); status=$($status.Text); query=$($transport.Query)")
            # Exercise the actual rendered sizes, not only the settings percentage.
            $baseBounds=$overlay.Bounds
            $scaleBox.Value=150
            $largeSizes=@($overlay.RenderedSizes)
            $bigBounds=$overlay.Bounds
            $scaleBox.Value=70
            $smallSizes=@($overlay.RenderedSizes)
            $scaleBox.Value=100
            $singleAnchor=[Drawing.Rectangle]::new(120,100,260,46)
            $singleStyle=[OverlayStyle]::new()
            $singleStyle.Size=39
            $overlay.Place('Motoru kontrol et.',$singleAnchor,([Windows.Forms.Screen]::PrimaryScreen.Bounds),$false,$singleStyle)
            $singleBase=$overlay.RenderedSizes[0]
            $singleStyle.UserScale=1.5; $singleStyle.Size=58.5
            $overlay.Place('Motoru kontrol et.',$singleAnchor,([Windows.Forms.Screen]::PrimaryScreen.Bounds),$false,$singleStyle)
            $singleLarge=$overlay.RenderedSizes[0]
            $singleOk=$singleLarge -gt $singleBase*1.3
            $scaleRenderOk=$singleOk -and $largeSizes.Count -eq 3 -and $smallSizes.Count -eq 3 -and $largeSizes[1] -gt $sizes[1]*1.3 -and $smallSizes[1] -lt $sizes[1]*0.85 -and $bigBounds.Height -gt $baseBounds.Height
            [Console]::WriteLine("Typography requests: $layoutRequests; rendered font 70/100/150: $($smallSizes[1])/$($sizes[1])/$($largeSizes[1]); scale test=$scaleRenderOk; single $singleBase -> $singleLarge")
            $dialogueOk=$dialogueOk -and $layoutOk -and $scaleRenderOk -and $layoutRequests -eq 3
            $transport.TypographyMode=$false
            $overlay.Hide()
            $profile.SelectedItem='Esoteric Ebb'
            $placement.SelectedIndex=0
            $translatedOptions='1. Birinci yol. 2. İkinci yol. 3. Üçüncü yol. 4. Dördüncü yol. 5. Tam bir seçenek burada alt satıra taşar. 6. Başka bir yol. 7. Sessiz kal.'
            $transport.ListResponse='[[['+(ConvertTo-Json -InputObject $translatedOptions -Compress)+']],null,"en"]'
            $fixture.Controls.Clear()
            $fixture.Bounds=[Drawing.Rectangle]::new(450,130,740,610)
            $fixture.BackColor=[Drawing.Color]::FromArgb(6,17,25)
            $warm=[Drawing.Color]::FromArgb(198,88,43)
            $rows=@(
                @('An earlier dialogue line.',58,25),
                @('1. First road.',54,120),
                @('2. Second road.',54,173),
                @('3. Third road.',54,226),
                @('4. Fourth road.',54,279),
                @('5. A long reply continues',54,332),
                @('on the next row.',103,367),
                @('6. Another road.',54,420),
                @('7. Stay quiet.',54,473)
            )
            foreach ($entry in $rows) {
                $row=Add-Control $fixture ([Windows.Forms.Label]::new()) $entry[0] $entry[1] $entry[2] 650 43
                $row.Font=$gameFont
                $row.ForeColor=$warm
            }
            $fixture.Refresh()
            [Windows.Forms.Application]::DoEvents()
            [Threading.Thread]::Sleep(45)
            [ScreenTools]::FlushDesktop()
            $listPoint=$fixture.PointToScreen([Drawing.Point]::new(101,140))
            Scan-At $listPoint $true
            $listBlock=$script:pending.Block
            $listSample=$script:pending.Sample
            Complete-PendingTranslation $listPoint
            $listColor=$listSample[0].Palette.Foreground
            $listOk=$listBlock.Items.Count -eq 7 -and $listBlock.Items[4].Text -eq 'A long reply continues on the next row.' -and
                $transport.Query -match '7\. Stay quiet\.' -and $overlay.Visible -and $status.Text.StartsWith('7 ') -and
                [Math]::Abs($listColor.R-$warm.R) -le 25 -and [Math]::Abs($listColor.G-$warm.G) -le 20
            [Console]::WriteLine("Seven choices, wrapped option and orange sample: $listOk ($listColor)")
            if (-not $listOk) { [Console]::WriteLine("List OCR=$($ocrLog.Text) / Query=$($transport.Query) / Status=$($status.Text)") }
            $placement.SelectedIndex=1
            Show-BlockTranslation $listBlock $cache[$listBlock.Text] $listSample ([Windows.Forms.Screen]::PrimaryScreen.WorkingArea) $true
            $listPlacementOk=$overlay.Visible -and $overlay.Bounds.Contains($listBlock.Bounds)
            $script:choiceIndex=0
            $hoverColor=[Drawing.Color]::Wheat
            $fixture.Controls[2].ForeColor=$hoverColor
            $fixture.Refresh()
            $secondPoint=$fixture.PointToScreen([Drawing.Point]::new(103,196))
            $hoverNow=[DateTime]::UtcNow
            $refreshing=Update-ChoiceHighlight $secondPoint $hoverNow
            [ScreenTools]::FlushDesktop()
            $null=Update-ChoiceHighlight $secondPoint $hoverNow.AddMilliseconds(85)
            $secondColor=$script:lastTranslation.Samples[1].Palette.Foreground
            $firstColor=$script:lastTranslation.Samples[0].Palette.Foreground
            $highlightOk=$refreshing -and $script:choiceIndex -eq 1 -and $overlay.Visible -and
                [Math]::Abs($secondColor.R-$hoverColor.R) -le 20 -and [Math]::Abs($secondColor.G-$hoverColor.G) -le 20 -and
                [Math]::Abs($firstColor.R-$warm.R) -le 20 -and [Math]::Abs($firstColor.G-$warm.G) -le 20
            [Console]::WriteLine("Changing the pointed choice resamples the original orange and highlight colors: $highlightOk")
            $scaleBox.Value=140
            $large=Get-OverlayStyle @{ Height=22; Palette=$null }
            $scaleBox.Value=100
            $normal=Get-OverlayStyle @{ Height=22; Palette=$null }
            $scaleOk=$largerRegistered -and $smallerRegistered -and [Math]::Abs($large.Size/$normal.Size-1.4) -lt 0.02
            $passThrough=[DialogueTestTransport]::HitReachesFixture($listPoint.X,$listPoint.Y,$overlay.Handle,$fixture.Handle)
            $now=[DateTime]::UtcNow
            $down=Update-ClickPause $listPoint $true $now
            $paused=Update-ClickPause $listPoint $false $now.AddMilliseconds(100)
            $hidden=$down -and $paused -and -not $overlay.Visible
            $fixture.Controls[1].Text='A new choice after selection.'
            $fixture.Refresh()
            [Windows.Forms.Application]::DoEvents()
            [Threading.Thread]::Sleep(45)
            [ScreenTools]::FlushDesktop()
            $null=Update-ClickPause $listPoint $false $now.AddMilliseconds(210)
            $rescanOk=(-not $script:clickPaused) -and $ocrLog.Text -match 'new choice after selection'
            Stop-PendingTranslation
            [Console]::WriteLine("Click hits the original game control: $passThrough / temporarily hidden: $hidden / fresh scan: $rescanOk / resize shortcuts: $scaleOk")
            $clickOk=$passThrough -and $hidden -and $rescanOk
            $soundOk=$null -ne $soundOn -and $null -ne $soundOff
            [Console]::WriteLine("Both local toggle cues loaded: $soundOk")
            $gameFont.Dispose()
            $placement.SelectedIndex=1
            $autoFont.Checked=$false
            $autoColors.Checked=$false
            $settings.FontFamily='Courier New'
            $settings.FontSize=14
            $settings.TextColor=[Drawing.Color]::LightGreen.ToArgb()
            $settings.BoxColor=[Drawing.Color]::DarkSlateGray.ToArgb()
            $customStyle=Get-OverlayStyle $null
            Show-Translation @{ Text='Türkçe çeviri'; Bounds=$target } ([Windows.Forms.Screen]::PrimaryScreen.WorkingArea) $true $true
            $replacementOk=$settings.Placement -eq 'Replace' -and $overlay.Bounds.Contains($target) -and
                $overlay.ForeColor.ToArgb() -eq $settings.TextColor -and $overlay.BackColor.ToArgb() -eq $settings.BoxColor -and
                $customStyle.Family -eq 'Courier New'
            [Console]::WriteLine("On-text placement and custom appearance: $replacementOk")
            $script:uiPassed=$visible -and $firstBound -and $secondBound -and $screenOk -and $dialogueOk -and $failureOk -and $fontOk -and $listOk -and $listPlacementOk -and $highlightOk -and $replacementOk -and $scaleOk -and $clickOk -and $soundOk -and $personalOk -and $personalFallbackOk -and $toggleOk
        } finally { $overlay.Hide(); $fixture.Dispose() }
        Show-GameResearch $panel -SmokeTest
        [Console]::WriteLine('PASS game research window and source navigation controls.')
        $panel.WindowState='Minimized'
        [Windows.Forms.Application]::DoEvents()
        $minimizedOk=-not $panel.Visible -and $tray.Visible
        & $restoreWindow
        [Windows.Forms.Application]::DoEvents()
        $restoredOk=$panel.Visible -and $panel.WindowState -eq 'Normal' -and -not $tray.Visible
        $script:uiPassed=$script:uiPassed -and $minimizedOk -and $restoredOk
        [Console]::WriteLine("Minimize and restore: $minimizedOk / $restoredOk, window=$($panel.Visible)/$($panel.WindowState), tray=$($tray.Visible)")
        $panel.Close()
        return
    }
    Start-WordUpdate
    $timer.Start()
})
[Windows.Forms.Application]::Run($panel)
Stop-PendingTranslation
$client.Dispose()
$timer.Dispose()
$expiry.Dispose()
$listener.Dispose()
$toggleListener.Dispose()
$largerListener.Dispose()
$smallerListener.Dispose()
if ($soundOn) { $soundOn.Dispose() }
if ($soundOff) { $soundOff.Dispose() }
$toggleMenu.Dispose()
$overlay.Dispose()
$importMenu.Dispose()
$tray.Dispose()
$trayMenu.Dispose()
$logo.Image.Dispose()
$panel.Dispose()
$appIcon.Dispose()
if ($script:feedClient) { $feedClient.Dispose() }
$titleFont.Dispose()
$footerFont.Dispose()
if ($UiTest) {
    if (-not $script:uiPassed) { throw 'Window, shortcut or overlay position test failed.' }
    Write-Output 'PASS Windows UI, shortcut configuration and overlay at target bounds.'
}
