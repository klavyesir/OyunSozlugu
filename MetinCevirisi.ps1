function Get-CachedDialogueBlock($ocr,[Drawing.Rectangle]$capture,[int]$zoom,[Drawing.Point]$point,[int]$radius,[bool]$separateTypography) {
    $key="$capture|$zoom|$point|$radius|$separateTypography"
    if ([object]::ReferenceEquals($script:groupedOcr,$ocr) -and $script:groupedKey -ceq $key) { return $script:groupedBlock }
    $script:groupedOcr=$ocr
    $script:groupedKey=$key
    $script:groupedBlock=Get-DialogueBlock $ocr $capture $zoom $point $radius $separateTypography
    $script:groupedBlock
}
function Get-DialogueBlock($ocr,[Drawing.Rectangle]$capture,[int]$zoom,[Drawing.Point]$point,[int]$radius=24,[bool]$separateTypography=$false) {
    $fragments=@(foreach ($line in $ocr.Lines) {
        $words=@($line.Words | ForEach-Object { $_ })
        if (-not $line.Text.Trim() -or -not $words.Count) { continue }
        $left=[double]::PositiveInfinity
        $top=[double]::PositiveInfinity
        $right=0.0
        $bottom=0.0
        $positioned=@(foreach ($word in $words) {
            $rect=$word.BoundingRect
            $left=[Math]::Min($left,$rect.X)
            $top=[Math]::Min($top,$rect.Y)
            $right=[Math]::Max($right,$rect.Right)
            $bottom=[Math]::Max($bottom,$rect.Bottom)
            if ($word.Text) {
                [pscustomobject]@{ Text=$word.Text; Bounds=[Drawing.Rectangle]::FromLTRB(
                    $capture.Left+[Math]::Floor($rect.X/$zoom), $capture.Top+[Math]::Floor($rect.Y/$zoom),
                    $capture.Left+[Math]::Ceiling($rect.Right/$zoom), $capture.Top+[Math]::Ceiling($rect.Bottom/$zoom)) }
            }
        })
        $box=[Drawing.Rectangle]::FromLTRB(
            $capture.Left+[Math]::Floor($left/$zoom), $capture.Top+[Math]::Floor($top/$zoom),
            $capture.Left+[Math]::Ceiling($right/$zoom), $capture.Top+[Math]::Ceiling($bottom/$zoom))
        [pscustomobject]@{ Text=$line.Text.Trim(); Bounds=$box; Words=$positioned }
    })
    if (-not $fragments.Count) { return }
    $rows=[Collections.Generic.List[object]]::new()
    foreach ($fragment in ($fragments | Sort-Object { $_.Bounds.Top },{ $_.Bounds.Left })) {
        $box=$fragment.Bounds
        $row=$null
        foreach ($candidate in $rows) {
            $other=$candidate.Bounds
            $overlap=[Math]::Min($box.Bottom,$other.Bottom)-[Math]::Max($box.Top,$other.Top)
            $gap=[Math]::Max($box.Left,$other.Left)-[Math]::Min($box.Right,$other.Right)
            if ($overlap -ge [Math]::Min($box.Height,$other.Height)*0.6 -and
                $gap -ge -4 -and $gap -le [Math]::Max(20,[Math]::Min(55,$box.Height*1.5))) {
                $row=$candidate
                break
            }
        }
        if ($row) {
            $row.Parts.Add($fragment)
            $row.Bounds=[Drawing.Rectangle]::Union($row.Bounds,$box)
        } else {
            $parts=[Collections.Generic.List[object]]::new()
            $parts.Add($fragment)
            $rows.Add([pscustomobject]@{ Parts=$parts; Bounds=$box })
        }
    }
    $lines=@(foreach ($row in ($rows | Sort-Object { $_.Bounds.Top },{ $_.Bounds.Left })) {
        $text=($row.Parts | Sort-Object { $_.Bounds.Left } | ForEach-Object { $_.Text }) -join ' '
        $positions=@($row.Parts | ForEach-Object { $_.Words } | Sort-Object { $_.Bounds.Left })
        [pscustomobject]@{ Text=$text; Bounds=$row.Bounds; Words=$positions }
    })

    $best=-1
    $nearest=$radius
    for ($index=0; $index -lt $lines.Count; $index++) {
        if ($radius -gt 24 -and $lines[$index].Text -match '^\s*[0-9A-Za-z]\s*$') { continue }
        $distance=[ScreenTools]::Distance($lines[$index].Bounds,$point)
        if ($distance -lt $nearest) { $best=$index; $nearest=$distance }
    }
    $action=$null
    if ($best -lt 0 -or (Test-DialogueAction $lines[$best].Text)) {
        $card=Find-DialogueCard $lines $point
        if ($card) { $best=$card.Index; $action=$card.Action }
    }
    if ($best -lt 0) { return }
    $choices=Get-DialogueChoices $lines $best
    if ($choices) { return $choices }

    $start=$best
    $end=$best
    $before=[Collections.Generic.List[int]]::new()
    $after=[Collections.Generic.List[int]]::new()
    $length=$lines[$best].Text.Length
    for ($index=$best-1; $index -ge 0; $index--) {
        $upper=$lines[$index]
        if (-not (Test-AdjacentLines $upper $lines[$start])) { continue }
        if ($length+$upper.Text.Length+1 -gt 1000) { break }
        $start=$index
        $before.Add($index)
        $length+=$upper.Text.Length+1
    }
    for ($index=$best+1; $index -lt $lines.Count; $index++) {
        $lower=$lines[$index]
        if (-not (Test-AdjacentLines $lines[$end] $lower)) { continue }
        if ($length+$lower.Text.Length+1 -gt 1000) { break }
        $end=$index
        $after.Add($index)
        $length+=$lower.Text.Length+1
    }

    $before.Reverse()
    $indices=@($before.ToArray())+@($best)+@($after.ToArray())
    $bounds=$lines[$best].Bounds
    $parts=foreach ($line in $lines[$indices]) {
        $bounds=[Drawing.Rectangle]::Union($bounds,$line.Bounds)
        $line.Text
    }
    $text=$parts -join ' '
    if ($separateTypography -and -not $action -and $indices.Count -gt 1) {
        $sections=[Collections.Generic.List[object]]::new()
        foreach ($line in $lines[$indices]) {
            $prev=if ($sections.Count) { $sections[$sections.Count-1] }
            if ($prev -and ([Math]::Max($prev.SampleBounds.Height,$line.Bounds.Height) / [Math]::Max(1,[Math]::Min($prev.SampleBounds.Height,$line.Bounds.Height))) -le 1.35) {
                $prev.Text+=' '+$line.Text
                $prev.Bounds=[Drawing.Rectangle]::Union($prev.Bounds,$line.Bounds)
            } else {
                $sections.Add([pscustomobject]@{Number=$sections.Count+1; Text=$line.Text; Bounds=$line.Bounds; SampleBounds=$line.Bounds; SampleText=$line.Text})
            }
        }
        if ($sections.Count -gt 1 -and $sections.Count -le 8) {
            $marked=($sections | ForEach-Object { "$($_.Number). $($_.Text)" }) -join [Environment]::NewLine
            return [pscustomobject]@{Text=$marked; OriginalText=$text; Items=$sections.ToArray(); IsTypography=$true; Bounds=$bounds; SampleBounds=$lines[$best].Bounds; WordCount=($text -split '\s+').Count}
        }
    }
    [pscustomobject]@{
        Text=$text; Bounds=$bounds; SampleBounds=$lines[$best].Bounds; SampleText=$lines[$best].Text; FirstLine=$lines[$indices[0]].Text
        TriggerBounds=if ($action) { [Drawing.Rectangle]::Union($bounds,$action) } else { $bounds }
        Words=@($lines[$indices] | ForEach-Object { $_.Words })
        WordCount=[regex]::Matches($text,'[\p{L}\p{N}]+(?:[\u0027\u2019][\p{L}]+)?').Count
    }
}

