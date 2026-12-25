function Test-SourceUrl([string]$url) {
    $uri=$null
    [uri]::TryCreate($url,[UriKind]::Absolute,[ref]$uri) -and $uri.Scheme -eq 'https' -and $uri.Host -and -not $uri.UserInfo
}
function Read-WordPack([string]$content) {
    $terms=@{}
    foreach ($line in ($content.TrimStart([char]0xfeff) -split '\r?\n')) {
        if (-not $line.Trim() -or $line.TrimStart().StartsWith('#')) { continue }
        if ($line.Length -gt 300 -or $line -match '[<>]|[\x00-\x08]' -or $line -notmatch '^\s*([^=\t]+)[=\t]([^=\t]+)$') { throw 'Invalid row' }
        $from=$Matches[1].Trim()
        $to=$Matches[2].Trim()
        if (-not $to -or -not [ScreenTools]::Normalize($from)) { throw 'Empty term' }
        Add-Term $terms $from $to
        if ($terms.Count -gt 5000) { throw 'Large pack' }
    }
    if (-not $terms.Count) { throw 'Empty pack' }
    return $terms
}
function Start-WordUpdate {
    if ($Test -or $UiTest -or -not (Test-SourceUrl $settings.SourceUrl)) { return }
    if ($script:feedClient) { $script:feedClient.Dispose() }
    $handler=[Net.Http.HttpClientHandler]::new()
    $handler.AllowAutoRedirect=$false
    $script:feedClient=[Net.Http.HttpClient]::new($handler)
    $feedClient.Timeout=[TimeSpan]::FromSeconds(8)
    $feedClient.MaxResponseContentBufferSize=524288
    $script:feedTask=$feedClient.GetByteArrayAsync([uri]$settings.SourceUrl)
}
function Complete-WordUpdate {
    if (-not $script:feedTask -or -not $feedTask.IsCompleted -or $script:editing) { return }
    $temp=$feedFile+'.'+[guid]::NewGuid().ToString('N')+'.tmp'
    try {
        $content=[Text.UTF8Encoding]::new($false,$true).GetString($feedTask.GetAwaiter().GetResult())
        $updated=Read-WordPack $content
        if ([IO.File]::Exists($feedFile) -and [IO.File]::ReadAllText($feedFile) -ceq $content) { return }
        [IO.File]::WriteAllText($temp,$content,$utf8)
        if ([IO.File]::Exists($feedFile)) { [IO.File]::Replace($temp,$feedFile,($temp+'.bak')); [IO.File]::Delete($temp+'.bak') }
        else { [IO.File]::Move($temp,$feedFile) }
        Refresh-Terms
        $cache.Clear()
        Reset-TranslationView
        $status.Text="Sözlük güncellendi. $($updated.Count) terim okundu."
    } catch { $status.Text='Sözlük güncellenemedi. Yerel kayıtlar kullanılacak.' }
    finally {
        $script:feedTask=$null
        $feedClient.Dispose()
        if ([IO.File]::Exists($temp)) { [IO.File]::Delete($temp) }
    }
}
