Add-Type -AssemblyName System.Security
$script:memoryPath=Join-Path $PSScriptRoot 'CeviriBellek.dat'
function Get-MemoryKey($block,$source,$personal) {
    $hash=[Security.Cryptography.SHA256]::Create()
    try {
        $version=if ($block.IsTypography) { 'v3-layout' } else { 'v2' }
        $id=@($version,$settings.SourceLanguage,$settings.TargetLanguage,$settings.Profile,$block.Items.Count,$source,$personal.Text,($personal.Values -join [char]31)) -join [char]0
        [Convert]::ToBase64String($hash.ComputeHash([Text.Encoding]::UTF8.GetBytes($id)))
    } finally { $hash.Dispose() }
}
function Open-Memory {
    $script:history=[Collections.Generic.Dictionary[string,string]]::new([StringComparer]::Ordinal)
    if (-not $settings.Remember -or -not [IO.File]::Exists($script:memoryPath)) { return }
    try {
        $rows=[IO.File]::ReadAllLines($script:memoryPath)
        foreach ($row in ($rows | Select-Object -Last 1500)) {
            if ($row.Length -gt 45 -and $row[44] -eq '|') { $history[$row.Substring(0,44)]=$row.Substring(45) }
        }
        if ($rows.Count -gt 1800) { [IO.File]::WriteAllLines($memoryPath,[string[]]$rows[-1500..-1]) }
    } catch { $history.Clear() }
}
function Save-Translation($key,$value) {
    if (-not $settings.Remember -or -not $key) { return }
    try {
        $json=ConvertTo-Json -InputObject @{Data=$value} -Depth 5 -Compress
        $cipher=[Security.Cryptography.ProtectedData]::Protect([Text.Encoding]::UTF8.GetBytes($json),$null,'CurrentUser')
        $encoded=[Convert]::ToBase64String($cipher)
        [IO.File]::AppendAllText($memoryPath,"$key|$encoded"+[Environment]::NewLine)
        $history[$key]=$encoded
    } catch { $status.Text='Çeviri belleği yazılamadı. Klasör izinlerini kontrol et.' }
}
function Read-Translation($key) {
    if (-not $key -or -not $history.ContainsKey($key)) { return }
    try {
        $bytes=[Security.Cryptography.ProtectedData]::Unprotect([Convert]::FromBase64String($history[$key]),$null,'CurrentUser')
        $entry=ConvertFrom-Json -InputObject ([Text.Encoding]::UTF8.GetString($bytes))
        return ,$entry.Data
    } catch { return }
}