function Test-DialogueAction([string]$text) {
    [ScreenTools]::Normalize($text) -match '^(?:cont[iıl1]nue|continue|devam(?: et)?)$'
}

function Find-DialogueCard($lines,[Drawing.Point]$point) {
    $closest=$null
    $bestDistance=[double]::PositiveInfinity
    for ($i=0; $i -lt $lines.Count; $i++) {
        $action=$lines[$i]
        if (-not (Test-DialogueAction $action.Text)) { continue }
        $size=[Math]::Max(18,$action.Bounds.Height)
        for ($j=$i-1; $j -ge 0; $j--) {
            $body=$lines[$j]
            $gap=$action.Bounds.Top-$body.Bounds.Bottom
            if ($gap -gt [Math]::Max(190,$size*5)) { break }
            if ($gap -lt 5 -or (Test-DialogueAction $body.Text) -or $body.Text -match '^\d{1,2}[.)]\s' -or
                ($body.Text -split '\s+').Count -lt 2) { continue }
            $horizontalGap=[Math]::Max($action.Bounds.Left,$body.Bounds.Left)-[Math]::Min($action.Bounds.Right,$body.Bounds.Right)
            if ($horizontalGap -gt [Math]::Max(285,$size*7)) { continue }
            $region=[Drawing.Rectangle]::Inflate([Drawing.Rectangle]::Union($action.Bounds,$body.Bounds),25,18)
            if (-not $region.Contains($point)) { continue }
            $distance=[ScreenTools]::Distance($action.Bounds,$point)+$gap
            if ($distance -lt $bestDistance) {
                $bestDistance=$distance
                $closest=@{ Index=$j; Action=$action.Bounds }
            }
        }
    }
    $closest
}

