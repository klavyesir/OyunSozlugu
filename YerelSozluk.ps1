function Read-LocalizationRows([string]$path,[string]$language) {
    $csv=[Microsoft.VisualBasic.FileIO.TextFieldParser]::new($path)
    try {
        $csv.HasFieldsEnclosedInQuotes=$true
        $csv.SetDelimiters(',')
        if ($csv.EndOfData) { return }
        $fields=$csv.ReadFields()
        if ($fields.Length -lt 2) {
            $delimiter=if ($fields[0] -match ';') { ';' } else { [string][char]9 }
            $csv.Dispose()
            $csv=[Microsoft.VisualBasic.FileIO.TextFieldParser]::new($path)
            $csv.HasFieldsEnclosedInQuotes=$true
            $csv.SetDelimiters($delimiter)
            $fields=$csv.ReadFields()
        }
        if ($fields.Length -lt 2) { return }
        $headers=@($fields | ForEach-Object { [ScreenTools]::Normalize($_) })
        $idColumn=0
        $textColumn=1
        for ($i=0; $i -lt $headers.Count; $i++) {
            if ($headers[$i] -in 'key','id','identifier','string id','string key') { $idColumn=$i }
            if (($language -eq 'en' -and $headers[$i] -in 'en','english','en us','source','original','text','value') -or
                ($language -eq 'tr' -and $headers[$i] -in 'tr','turkce','turkish','tr tr','translation','text','value')) { $textColumn=$i }
        }
        $header=$headers[$idColumn] -in 'key','id','identifier','string id','string key'
        while ($true) {
            if (-not $header -and $fields.Length -gt [Math]::Max($idColumn,$textColumn) -and $fields[$idColumn].Trim()) {
                [pscustomobject]@{ Id=$fields[$idColumn].Trim(); Value=$fields[$textColumn].Trim() }
            }
            if ($csv.EndOfData) { break }
            $header=$false
            $fields=$csv.ReadFields()
        }
    } finally { $csv.Dispose() }
}
function Import-Ebb([string]$englishFolder,[string]$turkishFolder) {
    $english=@{}
    foreach ($file in Get-ChildItem -LiteralPath $englishFolder -Filter '*.csv' -Recurse -File) {
        foreach ($row in Read-LocalizationRows $file.FullName 'en') {
            $key=$file.BaseName+'|'+$row.Id
            if ($english.ContainsKey($key) -and $english[$key] -cne $row.Value) { $english[$key]='' }
            else { $english[$key]=$row.Value }
        }
    }
    $result=@{}
    foreach ($file in Get-ChildItem -LiteralPath $turkishFolder -Filter '*.csv' -Recurse -File) {
        foreach ($row in Read-LocalizationRows $file.FullName 'tr') {
            $source=$english[$file.BaseName+'|'+$row.Id]
            if (-not $source -or $source -match '[\r\n<>{}=/\\]') { continue }
            if ($source.Length -gt 56 -or $source -match '[.!?;:](\s|$)' -or ($source -split '\s+').Count -gt 6) { continue }
            if ($row.Value.Length -gt 75 -or $row.Value -match '[\r\n<>{}\t]' -or ($row.Value -split '\s+').Count -gt 8) { continue }
            if ($source -cne $row.Value -and $row.Value -and ($source -match '\p{L}')) {
                if ($result.ContainsKey($source) -and $result[$source] -cne $row.Value) { $result[$source]='' }
                else { $result[$source]=$row.Value }
            }
        }
    }
    $result
}
function Test-LocalImport {
    $fixture=Join-Path ([IO.Path]::GetTempPath()) ('ebb-'+[Guid]::NewGuid())
    $en=Join-Path $fixture 'English'
    $tr=Join-Path $fixture 'Turkish'
    try {
        $null=[IO.Directory]::CreateDirectory($en)
        $null=[IO.Directory]::CreateDirectory($tr)
        [IO.File]::WriteAllLines((Join-Path $en 'ui.csv'),@('Key,English','SK1,An Odd Potion','LONG,"Skip this, it is a full dialogue sentence."'),$utf8)
        [IO.File]::WriteAllLines((Join-Path $tr 'ui.csv'),@('Key,Turkish','SK1,Tuhaf İksir','LONG,Tam diyalog satırı'),$utf8)
        $pairs=Import-Ebb $en $tr
        if ($pairs.Count -ne 1 -or $pairs['An Odd Potion'] -cne 'Tuhaf İksir') { throw 'Local translation import.' }
        $entry=[Text.Encoding]::UTF8.GetBytes('deneme')
        $index=[byte[]](116,101,115,116,0,0,0,0,0,0,0,0,$entry.Length)
        $path=Join-Path $fixture 'testdict'
        [IO.File]::WriteAllLines($path+'.ifo',@("StarDict's dict ifo file",'version=2.4.2','sametypesequence=m'))
        [IO.File]::WriteAllBytes($path+'.idx',$index)
        [IO.File]::WriteAllBytes($path+'.dict',$entry)
        $local=[StarDictionary]::new($path+'.ifo')
        if ($local.Lookup('test') -cne 'deneme') { throw 'StarDict import.' }
    } finally { if ([IO.Directory]::Exists($fixture)) { [IO.Directory]::Delete($fixture,$true) } }
}
