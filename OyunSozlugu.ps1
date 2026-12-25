param([switch]$Test,[switch]$UiTest,[switch]$ResearchTest,[switch]$StartMinimized)
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Drawing,System.Windows.Forms,System.Runtime.WindowsRuntime,Microsoft.VisualBasic,System.Net.Http
Add-Type -Path (Join-Path $PSScriptRoot 'Windows.cs') -ReferencedAssemblies System,System.Drawing,System.Windows.Forms
[ScreenTools]::EnableDpi()
[Windows.Forms.Application]::EnableVisualStyles()

$null=[Windows.Globalization.Language,Windows.Globalization,ContentType=WindowsRuntime]
$null=[Windows.Media.Ocr.OcrEngine,Windows.Media.Ocr,ContentType=WindowsRuntime]
$null=[Windows.Media.Ocr.OcrResult,Windows.Media.Ocr,ContentType=WindowsRuntime]
$null=[Windows.Graphics.Imaging.BitmapPixelFormat,Windows.Graphics.Imaging,ContentType=WindowsRuntime]
$null=[Windows.Graphics.Imaging.BitmapAlphaMode,Windows.Graphics.Imaging,ContentType=WindowsRuntime]
$null=[Windows.Graphics.Imaging.SoftwareBitmap,Windows.Graphics.Imaging,ContentType=WindowsRuntime]
$asTask=[System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object {
    $_.Name -eq 'AsTask' -and $_.IsGenericMethod -and $_.GetGenericArguments().Count -eq 1 -and
    $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq ('IAsyncOperation'+[char]96+'1')
} | Select-Object -First 1

function Wait-WinRT($operation,[type]$type) {
    $task=$asTask.MakeGenericMethod($type).Invoke($null,@($operation))
    $task.GetAwaiter().GetResult()
}
function Read-GameText([Drawing.Bitmap]$bitmap,[int]$zoom) {
    $scaled=$null
    $graphics=$null
    $image=$null
    try {
        if ($zoom -gt 1) {
            $scaled=[Drawing.Bitmap]::new($bitmap.Width*$zoom,$bitmap.Height*$zoom)
            $graphics=[Drawing.Graphics]::FromImage($scaled)
            $graphics.InterpolationMode=[Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
            $graphics.DrawImage($bitmap,0,0,$scaled.Width,$scaled.Height)
            $bitmap=$scaled
        }
        $pixels=[ScreenTools]::CopyPixels($bitmap)
        if ($zoom -eq 1 -and $script:lastOcr -and $script:lastWidth -eq $bitmap.Width -and [ScreenTools]::SameFrame($pixels,$script:lastPixels)) {
            return $script:lastOcr
        }
        $buffer=[System.Runtime.InteropServices.WindowsRuntime.WindowsRuntimeBufferExtensions]::AsBuffer($pixels)
        $image=[Windows.Graphics.Imaging.SoftwareBitmap]::CreateCopyFromBuffer(
            $buffer,[Windows.Graphics.Imaging.BitmapPixelFormat]::Bgra8,
            $bitmap.Width,$bitmap.Height,[Windows.Graphics.Imaging.BitmapAlphaMode]::Ignore)
        $result=Wait-WinRT ($engine.RecognizeAsync($image)) ([Windows.Media.Ocr.OcrResult])
        if ($zoom -eq 1) {
            $script:lastOcr=$result
            $script:lastPixels=$pixels
            $script:lastWidth=$bitmap.Width
        }
        $result
    } finally {
        if ($image) { $image.Dispose() }
        if ($graphics) { $graphics.Dispose() }
        if ($scaled) { $scaled.Dispose() }
    }
}

. (Join-Path $PSScriptRoot 'Dil.ps1')
. (Join-Path $PSScriptRoot 'Guncelle.ps1')
$feedFile=Join-Path $PSScriptRoot 'GuncelTerimler.txt'
$settingsPath=Join-Path $PSScriptRoot 'Ayarlar.json'
$customPath=Join-Path $PSScriptRoot 'Kelimelerim.txt'
$importPath=Join-Path $PSScriptRoot 'IceAktarilanlar.txt'
$utf8=[Text.UTF8Encoding]::new($true)
$settings=@{
    ScanMode='Auto'; SourceLanguage='en'; TargetLanguage='tr'; SourceUrl=''; Remember=$false; Key=84; Modifiers=3; ToggleKey=119; Hover=$true; Online=$true; Profile='Esoteric Ebb'
    Placement='Below'; Scale=100; ToggleSounds=$true; AutoFont=$true; AutoColors=$true; FontFamily='Segoe UI'; FontSize=12.75
    FontStyle=1; TextColor=[Drawing.Color]::FromArgb(255,240,190).ToArgb(); BoxColor=[Drawing.Color]::FromArgb(20,27,36).ToArgb()
}
$profiles=@('Esoteric Ebb',"Baldur's Gate 3",'Zero Parades','Car Flipper','Genel RPG')
$allowedKeys=@(65..90 + 48..57 + 112..123)
$toggleKeys=112..122
$catalog=Get-Content -LiteralPath (Join-Path $PSScriptRoot 'Sozluk.json') -Raw -Encoding UTF8 | ConvertFrom-Json
if (-not $Test -and -not $UiTest -and (Test-Path -LiteralPath $settingsPath)) {
    try {
        $saved=Get-Content -LiteralPath $settingsPath -Raw -Encoding UTF8 | ConvertFrom-Json
        if ([int]$saved.Key -in $allowedKeys -and [int]$saved.Modifiers -in 1..7) {
            $settings.Key=[int]$saved.Key; $settings.Modifiers=[int]$saved.Modifiers
        }
        if ([int]$saved.ToggleKey -in $toggleKeys) { $settings.ToggleKey=[int]$saved.ToggleKey }
        if (Test-SourceUrl $saved.SourceUrl) { $settings.SourceUrl=$saved.SourceUrl }
        if ($saved.ScanMode -in @('Auto','Pointer','Center','Subtitle','Right')) { $settings.ScanMode=$saved.ScanMode }
        if ($saved.SourceLanguage -eq 'auto' -or ($saved.SourceLanguage -and $translationLanguages.Contains($saved.SourceLanguage))) { $settings.SourceLanguage=$saved.SourceLanguage }
        if ($saved.TargetLanguage -and $translationLanguages.Contains($saved.TargetLanguage)) { $settings.TargetLanguage=$saved.TargetLanguage }
        if ($saved.Remember -is [bool]) { $settings.Remember=$saved.Remember }
        if ($saved.Hover -is [bool]) { $settings.Hover=$saved.Hover }
        if ($saved.Online -is [bool]) { $settings.Online=$saved.Online }
        if ($saved.Profile -in $profiles) { $settings.Profile=$saved.Profile }
        if ([int]$saved.Scale -in 60..200) { $settings.Scale=[int]$saved.Scale }
        if ($saved.ToggleSounds -is [bool]) { $settings.ToggleSounds=$saved.ToggleSounds }
        if ($saved.Placement -in 'Below','Replace') { $settings.Placement=$saved.Placement }
        if ($saved.AutoFont -is [bool]) { $settings.AutoFont=$saved.AutoFont }
        if ($saved.AutoColors -is [bool]) { $settings.AutoColors=$saved.AutoColors }
        if ($saved.FontFamily -is [string] -and $saved.FontFamily.Trim()) { $settings.FontFamily=$saved.FontFamily }
        if ([double]$saved.FontSize -ge 8 -and [double]$saved.FontSize -le 48) { $settings.FontSize=[double]$saved.FontSize }
        if ($null -ne $saved.FontStyle -and [int]$saved.FontStyle -in 0..15) { $settings.FontStyle=[int]$saved.FontStyle }
        if ($null -ne $saved.TextColor) { $settings.TextColor=[int]$saved.TextColor }
        if ($null -ne $saved.BoxColor) { $settings.BoxColor=[int]$saved.BoxColor }
    } catch { }
}
function Save-Settings {
    if (-not $Test -and -not $UiTest) { [IO.File]::WriteAllText($settingsPath,($settings | ConvertTo-Json),$utf8) }
}
function Add-Term([hashtable]$destination,[string]$english,[string]$turkish) {
    $key=[ScreenTools]::Normalize($english)
    if ($key -and $turkish.Trim()) { $destination[$key]=$turkish.Trim() }
}
function Add-TextDictionary([hashtable]$destination,[string[]]$rows) {
    foreach ($row in $rows) {
        if ($row.TrimStart().StartsWith('#')) { continue }
        $columns=$row -split '[=\t]',2
        if ($columns.Count -eq 2) { Add-Term $destination $columns[0] $columns[1] }
    }
}
function Refresh-Terms {
    $script:personalRevision++
    $script:personalTerms=@{}
    $script:terms=@{}
    $script:personalMaxWords=0
    $script:maxWords=0
    if (-not (Test-EnglishTurkishDictionary)) { return }
    foreach ($group in @('Common',$settings.Profile)) {
        $section=$catalog.PSObject.Properties[$group]
        if ($section) {
            foreach ($item in $section.Value.PSObject.Properties) { Add-Term $script:terms $item.Name $item.Value }
        }
    }
    if (-not $Test -and $settings.Profile -eq 'Esoteric Ebb' -and (Test-Path -LiteralPath $importPath)) {
        Add-TextDictionary $script:terms @(Get-Content -LiteralPath $importPath -Encoding UTF8)
    }
    if (-not $Test -and -not $UiTest) {
        if ($settings.SourceUrl -and [IO.File]::Exists($feedFile)) {
            try {
                $remote=Read-WordPack ([IO.File]::ReadAllText($feedFile))
                foreach ($k in $remote.Keys) { $script:terms[$k]=$remote[$k] }
            } catch {}
        }
        foreach ($pack in (Get-ChildItem -LiteralPath $PSScriptRoot -Filter 'Sozluk-*.txt' -File | Sort-Object Name)) {
            Add-TextDictionary $script:terms ([IO.File]::ReadAllLines($pack.FullName))
        }
    }
    if (-not $Test -and (Test-Path -LiteralPath $customPath)) {
        Add-TextDictionary $script:personalTerms @(Get-Content -LiteralPath $customPath -Encoding UTF8)
        foreach ($key in $script:personalTerms.Keys) { $script:terms[$key]=$script:personalTerms[$key] }
    }
    $script:personalMaxWords=($script:personalTerms.Keys | ForEach-Object { ($_ -split ' ').Count } | Measure-Object -Maximum).Maximum
    $script:maxWords=[Math]::Min(10,($script:terms.Keys | ForEach-Object { ($_ -split ' ').Count } | Measure-Object -Maximum).Maximum)
}
Refresh-Terms

. (Join-Path $PSScriptRoot 'Bellek.ps1')
Open-Memory
. (Join-Path $PSScriptRoot 'YerelSozluk.ps1')
$engine=Get-InstalledOcr $settings.SourceLanguage
if (-not $engine) {
    $settings.SourceLanguage='auto'
    $engine=Get-InstalledOcr 'auto'
    Refresh-Terms
}
if (-not $engine) {
    $message='Windows Ayarları → Saat ve dil → Dil ve bölge bölümünde English (United States) dilini ve Optik karakter tanıma özelliğini yükle.'
    if ($Test -or $UiTest) { throw $message }
    [void][Windows.Forms.MessageBox]::Show($message,'Oyun Sözlüğü')
    exit 1
}
$script:starDict=$null
function Find-Matches($ocr,[Drawing.Rectangle]$capture,[int]$zoom,[Drawing.Point]$pointer) {
    foreach ($line in $ocr.Lines) {
        $tokens=@($line.Words | Where-Object { [ScreenTools]::Normalize($_.Text) })
        $i=0
        while ($i -lt $tokens.Count) {
            $parts=@()
            $turkish=$null
            $length=0
            $bestSource=''
            for ($j=$i; $j -lt [Math]::Min($tokens.Count,$i+$script:maxWords); $j++) {
                $parts+=$tokens[$j].Text
                $spoken=$parts -join ' '
                $key=[ScreenTools]::Normalize($spoken)
                if ($script:terms.ContainsKey($key)) {
                    $turkish=$script:terms[$key]; $length=$j-$i+1; $bestSource=$spoken
                }
            }
            if (-not $length -and $script:starDict) {
                $bestSource=$tokens[$i].Text
                $turkish=$script:starDict.Lookup([ScreenTools]::Normalize($bestSource))
                if ($turkish) { $length=1 }
            }
            if (-not $length) { $i++; continue }
            $first=$tokens[$i].BoundingRect
            $last=$tokens[$i+$length-1].BoundingRect
            $left=$capture.X+[Math]::Floor($first.X/$zoom)
            $top=$capture.Y+[Math]::Floor([Math]::Min($first.Y,$last.Y)/$zoom)
            $right=$capture.X+[Math]::Ceiling(($last.X+$last.Width)/$zoom)
            $bottom=$capture.Y+[Math]::Ceiling([Math]::Max($first.Y+$first.Height,$last.Y+$last.Height)/$zoom)
            $box=[Drawing.Rectangle]::FromLTRB($left,$top,$right,$bottom)
            [pscustomobject]@{ Text=$turkish; Source=$bestSource; Bounds=$box; Distance=[ScreenTools]::Distance($box,$pointer) }
            $i+=$length
        }
    }
}

. (Join-Path $PSScriptRoot 'KisiselTerimler.ps1')
. (Join-Path $PSScriptRoot 'MetinCevirisi.ps1')

. (Join-Path $PSScriptRoot 'Baslangic.ps1')
. (Join-Path $PSScriptRoot 'OyunArastirma.ps1')
if ($ResearchTest) {
    $games=@(Get-InstalledGames)
    $ebb=$games | Where-Object SteamId -eq '2057760' | Select-Object -First 1
    if (-not $ebb) { throw 'Esoteric Ebb test installation not found.' }
    $fontNames=[GameTypeface]::DiscoverAsync($ebb.Path).GetAwaiter().GetResult()
    if ($fontNames -notcontains 'AveriaSerifLibre-Bold') { throw 'Known local font not found.' }
    $steam='{"2057760":{"success":true,"data":{"supported_languages":"English, Turkish<br><strong>*</strong>"}}}'
    if ((Read-SteamLanguage $steam '2057760') -ne 'Steam dil listesinde Türkçe var.') { throw 'Steam language response test.' }
    $github='{"items":[{"name":"EsotericEbb-Turkce-Yama","description":"Türkçe çeviri","full_name":"KRANYEN/EsotericEbb-Turkce-Yama","html_url":"https://github.com/KRANYEN/EsotericEbb-Turkce-Yama"},{"name":"Other-Game-Turkce","description":"Aynı dil, farklı oyun","full_name":"another/project","html_url":"https://github.com/another/project"}]}'
    $matches=@(Read-CommunityMatches $github 'Esoteric Ebb')
    if ($matches.Count -ne 1 -or $matches[0].Label -ne 'KRANYEN/EsotericEbb-Turkce-Yama') { throw 'Community translations matching test.' }
    Write-Output ("PASS Installed game discovery ("+$games.Count+"), known local font, Steam language and GitHub response parsing.")
    exit
}

if ($Test) {
    $bitmap=[Drawing.Bitmap]::new(450,190)
    $graphics=[Drawing.Graphics]::FromImage($bitmap)
    $font=[Drawing.Font]::new('Arial',23)
    try {
        $graphics.Clear([Drawing.Color]::White)
        $graphics.DrawString('+24 Strength',$font,[Drawing.Brushes]::Black,15,15)
        $graphics.DrawString('Questing Tree',$font,[Drawing.Brushes]::Black,120,66)
        $area=[Drawing.Rectangle]::new(100,200,450,190)
        $point=[Drawing.Point]::new(210,233)
        $ocr=Read-GameText $bitmap 2
        $matches=@(Find-Matches $ocr $area 2 $point)
        $nearest=$matches | Sort-Object Distance | Select-Object -First 1
        if ($nearest.Text -cne 'Güç' -or -not $nearest.Bounds.Contains($point) -or
            -not ($matches.Text -contains 'Görev Ağacı')) { throw "OCR/position: $($ocr.Text) / $($matches | ConvertTo-Json -Compress -Depth 3)" }
        $settings.Profile='Zero Parades'
        Refresh-Terms
        if ($script:terms['cold read'] -cne 'Ön Bilgisiz Okuma' -or -not $script:terms.ContainsKey('doppelgang')) { throw 'Zero Parades glossary.' }
        $settings.Profile="Baldur's Gate 3"
        Refresh-Terms
        if ($script:terms['saving throw'] -cne 'Kurtarma Atışı') { throw 'BG3 glossary.' }
        $personal=@{}
        Add-TextDictionary $personal @('Strength = GÜÇ TESTİ','# comment',('Bard'+[char]9+'Ozan'))
        if ($personal['strength'] -cne 'GÜÇ TESTİ' -or $personal['bard'] -cne 'Ozan') { throw 'Custom terms.' }
        Test-LocalImport
        $graphics.Clear([Drawing.Color]::White)
        $graphics.DrawString('They are decent.', $font, [Drawing.Brushes]::Black, 20, 6)
        $graphics.DrawString('Perhaps they know.', $font, [Drawing.Brushes]::Black, 20, 39)
        $graphics.DrawString('New paragraph.', $font, [Drawing.Brushes]::Black, 20, 137)
        $ocr=Read-GameText $bitmap 2
        $targetArea=[Drawing.Rectangle]::new(-1920,100,1920,1080)
        if ([ScreenTools]::ScanAnchor($targetArea,'Center') -ne [Drawing.Point]::new(-960,640) -or
            [ScreenTools]::ScanAnchor($targetArea,'Subtitle').Y -ne 985) { throw 'Fixed anchor coordinates' }
        $uiLines=@(
            @('LEVEL 2 WORKSHOP',100,20,210,22),
            @('Two bays, wide driveway',100,52,500,43),
            @('More room for cars. Less lawn to mow.',100,111,430,25)
        )
        $uiOcr=foreach ($line in $uiLines) {
            [pscustomobject]@{Text=$line[0]; Words=@([pscustomobject]@{Text=$line[0]; BoundingRect=[Drawing.Rectangle]::new($line[1],$line[2],$line[3],$line[4])})}
        }
        $uiBlock=Get-DialogueBlock @{Lines=$uiOcr} ([Drawing.Rectangle]::new(0,0,800,500)) 1 ([Drawing.Point]::new(200,71)) 24 $true
        if (-not $uiBlock.IsTypography -or $uiBlock.Items.Count -ne 3 -or $uiBlock.Items[0].SampleBounds.Height -ne 22 -or $uiBlock.Items[1].SampleBounds.Height -ne 43) { throw 'Mixed font layout' }
        $a=[GameTypeface]::Estimate($uiBlock.Items[0].Text,210,22,'Car Flipper',$false)
        $b=[GameTypeface]::Estimate($uiBlock.Items[1].Text,500,43,'Car Flipper',$false)
        if ($a.UseGameFont -or $b.UseGameFont -or $a.Size -ge $b.Size) { throw 'Font size matching' }
        Write-Output 'PASS three distinct UI font areas and font measurement.'
        $nearTop=Get-DialogueBlock $ocr $area 2 ([Drawing.Point]::new(155,225))
        $nearBottom=Get-DialogueBlock $ocr $area 2 ([Drawing.Point]::new(155,255))
        $offsetBlock=Get-DialogueBlock $ocr $area 2 ([Drawing.Point]::new(50,225)) 160
        if (-not $offsetBlock -or $offsetBlock.Text -ne $nearTop.Text) { throw 'Fixed anchor OCR radius' }
        Write-Output 'PASS fixed anchor coordinates and offset label OCR.'
        if ($nearTop.Text -ne 'They are decent. Perhaps they know.' -or $nearBottom.Text -ne $nearTop.Text) {
            throw "Dialogue wrapping test failed: $($ocr.Text) / $($nearTop.Text) / $($nearBottom.Text)"
        }
        $fragments=@(
            @('Strength',20,10,64,16),
            @('comes from practice.',92,12,173,16),
            @('Menu',460,12,90,16),
            @('It takes time.',24,34,95,16)
        )
        $mockLines=foreach ($fragment in $fragments) {
            $bounds=[Drawing.Rectangle]::new($fragment[1],$fragment[2],$fragment[3],$fragment[4])
            [pscustomobject]@{ Text=$fragment[0]; Words=@([pscustomobject]@{ BoundingRect=$bounds }) }
        }
        $fragmented=Get-DialogueBlock @{ Lines=$mockLines } ([Drawing.Rectangle]::new(0,0,600,150)) 1 ([Drawing.Point]::new(115,16))
        if ($fragmented.Text -cne 'Strength comes from practice. It takes time.' -or $fragmented.WordCount -ne 7) {
            throw "Fragmented dialogue regression: $($fragmented.Text)"
        }
        $response='[[["İyiler. ","They are decent.",null,null,1],["Belki biliyorlardır.","Perhaps they know.",null,null,1]],null,"en"]'
        if ((Convert-TranslationResponse $response) -cne 'İyiler. Belki biliyorlardır.') { throw 'Translation response test failed.' }
        $graphics.Clear([Drawing.Color]::MidnightBlue)
        $graphics.FillRectangle([Drawing.Brushes]::PaleGoldenrod,24,21,18,14)
        $palette=[GamePalette]::Sample($bitmap,[Drawing.Rectangle]::new(20,15,90,26))
        if ($palette.Foreground.ToArgb() -ne [Drawing.Color]::PaleGoldenrod.ToArgb() -or
            $palette.Background.ToArgb() -ne [Drawing.Color]::MidnightBlue.ToArgb()) { throw 'Automatic game palette test failed.' }
        $graphics.Clear([Drawing.Color]::FromArgb(8,16,24))
        $red=[Drawing.Color]::FromArgb(150,43,48)
        $gray=[Drawing.Color]::FromArgb(110,118,124)
        $redBrush=[Drawing.SolidBrush]::new($red)
        $grayBrush=[Drawing.SolidBrush]::new($gray)
        try {
            $graphics.FillRectangle($redBrush,19,12,57,13)
            $graphics.FillRectangle($grayBrush,93,12,44,13)
        } finally { $redBrush.Dispose(); $grayBrush.Dispose() }
        $capture=[Drawing.Rectangle]::new(0,0,$bitmap.Width,$bitmap.Height)
        $mixed=@{ Words=@(
            @{ Text='Strength'; Bounds=[Drawing.Rectangle]::new(15,8,66,23) },
            @{ Text='Failure'; Bounds=[Drawing.Rectangle]::new(90,8,55,23) }
        ) }
        $basePalette=[GamePalette]::Sample($bitmap,[Drawing.Rectangle]::new(14,7,135,25))
        $plan=Get-ColorPlan $mixed $bitmap $capture $basePalette
        $segments=@(Read-ColoredTranslation 'ZXQ0QXZ Güç ZXQ1QXZ Başarısız' 2)
        if ($plan.Runs.Count -ne 2 -or $plan.Runs[0].Color.ToArgb() -ne $red.ToArgb() -or
            $plan.Runs[1].Color.ToArgb() -ne $gray.ToArgb() -or $segments.Count -ne 2 -or $segments[1].Text -cne 'Başarısız') {
            throw "Mixed colors failed: $($plan.Runs.Color -join ',') / $($segments.Text -join ',')"
        }
        $cardLines=@(
            @('CONSTITUTION',286,183,239,27),
            @("Your body aches. It’s stiff, as if you’ve slept",318,227,610,27),
            @('for days.',319,266,128,24),
            @('CONTINUE',597,353,251,41)
        )
        $cardOcr=foreach ($row in $cardLines) {
            $bounds=[Drawing.Rectangle]::new($row[1],$row[2],$row[3],$row[4])
            [pscustomobject]@{ Text=$row[0]; Words=@([pscustomobject]@{ BoundingRect=$bounds }) }
        }
        $buttonPoint=[Drawing.Point]::new(745,375)
        $card=Get-DialogueBlock @{ Lines=$cardOcr } ([Drawing.Rectangle]::new(0,0,1159,578)) 1 $buttonPoint
        if (-not $card -or $card.Text -notmatch '^CONSTITUTION Your body aches.*for days\.$' -or
            $card.Bounds.Contains($buttonPoint) -or -not $card.TriggerBounds.Contains($buttonPoint)) {
            throw "Continue button dialogue card: $($card.Text)"
        }
        Write-Output 'PASS dialogue card read from the Continue button, keeping text and clickable trigger separate.'
        $script:personalTerms=@{}
        Add-TextDictionary $script:personalTerms @('Constitution = Bony', 'Saving Throw = Koruma Denemesi', 'Saving = Birikim')
        $script:personalMaxWords=2
        $glossary=New-PersonalTermPlan 'CONSTITUTION: constitution, constitutional, saving throw.'
        if ($glossary.Text -cne 'QZMD0DMZQ: QZMD1DMZQ, constitutional, QZMD2DMZQ.' -or
            (Restore-PersonalTerms 'QZMD0DMZQ: q z m d 1 d m z q ve QZMD2DMZQ.' $glossary) -cne 'Bony: Bony ve Koruma Denemesi.') {
            throw 'Personal terminology case, boundaries, repetition or phrase preference failed.'
        }
        if ((Restore-PersonalTerms 'Anayasa ve anayasal.' $glossary) -or (Restore-PersonalTerms 'QZMD0DMZQ QZMD0DMZQ QZMD2DMZQ' $glossary)) {
            throw 'Invalid personal placeholders must use fallback.'
        }
        $pieces=@(Get-PersonalFallbackParts 'CONSTITUTION: saving throw!')
        if ($pieces.Count -ne 4 -or $pieces[0].Fixed -cne 'Bony' -or $pieces[1].Fixed -cne ': ' -or
            $pieces[2].Fixed -cne 'Koruma Denemesi' -or $pieces[3].Fixed -cne '!') { throw 'Verbatim personal terminology fallback.' }
        Write-Output 'PASS personal terms in paragraphs, case-insensitive matches, longest phrases and intact fallback.'
        $pack=Read-WordPack "Wisdom = Bilgelik`nStrength = Güç"
        if ($pack['strength'] -cne 'Güç' -or (Test-SourceUrl 'http://example.org') -or -not (Test-SourceUrl 'https://example.org/d.txt')) { throw 'Feed validation' }
        $bad=$false
        try { Read-WordPack '<html>error</html>' } catch { $bad=$true }
        if (-not $bad) { throw 'Invalid dictionary accepted' }
        Write-Output 'PASS word source parsing and invalid update rejection.'
        if (-not (Test-TurkishText 'Derin nefesler. Eşyalarınız mutlaka burada bir yerlerdedir.') -or (Test-TurkishText 'It is a wonderful day for adventure.')) { throw 'Target language precheck' }
        if (-not (Test-SameLanguage 'tr-TR' 'tr') -or (Test-SameLanguage 'en' 'tr')) { throw 'Language comparison' }
        $settings.TargetLanguage='de'
        Refresh-Terms
        if ($script:terms.Count -ne 0) { throw 'Dictionary leaked into German' }
        $settings.TargetLanguage='tr'
        Refresh-Terms
        Write-Output 'PASS language safety and dictionary isolation.'
        $example=@{Text='WiSDOM Deep breaths.'; FirstLine='WiSDOM Deep breaths.'}
        $head=Get-GameSkillHeading $example $null
        $hp=New-PersonalTermPlan $example.Text $head
        if ((Restore-PersonalTerms 'QZMD0DMZQ Derin nefesler.' $hp) -cne 'Bilgelik Derin nefesler.') { throw 'Wisdom heading' }
        $pieces=@(Get-PersonalFallbackParts $example.Text $head)
        if ($pieces[0].Fixed -cne 'Bilgelik' -or $pieces[1].Core -cne 'Deep breaths') { throw 'Heading fallback' }
        if (Get-GameSkillHeading @{Text='Wisdom comes with time.'} $null) { throw 'Ordinary sentence' }
        $head=Get-GameSkillHeading @{Text='Wisdom Deep breaths.'} @{Runs=@(@{Text='Wisdom'},@{Text='Deep breaths.'})}
        $hp=New-PersonalTermPlan 'ZXQ0QXZ Wisdom ZXQ1QXZ Deep breaths.' $head
        $runs=@(Read-ColoredTranslation (Restore-PersonalTerms ($hp.Text.Replace('Deep breaths.','Derin nefesler.')) $hp) 2)
        if ($runs[0].Text -cne 'Bilgelik' -or $runs[1].Index -ne 1) { throw 'Color heading' }
        $script:memoryPath=Join-Path $env:TEMP ([guid]::NewGuid().ToString()+'.dat')
        $settings.Remember=$true
        try {
            $id=Get-MemoryKey $example $example.Text $hp
            Save-Translation $id $runs
            Open-Memory
            $savedRuns=Read-Translation $id
            if ($savedRuns[0].Text -cne 'Bilgelik' -or $savedRuns[1].Text -cne 'Derin nefesler.') { throw 'Memory roundtrip' }
            $hp.Values[0]='Sezgi'
            if ((Get-MemoryKey $example $example.Text $hp) -ceq $id) { throw 'Term refresh' }
        } finally { [IO.File]::Delete($memoryPath); $settings.Remember=$false }
        Write-Output 'PASS Wisdom, color, fallback, protected memory reload and dictionary changes.'
        $startupTest=Join-Path ([IO.Path]::GetTempPath()) ('OyunSozlugu-startup-'+[Guid]::NewGuid().ToString('N')+'.lnk')
        try {
            Set-OyunStartup $true $startupTest (Join-Path $PSScriptRoot 'OyunSozlugu.ps1')
            if (-not (Test-Path -LiteralPath $startupTest)) { throw 'Startup shortcut was not created.' }
            $startupShell=New-Object -ComObject WScript.Shell
            $startupLink=$startupShell.CreateShortcut($startupTest)
            $nativeStart=$startupLink.TargetPath -like '*\Baslat.exe' -and $startupLink.Arguments -eq '--startup'
            $scriptStart=$startupLink.Arguments -match '-StartMinimized' -and $startupLink.Arguments -match 'OyunSozlugu\.ps1'
            if (-not ($nativeStart -or $scriptStart)) { throw 'Startup shortcut command.' }
            [void][Runtime.InteropServices.Marshal]::ReleaseComObject($startupLink)
            [void][Runtime.InteropServices.Marshal]::ReleaseComObject($startupShell)
        } finally { Set-OyunStartup $false $startupTest $null }
        if (Test-Path -LiteralPath $startupTest) { throw 'Startup shortcut was not removed.' }
        Write-Output 'PASS mixed red/gray words and startup shortcut enable/disable in a temporary directory.'
        Write-Output 'PASS dialogue grouping, translation response parsing and automatic game colors.'
        Write-Output 'PASS OCR x2, screen coordinates, nearest selection, profiles, custom terms, Esoteric Ebb CSV and StarDict.'
    } finally { $font.Dispose(); $graphics.Dispose(); $bitmap.Dispose() }
    exit
}
. (Join-Path $PSScriptRoot 'Arayuz.ps1')
