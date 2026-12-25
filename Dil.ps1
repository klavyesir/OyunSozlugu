$script:translationLanguages=[ordered]@{
    en='İngilizce'; tr='Türkçe'; de='Almanca'; fr='Fransızca'; es='İspanyolca'; it='İtalyanca'; pt='Portekizce'
    ru='Rusça'; uk='Ukraynaca'; pl='Lehçe'; nl='Felemenkçe'; cs='Çekçe'; sv='İsveççe'; da='Danca'
    fi='Fince'; no='Norveççe'; el='Yunanca'; ar='Arapça'; he='İbranice'; ja='Japonca'; ko='Korece'
    'zh-CN'='Çince (Basitleştirilmiş)'; 'zh-TW'='Çince (Geleneksel)'; hi='Hintçe'; id='Endonezce'; vi='Vietnamca'; th='Tayca'
}
function Get-InstalledOcr([string]$code) {
    $tags=@([Windows.Media.Ocr.OcrEngine]::AvailableRecognizerLanguages)
    $preferred=switch ($code) { 'auto' {'en-US'} 'zh-CN' {'zh-Hans'} 'zh-TW' {'zh-Hant'} 'no' {'nb'} default {$code} }
    $match=$tags | Where-Object { $_.LanguageTag -eq $preferred -or $_.LanguageTag.StartsWith($preferred+'-',[StringComparison]::OrdinalIgnoreCase) } | Select-Object -First 1
    if (-not $match -and $code -eq 'auto') { $match=$tags | Select-Object -First 1 }
    if ($match) { [Windows.Media.Ocr.OcrEngine]::TryCreateFromLanguage($match) }
}
function Test-EnglishTurkishDictionary {
    $settings.SourceLanguage -eq 'en' -and $settings.TargetLanguage -eq 'tr'
}
function Test-SameLanguage([string]$first,[string]$second) {
    if (-not $first -or -not $second) { return $false }
    $a=$first.ToLowerInvariant()
    $b=$second.ToLowerInvariant()
    if ($a.StartsWith('zh') -or $b.StartsWith('zh')) { return $a -eq $b }
    ($a -split '-')[0] -eq ($b -split '-')[0]
}
function Test-TurkishText([string]$text) {
    # Require multiple independent Turkish words or unmistakable Turkish letters plus a word.
    $words=[regex]::Matches($text,'[\p{L}]+')
    $count=0
    foreach ($word in $words) {
        $key=[ScreenTools]::Normalize($word.Value)
        if ($key -in @('ve','bir','bu','su','icin','ile','ama','veya','degil','cok','daha','var','yok','ben','sen','biz','siz','onlar','burada','orada','nedir','nasil','neden','simdi','sana','bana','gerek','kadar','sonra','once','mutlaka','sey','yerlerde','derin','nefesler','esyalariniz','esyalarnz','esyalarniz','yerlerdedir','kal','olmali','olmalisin','olmalym','olmalıyım','et','edin','ediyor','ediyorum')) { $count++ }
    }
    ($count -ge 3 -or ($count -ge 1 -and $words.Count -ge 3 -and $text -cmatch '[ğĞşŞıİ]'))
}
function Test-AlreadyDisplayed([string]$source,$bounds) {
    if (-not $script:displayedText -or -not $script:displayedBounds.IntersectsWith($bounds)) { return $false }
    $key=[ScreenTools]::Normalize($source)
    if (-not $key) { return $false }
    foreach ($previous in $script:displayedText) {
        if ($key -eq $previous) { return $true }
        if ($previous.Length -ge 14 -and ($previous -split ' ').Count -ge 3 -and (' '+$key+' ').Contains(' '+$previous+' ')) { return $true }
    }
    return $false
}
