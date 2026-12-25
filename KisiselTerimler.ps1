function New-PersonalTermPlan([string]$text,$heading) {
    if (-not $script:personalTerms.Count -and -not $heading) { return }
    $maxWords=if ($heading) { [Math]::Max([int]$script:personalMaxWords,$heading.WordCount) } else { $script:personalMaxWords }
    $headingMatch=if ($heading) {
        [regex]::Match($text,'(?i)^\s*(?:ZXQ\d+QXZ\s*)?(?<label>'+[regex]::Escape($heading.Source)+')(?![\p{L}\p{N}])').Groups['label']
    }
    $tokens=[regex]::Matches($text,'[\p{L}\p{N}]+(?:[\u0027\u2019][\p{L}]+)?')
    $parts=[Collections.Generic.List[object]]::new()
    $values=[Collections.Generic.List[string]]::new()
    $request=[Text.StringBuilder]::new()
    $end=0

    for ($i=0; $i -lt $tokens.Count; $i++) {
        $first=$tokens[$i]
        $key=''
        $match=$null
        $lastIndex=$i
        for ($j=$i; $j -lt [Math]::Min($i+$maxWords,$tokens.Count); $j++) {
            $token=$tokens[$j]
            if ($j -gt $i) {
                $previousEnd=$tokens[$j-1].Index+$tokens[$j-1].Length
                $gap=$text.Substring($previousEnd,$token.Index-$previousEnd)
                if ($gap -notmatch '^[ \t\p{Pd}\u0027\u2019]+$') { break }
                $key+=' '
            }
            $key+=[ScreenTools]::Normalize($token.Value)
            if ($script:personalTerms.ContainsKey($key)) {
                $match=$script:personalTerms[$key]
                $lastIndex=$j
            }
        }
        if ($headingMatch -and $headingMatch.Success -and $first.Index -eq $headingMatch.Index) {
            $headingEnd=$headingMatch.Index+$headingMatch.Length
            for ($j=$i; $j -lt [Math]::Min($i+$maxWords,$tokens.Count); $j++) {
                if ($tokens[$j].Index+$tokens[$j].Length -eq $headingEnd) {
                    if ($lastIndex -le $j -or -not $match) {
                        $lastIndex=$j
                        $match=$heading.Text
                    }
                    break
                }
            }
        }
        if (-not $match) { continue }

        $prefix=$text.Substring($end,$first.Index-$end)
        if ($prefix) { $parts.Add(@{ Text=$prefix; Fixed=$false }) }
        [void]$request.Append($prefix).Append("QZMD$($values.Count)DMZQ")
        $values.Add($match)
        $parts.Add(@{ Text=$match; Fixed=$true })
        $end=$tokens[$lastIndex].Index+$tokens[$lastIndex].Length
        $i=$lastIndex
    }
    if (-not $values.Count) { return }

    $tail=$text.Substring($end)
    if ($tail) { $parts.Add(@{ Text=$tail; Fixed=$false }) }
    [void]$request.Append($tail)
    [pscustomobject]@{ Text=$request.ToString(); Values=$values.ToArray(); Parts=$parts.ToArray() }
}

function Restore-PersonalTerms([string]$translated,$plan) {
    if (-not $plan) { return $translated }
    $pattern='(?i)Q\s*Z\s*M\s*D\s*(\d{1,3})\s*D\s*M\s*Z\s*Q'
    $matchesFound=[regex]::Matches($translated,$pattern)
    if ($matchesFound.Count -ne $plan.Values.Count) { return }

    $seen=[Collections.Generic.HashSet[int]]::new()
    $result=[Text.StringBuilder]::new()
    $end=0
    foreach ($match in $matchesFound) {
        $id=[int]$match.Groups[1].Value
        if ($id -ge $plan.Values.Count -or -not $seen.Add($id)) { return }
        [void]$result.Append($translated,$end,$match.Index-$end).Append($plan.Values[$id])
        $end=$match.Index+$match.Length
    }
    [void]$result.Append($translated,$end,$translated.Length-$end)
    $result.ToString()
}

function Get-PersonalFallbackParts([string]$text,$heading) {
    $plan=New-PersonalTermPlan $text $heading
    $parts=if ($plan) { $plan.Parts } else { @(@{Text=$text; Fixed=$false}) }
    foreach ($part in $parts) {
        if ($part.Fixed -or $part.Text -notmatch '[\p{L}\p{N}]') {
            @{ Fixed=$part.Text }
        } elseif ($part.Text -match '(?s)^(?<before>[^\p{L}\p{N}]*)(?<core>.*?[\p{L}\p{N}])(?<after>[^\p{L}\p{N}]*)$') {
            @{ Before=$Matches.before; Core=$Matches.core; After=$Matches.after }
        }
    }
}

function Get-GameSkillHeading($block,$colorPlan) {
    if ($block.Items -or -not $block.Text) { return }
    $labelPattern='animal handling|sleight of hand|constitution|intelligence|investigation|performance|perception|persuasion|intimidation|acrobatics|athletics|deception|medicine|religion|survival|dexterity|strength|charisma|stealth|insight|history|arcana|nature|wisdom'
    $labelPattern=$labelPattern.Replace('i','[iİı]')
    $found=[regex]::Match($block.Text,'(?i)^\s*(?<label>'+$labelPattern+')(?![\p{L}\p{N}])',[Text.RegularExpressions.RegexOptions]::CultureInvariant)
    if (-not $found.Success) { return }
    $source=$found.Groups['label'].Value
    $key=[ScreenTools]::Normalize($source)
    $translated=$script:terms[$key]
    if (-not $translated) { return }

    $letters=[regex]::Matches($source,'\p{L}').Count
    $uppercase=[regex]::Matches($source,'\p{Lu}').Count
    $separateLine=$block.FirstLine -and [ScreenTools]::Normalize($block.FirstLine) -eq $key
    $coloredHeading=$colorPlan -and [ScreenTools]::Normalize($colorPlan.Runs[0].Text) -eq $key
    $difficulty=$block.Text.Substring($found.Index+$found.Length) -match '^\s*(?:\[\s*)?DC\s*\d+\b'
    if (-not ($separateLine -or $coloredHeading -or $difficulty -or $uppercase -ge [Math]::Ceiling($letters*0.6))) { return }
    [pscustomobject]@{ Source=$source; Text=$translated; WordCount=($source -split '\s+').Count }
}