function Get-DialogueChoices($lines,[int]$best) {
    $starts=@(for ($i=0; $i -lt $lines.Count; $i++) {
        if ($lines[$i].Text -match '^(?<number>\d{1,2}|[Il|])\s*[.)]\s+(?<body>.+)$') {
            $label=$Matches.number
            $body=$Matches.body
            if ($label -notmatch '^\d+$') {
                $box=$lines[$i].Bounds
                $next=@($lines | Where-Object {
                    $_.Text -match '^2\s*[.)]\s+' -and
                    $_.Bounds.Top -gt $box.Top -and $_.Bounds.Top-$box.Bottom -le [Math]::Max(36,$box.Height*2.2) -and
                    [Math]::Abs($_.Bounds.Left-$box.Left) -le [Math]::Max(18,$box.Height)
                })
                if (-not $next.Count) { continue }
                $label='1'
            }
            [pscustomobject]@{ Index=$i; Number=[int]$label; Body=$body }
        }
    })
    if (-not $starts.Count) { return }
    $items=@(for ($i=0; $i -lt $starts.Count; $i++) {
        $start=$starts[$i]
        $line=$lines[$start.Index]
        $anchor=$line.Bounds
        $bounds=$anchor
        $body=$start.Body
        $pointed=$start.Index -eq $best
        $bottom=$anchor.Bottom
        $limit=if ($i+1 -lt $starts.Count) { $starts[$i+1].Index } else { $lines.Count }
        for ($j=$start.Index+1; $j -lt $limit; $j++) {
            $continuation=$lines[$j]
            $rect=$continuation.Bounds
            if ($rect.Top -gt $bottom+[Math]::Max(12,$anchor.Height*0.95)) { break }
            if ($rect.Top -le $anchor.Top -or $rect.Top -lt $bottom-5 -or
                $rect.Left -lt $anchor.Left+5 -or $rect.Left -gt $anchor.Left+[Math]::Max(105,$anchor.Height*4.5)) { continue }
            $bounds=[Drawing.Rectangle]::Union($bounds,$rect)
            $body+=' '+$continuation.Text
            $bottom=$rect.Bottom
            if ($j -eq $best) { $pointed=$true }
        }
        [pscustomobject]@{
            Number=$start.Number; Text=$body; Bounds=$bounds; SampleBounds=$anchor; SampleText=$line.Text
            Pointed=$pointed
        }
    })
    $selected=-1
    for ($i=0; $i -lt $items.Count; $i++) {
        if ($items[$i].Pointed) { $selected=$i; break }
    }
    if ($selected -lt 0) { return }

    $first=$selected
    while ($first -gt 0 -and (Test-ConsecutiveChoice $items[$first-1] $items[$first])) { $first-- }
    $last=$selected
    while ($last+1 -lt $items.Count -and (Test-ConsecutiveChoice $items[$last] $items[$last+1])) { $last++ }

    $items=@($items[$first..$last])
    $bounds=$items[0].Bounds
    $rows=foreach ($item in $items) {
        $bounds=[Drawing.Rectangle]::Union($bounds,$item.Bounds)
        "$($item.Number). $($item.Text)"
    }
    $text=$rows -join [Environment]::NewLine
    [pscustomobject]@{
        Text=$text; Items=$items; Bounds=$bounds; SampleBounds=$items[0].SampleBounds
        WordCount=($text -split '\s+').Count
    }
}

