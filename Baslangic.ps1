function Get-OyunStartupPath([string]$directory=[Environment]::GetFolderPath([Environment+SpecialFolder]::Startup)) {
    if ($directory) { Join-Path $directory 'Oyun Sozlugu.lnk' }
}

function Set-OyunStartup([bool]$enabled,[string]$shortcut,[string]$entry) {
    if (-not $shortcut) { throw 'Windows başlangıç klasörü bulunamadı.' }
    if (-not $enabled) {
        if (Test-Path -LiteralPath $shortcut -PathType Leaf) { Remove-Item -LiteralPath $shortcut -ErrorAction Stop }
        return
    }

    $shell=New-Object -ComObject WScript.Shell
    $link=$null
    try {
        $link=$shell.CreateShortcut($shortcut)
        $link.WorkingDirectory=[IO.Path]::GetDirectoryName($entry)
        $launcher=Join-Path $link.WorkingDirectory 'Baslat.exe'
        if (Test-Path -LiteralPath $launcher -PathType Leaf) {
            $link.TargetPath=$launcher
            $link.Arguments='--startup'
        } else {
            $link.TargetPath=Join-Path $PSHOME 'powershell.exe'
            $link.Arguments='-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -STA -File "'+$entry+'" -StartMinimized'
        }
        $link.Description='Windows oturumu açıldığında Oyun Sözlüğü uygulamasını başlatır.'
        $link.Save()
    } finally {
        if ($link) { [void][Runtime.InteropServices.Marshal]::ReleaseComObject($link) }
        [void][Runtime.InteropServices.Marshal]::ReleaseComObject($shell)
    }
}