function Test-ConsecutiveChoice($upper,$lower) {
    $size=[Math]::Max($upper.SampleBounds.Height,$lower.SampleBounds.Height)
    $lower.Number -eq $upper.Number+1 -and
        [Math]::Abs($upper.SampleBounds.Left-$lower.SampleBounds.Left) -le [Math]::Max(18,$size) -and
        $lower.Bounds.Top -gt $upper.SampleBounds.Top -and
        $lower.Bounds.Top-$upper.Bounds.Bottom -le [Math]::Max(36,$size*2.2)
}

function Get-TranslatedChoices([string]$translated,$choices) {
    $parts=[regex]::Matches($translated,'(?s)(?<![\p{L}\p{N}])(?<n>\d{1,2})\s*[.)]\s+(?<t>.*?)(?=(?:\s+\d{1,2}\s*[.)]\s+)|\z)')
    if ($parts.Count -ne $choices.Count) { return }
    for ($i=0; $i -lt $parts.Count; $i++) {
        if ([int]$parts[$i].Groups['n'].Value -ne $choices[$i].Number -or
            -not $parts[$i].Groups['t'].Value.Trim()) { return }
    }
    foreach ($part in $parts) { $part.Groups['t'].Value.Trim() }
}

function Test-AdjacentLines($upper,$lower) {
    if ((Test-DialogueAction $upper.Text) -or (Test-DialogueAction $lower.Text)) { return $false }
    $a=$upper.Bounds
    $b=$lower.Bounds
    $height=[Math]::Max($a.Height,$b.Height)
    $b.Top -gt $a.Top -and $b.Top -ge $a.Bottom-5 -and
        $b.Top-$a.Bottom -le [Math]::Max(12,$height*1.05) -and
        [Math]::Abs($a.Left-$b.Left) -le [Math]::Max(50,$height*2.5) -and
        [Math]::Min($a.Right,$b.Right) -gt [Math]::Max($a.Left,$b.Left)
}

function Convert-TranslationResponse([string]$json,[string]$target='') {
    $response=ConvertFrom-Json -InputObject ('{"response":'+$json+'}')
    if ($target -and (Test-SameLanguage ([string]$response.response[2]) $target)) {
        throw [InvalidOperationException]::new('AlreadyTargetLanguage')
    }
    $translated=@(foreach ($segment in $response.response[0]) {
        if ($segment[0] -is [string]) { $segment[0] }
    }) -join ''
    if (-not $translated.Trim()) { throw 'Çeviri servisi boş yanıt verdi.' }
    $translated.Trim()
}

function Get-ColorPlan($block,[Drawing.Bitmap]$bitmap,[Drawing.Rectangle]$capture,$basePalette) {
    if (-not $basePalette -or $block.Items -or $block.Words.Count -lt 2 -or $block.Words.Count -gt 90) { return }
    $runs=[Collections.Generic.List[object]]::new()
    foreach ($word in $block.Words) {
        $bounds=$word.Bounds
        if (-not $bounds) { continue }
        $local=[Drawing.Rectangle]::new($bounds.X-$capture.X,$bounds.Y-$capture.Y,$bounds.Width,$bounds.Height)
        $sample=[GamePalette]::Sample($bitmap,$local)
        $color=if ($sample) { $sample.Foreground } else { $basePalette.Foreground }
        $last=if ($runs.Count) { $runs[$runs.Count-1] }
        if ($last) {
            $difference=[Math]::Max([Math]::Abs($last.Color.R-$color.R),
                [Math]::Max([Math]::Abs($last.Color.G-$color.G),[Math]::Abs($last.Color.B-$color.B)))
        }
        if ($last -and $difference -le 46) { $last.Text+=' '+$word.Text }
        else { $runs.Add([pscustomobject]@{ Text=$word.Text; Color=$color }) }
    }
    if ($runs.Count -lt 2 -or $runs.Count -gt 7) { return }
    $marked=for ($i=0; $i -lt $runs.Count; $i++) { "ZXQ$($i)QXZ $($runs[$i].Text)" }
    $longest=$runs | Sort-Object { $_.Text.Length } -Descending | Select-Object -First 1
    [pscustomobject]@{ Text=$marked -join ' '; Runs=$runs.ToArray(); BaseColor=$longest.Color }
}

function Read-ColoredTranslation([string]$translation,[int]$count) {
    $marker='Z\s*X\s*Q\s*(?<id>\d+)\s*Q\s*X\s*Z'
    $pattern="(?is)$marker"+'(?<part>.*?)(?='+$marker.Replace('(?<id>\d+)','\d+')+'|\z)'
    $pieces=[regex]::Matches($translation,$pattern)
    if ($pieces.Count -ne $count) { return }
    $seen=[Collections.Generic.HashSet[int]]::new()
    foreach ($piece in $pieces) {
        $id=[int]$piece.Groups['id'].Value
        if ($id -lt 0 -or $id -ge $count -or -not $seen.Add($id) -or -not $piece.Groups['part'].Value.Trim()) { return }
    }
    foreach ($piece in $pieces) {
        [pscustomobject]@{ Text=$piece.Groups['part'].Value.Trim(); Index=[int]$piece.Groups['id'].Value }
    }
}

function Get-KnownColorHighlight([string]$text,$plan,[Drawing.Color]$baseColor) {
    if (-not $plan) { return }
    foreach ($run in $plan.Runs) {
        $known=$script:terms[[ScreenTools]::Normalize($run.Text)]
        if (-not $known -or $run.Color.ToArgb() -eq $baseColor.ToArgb()) { continue }
        $match=[regex]::Match($text,'(?<![\p{L}\p{N}])'+[regex]::Escape($known)+'(?![\p{L}\p{N}])',[Text.RegularExpressions.RegexOptions]::IgnoreCase)
        if (-not $match.Success) { continue }
        if ($match.Index -gt 0) { @{ Text=$text.Substring(0,$match.Index); Color=$baseColor } }
        @{ Text=$match.Value; Color=$run.Color }
        if ($match.Index+$match.Length -lt $text.Length) {
            @{ Text=$text.Substring($match.Index+$match.Length); Color=$baseColor }
        }
        return
    }
}