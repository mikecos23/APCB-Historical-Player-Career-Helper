function Get-Games280($path280,$season280,$retro280) {
    if (!$retro280) { return }
    $key280='@'+$retro280+':'
    $book280=(Open-BufferedArchive $path280)
    try {
        $part280=$book280.GetEntry([string]$season280)
        if (!$part280) { return }
        $reader280=[IO.StreamReader]::new($part280.Open())
        try {
            while ($null -ne ($line280=$reader280.ReadLine())) {
                $index280=$line280.IndexOf($key280,[StringComparison]::Ordinal)
                if ($index280 -lt 0) { continue }
                $roles280=$line280.Substring($index280+$key280.Length).Split(';')[0].Split(',')
                $f280=$line280.Split('|')
                $side280=[int]$roles280[0].Substring(0,1)
                $labels280=foreach ($item280 in $roles280) { $item280.Substring(1) }
                $date280=$f280[0].Insert(6,'-').Insert(4,'-')
                if ($f280[1] -ne '0') { $date280+=' #'+$f280[1] }
                $opp280=if ($side280) { 'vs ' } else { '@ ' }
                $ours280=[int]$f280[4+$side280]
                $theirs280=[int]$f280[5-$side280]
                $result280=if ($ours280 -gt $theirs280) {'W'} elseif ($ours280 -lt $theirs280) {'L'} else {'T'}
                [pscustomobject]@{Date=$date280;Team=$f280[2+$side280];Opponent=($opp280+$f280[3-$side280]);Score="$result280 $ours280-$theirs280";Role=($labels280 -join ', ')}
            }
        } finally { $reader280.Dispose() }
    } finally { $book280.Dispose() }
}

function Show-Games280 {
    $ctx280=$script:gameContext280
    if (!$ctx280 -or !$script:nickPlayerId) { return }
    $games280=@(Get-Games280 (Join-Path $PSScriptRoot '../Data/game-logs.zip') $ctx280.Year $ctx280.Retro)
    if (!$games280.Count) {
        [void][Windows.Forms.MessageBox]::Show($form,"No matching starts or pitching decisions for $($ctx280.Name) in $($ctx280.Year). Historical coverage varies. Relief appearances without decisions or saves and substitute appearances are omitted.",'Retrosheet game logs')
        return
    }
    $win280=[Windows.Forms.Form]::new()
    try {
        $win280.Text="$($ctx280.Name)  |  $($ctx280.Year)  |  Starts and pitching decisions"
        $win280.StartPosition='CenterParent'
        $win280.AutoScaleMode='None'
        $win280.Font=$script:statBodyFont
        $area280=[Windows.Forms.Screen]::FromControl($form).WorkingArea
        $unit281=$win280.Font.Height
        $win280.Size=[Drawing.Size]::new([Math]::Min([int](48*$unit281),[int]($area280.Width*0.92)),[Math]::Min([int](34*$unit281),[int]($area280.Height*0.85)))
        $win280.MinimumSize=[Drawing.Size]::new([Math]::Min([int](22*$unit281),$win280.Width),[Math]::Min([int](16*$unit281),$win280.Height))
        $note280=[Windows.Forms.Label]::new()
        $note280.Dock='Top'
        $note280.Font=$win280.Font
        $note280.Padding=[Windows.Forms.Padding]::new(8)
        $note280.Text="Retrosheet  ·  $($games280.Count) games with a start, win, loss or save. Coverage varies.`r`nTeam score first. Role shows batting slot and position, SP or decision."
        $win280.Add_ClientSizeChanged({
            $wrap281=[Math]::Max(100,($win280.ClientSize.Width-24))
            $note280.Height=[Windows.Forms.TextRenderer]::MeasureText($note280.Text,$note280.Font,[Drawing.Size]::new($wrap281,10000),[Windows.Forms.TextFormatFlags]::WordBreak).Height+22
        })
        $list280=[Windows.Forms.DataGridView]::new()
        $list280.Dock='Fill'
        $list280.Font=$win280.Font
        $list280.DefaultCellStyle.Font=$win280.Font
        $list280.EnableHeadersVisualStyles=$false
        $list280.ColumnHeadersDefaultCellStyle.Font=$script:statBoldFont
        $list280.ColumnHeadersDefaultCellStyle.WrapMode='False'
        $list280.DefaultCellStyle.WrapMode='False'
        $list280.ReadOnly=$true
        $list280.AllowUserToAddRows=$false
        $list280.AllowUserToDeleteRows=$false
        $list280.RowHeadersVisible=$false
        $list280.SelectionMode='FullRowSelect'
        $list280.RowTemplate.Height=$win280.Font.Height+10
        $list280.ColumnHeadersHeightSizeMode='AutoSize'
        $list280.AlternatingRowsDefaultCellStyle.BackColor=[Drawing.Color]::AliceBlue
        $win280.Controls.Add($list280)
        $win280.Controls.Add($note280)
        foreach ($col280 in 'Date','Team','Opponent','Score','Role') {
            [void]$list280.Columns.Add($col280,$col280)
            $list280.Columns[$col280].SortMode='NotSortable'
        }
        foreach ($g280 in $games280) {
            [void]$list280.Rows.Add([object[]]@($g280.Date,$g280.Team,$g280.Opponent,$g280.Score,$g280.Role))
        }
        $win280.Add_Load({
            $wrap281=[Math]::Max(100,($win280.ClientSize.Width-24))
            $note280.Height=[Windows.Forms.TextRenderer]::MeasureText($note280.Text,$note280.Font,[Drawing.Size]::new($wrap281,10000),[Windows.Forms.TextFormatFlags]::WordBreak).Height+22
            $total281=[Windows.Forms.SystemInformation]::VerticalScrollBarWidth+32
            foreach ($column281 in $list280.Columns) {
                $width281=$column281.GetPreferredWidth([Windows.Forms.DataGridViewAutoSizeColumnMode]::AllCells,$true)+16
                $column281.MinimumWidth=$width281
                $column281.FillWeight=[single]$width281
                $total281+=$width281
            }
            $win280.Width=[Math]::Min([int]($area280.Width*0.92),[Math]::Max($win280.Width,$total281))
            $list280.AutoSizeColumnsMode='Fill'
        })
        $win280.KeyPreview=$true
        $win280.Add_KeyDown({if ($_.KeyCode -eq 'Escape') { $this.Close() }})
        [void]$win280.ShowDialog($form)
    } finally { $win280.Dispose() }
}

# A single open archive per session, with at most four parsed player seasons.
function Close-BattingCache282 {
    if ($script:logCache282) {
        $script:logCache282.Book.Dispose()
        $script:logCache282=$null
    }
}
function Get-BattingBlock282($path282,$year282,[string]$retro282) {
    if (!$retro282) { return }
    if (!$script:logCache282 -or $script:logCache282.Path -ne $path282) {
        Close-BattingCache282
        $script:logCache282=@{Path=$path282;Book=(Open-BufferedArchive $path282);Blocks=@{};Order=[Collections.ArrayList]::new()}
    }
    $cache282=$script:logCache282
    $key282="$year282/$retro282"
    if ($cache282.Blocks.ContainsKey($key282)) {
        $cache282.Order.Remove($key282)
        [void]$cache282.Order.Add($key282)
        return $cache282.Blocks[$key282]
    }
    # Keep one lightweight season index. Player rows remain in the four-entry cache.
    $season287=([string]$year282).Split('/')[-1]
    if ($cache282.IndexYear -ne $season287) {
        $index287=$cache282.Book.GetEntry("index/$season287")
        $map287=@{}
        if ($index287) {
            $reader287=[IO.StreamReader]::new($index287.Open())
            try {
                $decoder287=[System.Web.Script.Serialization.JavaScriptSerializer]::new()
                $map287=$decoder287.DeserializeObject($reader287.ReadToEnd())
            } finally { $reader287.Dispose() }
        }
        $cache282.IndexMap=$map287
        $cache282.IndexYear=$season287
    }
    $prefix287=if ([string]$year282 -like 'pitch/*') { 'p' } else { 'b' }
    $meta287=$cache282.IndexMap[$prefix287+$retro282]
    $block282=@{Rows=@();Note='No season comparison';Reliable=$false}
    if (!$meta287) { return $block282 }
    $part282=$cache282.Book.GetEntry([string]$meta287[0])
    if (!$part282) { throw "Game log archive is missing $($meta287[0])" }
    if ($part282) {
        $reader282=[IO.StreamReader]::new($part282.Open())
        try {
            $prefix282=$retro282+'~'
            while ($null -ne ($line282=$reader282.ReadLine())) {
                if ($line282.StartsWith($prefix282,[StringComparison]::Ordinal)) {
                    $block282.Rows=@(foreach ($row282 in $line282.Substring($prefix282.Length).Split('~')) {
                        ,($row282.Split('|'))
                    })
                    break
                }
            }
        } finally { $reader282.Dispose() }
    }
    if (!$block282.Rows.Count) { throw "Game log index mismatch for $key282" }
    $block282.Reliable=($meta287[1] -in 'match','diff' -and !$meta287[4])
    $block282.Note=switch ($meta287[1]) {
        'match' { '6 season totals match' }
        'games' { "Season table lists $($meta287[2]) games. Check coverage." }
        'diff' { "Season totals differ ($($meta287[3]))" }
        'partial' { 'Some season totals unavailable' }
        default { 'No unique season comparison' }
    }
    if ($meta287[4]) { $block282.Note+=' · Same-day order uncertain' }
    if ($cache282.Order.Count -ge 4) {
        $cache282.Blocks.Remove($cache282.Order[0])
        $cache282.Order.RemoveAt(0)
    }
    $cache282.Blocks[$key282]=$block282
    [void]$cache282.Order.Add($key282)
    return $block282
}

function Read-Batting282($path282,$year282,[string]$retro282) {
    $block282=Get-BattingBlock282 $path282 $year282 $retro282
    foreach ($row282 in $block282.Rows) { ,$row282 }
}

function Show-Batting282($year282,$link282) {
    $oldCols282=$grid.AutoSizeColumnsMode
    $oldRows282=$grid.AutoSizeRowsMode
    $grid.SuspendLayout()
    try {
        $grid.AutoSizeColumnsMode='None'
        $grid.AutoSizeRowsMode='None'
        Fill-Batting282 $year282 $link282
    } finally {
        $grid.AutoSizeColumnsMode=$oldCols282
        $grid.AutoSizeRowsMode=$oldRows282
        $grid.ResumeLayout($true)
    }
}

function Fill-Batting282($year282,$link282) {
    $grid.Columns.Clear()
    $summary.Visible=$true
    $switchPost.Visible=$false
    $bat283=@()
    $pitch283=@()
    if ($link282 -and $link282[1]) {
        $path283=Join-Path $PSScriptRoot '../Data/player-games.zip'
        $batBlock287=Get-BattingBlock282 $path283 $year282 $link282[1]
        $bat283=$batBlock287.Rows
        $pitchBlock287=Get-BattingBlock282 $path283 "pitch/$year282" $link282[1]
        $pitch283=$pitchBlock287.Rows
    }
    $usePitch283=($pitch283.Count -gt 0 -and ($script:logPitch283 -or !$bat283.Count))
    if ($pitch283.Count -and $bat283.Count) {
        $switchPost.Text=if ($usePitch283) { 'Show batting' } else { 'Show pitching' }
        $switchPost.Visible=$true
    }
    if ($usePitch283) {
        $rows282=$pitch283
        $kind283='pitching'
        $labels282='Date','Team','Opp','Result','Role','Dec','IP','H','R','ER','BB','SO','HR','BF','IBB','HBP','WP','BK','2B','3B','CG','SHO','Park'
    } else {
        $rows282=$bat283
        $kind283='batting'
        $labels282='Date','Team','Opp','Result','Slot','Role','PA','AB','R','H','2B','3B','HR','RBI','BB','SO','SB','CS','HBP','SH','SF','IBB','GIDP','Park'
    }
    if (!$rows282.Count) {
        $summary.Text="$year282  ·  No player lines available. Retrosheet coverage varies."
        [void]$grid.Columns.Add('Status','Game logs')
        [void]$grid.Rows.Add([object[]]@("No matching game lines for $year282"))
        return
    }
    foreach ($label282 in $labels282) {
        [void]$grid.Columns.Add($label282,$label282)
        $col282=$grid.Columns[$label282]
        $col282.SortMode='NotSortable'
        if ($label282 -in 'Date','Team','Opp','Result','Role','Dec','Park') { $col282.DefaultCellStyle.Alignment='MiddleLeft' }
    }
    if ($usePitch283) {
        $grid.Columns['Role'].ToolTipText='SP = starter, RP = relief pitcher'
        $grid.Columns['Dec'].ToolTipText='Win, loss, save or no decision. Log total shows wins and losses.'
        $grid.Columns['IP'].ToolTipText='Innings pitched. .1 means one out and .2 means two outs.'
        $grid.Columns['SHO'].ToolTipText='Complete-game shutout by a starter'
    } else {
        $grid.Columns['Role'].ToolTipText='Starting position, pinch hitter (PH), pinch runner (PR) or other substitute (Sub) when recorded'
        $grid.Columns['Slot'].ToolTipText='Batting order'
    }
    $grid.Columns['Park'].ToolTipText='Retrosheet ballpark ID'
    $grid.Columns['Result'].ToolTipText="Player's team first. A letter alone means no matched score."
    if ($usePitch283) {
        $rates284='W-L','ERA','WHIP'
        $more284='IP','SO','SV','K/9','BB/9'
        $next284=$grid.Columns['BF'].DisplayIndex+1
    } else {
        $rates284='AVG','OBP','SLG','OPS'
        $more284='H','HR','RBI','R','SB'
        $next284=$grid.Columns['SO'].DisplayIndex+1
    }
    # Move display positions only. The original indices still match the archive.
    foreach ($stat284 in ($rates284+$more284)) {
        $name284='YTD '+$stat284
        [void]$grid.Columns.Add($name284,$name284)
        $col284=$grid.Columns[$name284]
        $col284.SortMode='NotSortable'
        $col284.ToolTipText="Season $stat284 through this game, including previous teams"
        $col284.DisplayIndex=$next284
        $next284++
        if ($stat284 -eq $rates284[0]) { $col284.HeaderCell.Style.Font=$script:statBoldFont }
        if ($stat284 -in $more284) { $col284.Visible=$expand284.Checked }
    }
    $grid.Columns['SO'].DividerWidth=if ($usePitch283) { 0 } else { 2 }
    if ($usePitch283) { $grid.Columns['BF'].DividerWidth=2 }
    $info287=if ($usePitch283) { $pitchBlock287 } else { $batBlock287 }
    $script:splitContext285=@{Reliable=$info287.Reliable;Note=$info287.Note;Name=$script:gameContext280.Name;Rows=$rows282;Pitch=$usePitch283}
    $splitButton285.Visible=$true
    $grid.LoadGameRows283([string[][]]$rows282,$script:statBoldFont,$script:theme19.Career,$usePitch283)
    $summary.Text="$year282 $kind283  ·  $($rows282.Count) Retrosheet lines  ·  $($info287.Note)  ·  YTD includes this game."
}

# Use the team's complete schedule, including games the player missed.
function Get-TeamCut290($rows,$year,$club,[int]$played,[int]$length) {
    if (!$club -or $played -lt 1 -or $played -gt $length) { return }
    $key="$year|$club"
    if ($script:schedule290.Key -ne $key) {
        $archive=[IO.Compression.ZipFile]::OpenRead((Join-Path $PSScriptRoot '../Data/game-logs.zip'))
        try {
            $entry=$archive.GetEntry([string]$year)
            if (!$entry) { return }
            $reader=[IO.StreamReader]::new($entry.Open())
            $map=@{}
            try {
                while ($null -ne ($line=$reader.ReadLine())) {
                    $f=$line.Split('|')
                    if ($club -notin $f[2],$f[3]) { continue }
                    $date=$f[0].Insert(6,'-').Insert(4,'-')
                    if ($f[1] -ne '0') { $date+=' #'+$f[1] }
                    if ($map.ContainsKey($date) -or $f[4] -eq $f[5]) { return }
                    $opp=if ($club -eq $f[2]) { '@ '+$f[3] } else { 'vs '+$f[2] }
                    $map[$date]=@(($map.Count+1),$opp)
                }
            } finally { $reader.Dispose() }
            $script:schedule290=@{Key=$key;Map=$map}
        } finally { $archive.Dispose() }
    }
    $map=$script:schedule290.Map
    if ($map.Count -ne $length) { return }
    $last=0
    $count=0
    foreach ($r in $rows) {
        $game=$map[$r[0]]
        if (!$game -or $game[0] -le $last -or $r[1] -ne $club -or $r[2] -ne $game[1]) { return }
        $last=$game[0]
        if ($last -le $played) { $count++ }
    }
    return $count
}

function Get-ProgressTotals290($rows,[int]$count,[bool]$pitch) {
    if ($count -lt 1 -or $count -gt $rows.Count) { return }
    $t=[Splits285]::Total([string[][]]$rows,[int[]](0..($count-1)),$pitch)
    if ($pitch) {
        $wl=$t[23].Split('-')
        return [ordered]@{G=$count;W=$wl[0];L=$wl[1];SV=$t[28];IP=$t[6];ERA=$t[24];WHIP=$t[25];H=$t[7];R=$t[8];ER=$t[9];BB=$t[10];SO=$t[11];HR=$t[12]}
    }
    return [ordered]@{G=$count;BA=$t[24];OBP=$t[25];SLG=$t[26];OPS=$t[27];AB=$t[7];R=$t[8];H=$t[9];'2B'=$t[10];'3B'=$t[11];HR=$t[12];RBI=$t[13];BB=$t[14];SO=$t[15];SB=$t[16];CS=$t[17]}
}

function Get-Gap290($field,$a,$b) {
    if ([string]$a -eq '' -or [string]$b -eq '') { return '-' }
    if ($field -eq 'IP') {
        $outs=(Get-ComparisonOuts $a)-(Get-ComparisonOuts $b)
        $sign=if ($outs -lt 0) {'-'} elseif ($outs -gt 0) {'+'} else {''}
        return ('{0}{1}.{2}' -f $sign,[math]::Floor([math]::Abs($outs)/3),([math]::Abs($outs)%3))
    }
    $fmt=if ($field -eq 'ERA') {'+0.00;-0.00;0.00'} elseif ($field -in 'BA','OBP','SLG','OPS','WHIP') {'+0.000;-0.000;0.000'} else {'+0;-0;0'}
    return ([decimal]$a-[decimal]$b).ToString($fmt,[cultureinfo]::InvariantCulture)
}


# A fixed historical workload isolates the effect of changes in production rate.
function Get-Pace291($c) {
    $saved=$c.Saved
    $actual=$c.Season
    if (!$actual) { return }
    if ($c.Pitch) {
        $used=Get-ComparisonOuts $saved.IP
        $base=Get-ComparisonOuts $actual.IP
        $scale=27
        $unit='IP'
        $rateLabel='per 9 IP'
        $fields='SO','BB','H','HR','ER','R'
        $lower='BB','H','HR','ER','R'
        $small=($used -lt 90)
    } else {
        $used=[int]$saved.AB
        $base=[int]$actual.AB
        $scale=600
        $unit='AB'
        $rateLabel='per 600 AB'
        $fields='H','2B','3B','HR','RBI','R','BB','SO','SB','CS'
        $lower='SO','CS'
        $small=($used -lt 100)
    }
    if ($used -le 0 -or $base -le 0) { return }
    $culture=[cultureinfo]::InvariantCulture
    $result=[Collections.ArrayList]::new()
    foreach ($field in $fields) {
        if ([string]$saved[$field] -notmatch '^[0-9]+$' -or [string]$actual[$field] -notmatch '^[0-9]+$') { continue }
        $a=[decimal]$saved[$field]
        $b=[decimal]$actual[$field]
        $estimate=[math]::Round(($a*$base/$used),0,[MidpointRounding]::AwayFromZero)
        $delta=$estimate-$b
        $impact=if ($field -in $lower) { -$delta } else { $delta }
        [void]$result.Add(@{Cells=[object[]]@($field,($a*$scale/$used).ToString('0.00',$culture),
            ($b*$scale/$base).ToString('0.00',$culture),$estimate,$b,$delta.ToString('+0;-0;0',$culture));Impact=$impact})
    }
    if (!$result.Count) { return }
    $warning=if ($small) { 'Small sample. ' } else { '' }
    $workload=if ($c.Length -gt 0 -and $c.Played -gt 0 -and $c.Played -le $c.Length) {
        $pace=[math]::Round(([decimal]$used*$c.Length/$c.Played),0,[MidpointRounding]::AwayFromZero)
        $amount=if ($c.Pitch) { [Running284]::IP([int]$pace) } else { $pace }
        "Projected $amount $unit."
    } else { 'Schedule pace unavailable.' }
    $text="${warning}Saved $($saved[$unit]) $unit. $workload Historical season $($actual[$unit]) $unit.`r`nRates $rateLabel. At same $unit applies the saved rate to the historical season.`r`nGap = estimated count minus actual. Green favors APC, red favors history."
    return @{Rows=$result;Text=$text;Headers=@('Stat','APC rate','Hist. rate',"At same $unit",'Actual','Gap')}
}

function Show-Progress290 {
    $c=$script:progress290
    $window=$null
    try {
        if (!$c -or !$c.Retro -or !$c.Saved.G) { throw 'Select a player with saved APC appearances and historical logs. Enable replay stats first.' }
        $part=if ($c.Pitch) { "pitch/$($c.Year)" } else { [string]$c.Year }
        $block=Get-BattingBlock282 (Join-Path $PSScriptRoot '../Data/player-games.zip') $part $c.Retro
        if (!$block.Reliable) { throw "Historical game coverage or ordering is uncertain. $($block.Note)" }
        $rows=$block.Rows
        if (@($rows | Where-Object { $_[1] -ne $c.Club }).Count) { throw 'A unique single-team historical season is required for this comparison.' }
        $cut=Get-TeamCut290 $rows $c.Year $c.Club $c.Played $c.Length
        $choices=[ordered]@{}
        if ($cut -gt 0) { $choices["Through $($c.Played) team games"]=$cut }
        if ($c.Saved.G -le $rows.Count) { $choices["First $($c.Saved.G) player appearances"]=$c.Saved.G }
        if (!$choices.Count) { throw 'No equivalent historical sample is available at this point in the replay.' }
        $window=[Windows.Forms.Form]::new()
        $window.Text="$($c.Name) | $($c.Year) $($c.Club) | $($c.Mode) progress"
        $window.StartPosition='CenterParent'
        $window.AutoScaleMode='None'
        $window.Font=[Drawing.Font]::new('Segoe UI',[single][math]::Max(14.0,$script:statBoldFont.Height*0.8),[Drawing.GraphicsUnit]::Pixel)
        $h=$window.Font.Height
        $screen=[Windows.Forms.Screen]::FromControl($form).WorkingArea
        $window.Size=[Drawing.Size]::new([math]::Min($screen.Width-32,44*$h),[math]::Min($screen.Height-48,33*$h))
        $tabs=[Windows.Forms.TabControl]::new()
        $tabs.Dock='Fill'
        $window.Controls.Add($tabs)
        $pace291=Get-Pace291 $c
        $choices['Pace']=$null
        foreach ($label in $choices.Keys) {
            $n=$choices[$label]
            $isPace=($label -eq 'Pace')
            $columns291='Stat','Saved APC','Historical','Difference'
            if (!$isPace) { $values=Get-ProgressTotals290 $rows $n $c.Pitch }
            elseif ($pace291) { $columns291=$pace291.Headers }
            [void]$tabs.TabPages.Add([string]$label)
            $page=$tabs.TabPages[$tabs.TabPages.Count-1]
            if ($isPace -and !$pace291) {
                $empty=[Windows.Forms.Label]::new()
                $empty.Dock='Fill'
                $empty.TextAlign='MiddleCenter'
                $empty.Text='Pace requires a matching season line and positive at-bats or innings on both sides.'
                $page.Controls.Add($empty)
                continue
            }
            $table=[Windows.Forms.DataGridView]::new()
            $table.Dock='Fill'
            $table.ReadOnly=$true
            $table.AllowUserToAddRows=$false
            $table.AllowUserToDeleteRows=$false
            $table.RowHeadersVisible=$false
            $table.EnableHeadersVisualStyles=$false
            $table.ColumnHeadersDefaultCellStyle.BackColor=[Drawing.Color]::FromArgb(13,37,63)
            $table.ColumnHeadersDefaultCellStyle.ForeColor=[Drawing.Color]::White
            $table.DefaultCellStyle.Alignment='MiddleRight'
            $table.ColumnHeadersDefaultCellStyle.Alignment='MiddleRight'
            $table.AlternatingRowsDefaultCellStyle.BackColor=[Drawing.Color]::AliceBlue
            $table.RowTemplate.Height=[int]($h*1.4)
            $table.ColumnHeadersHeight=2*$h
            foreach ($col in $columns291) {
                $i=$table.Columns.Add($col,$col)
                $table.Columns[$i].MinimumWidth=6*$h
                $table.Columns[$i].SortMode='NotSortable'
            }
            $table.AutoSizeColumnsMode='Fill'
            $table.Columns[0].DefaultCellStyle.Alignment='MiddleLeft'
            $table.Columns[0].HeaderCell.Style.Alignment='MiddleLeft'
            if ($isPace) {
                foreach ($item291 in $pace291.Rows) {
                    $idx291=$table.Rows.Add([object[]]$item291.Cells)
                    $cell291=$table.Rows[$idx291].Cells[5]
                    if ($item291.Impact -gt 0) { $cell291.Style.BackColor=[Drawing.Color]::Honeydew }
                    elseif ($item291.Impact -lt 0) { $cell291.Style.BackColor=[Drawing.Color]::MistyRose }
                }
            } else {
            foreach ($field in $values.Keys) {
                $a=$c.Saved[$field]
                $b=$values[$field]
                $gap=Get-Gap290 $field $a $b
                [void]$table.Rows.Add([object[]]@($field,$a,$b,$gap))
            }
            }
            $table.ClearSelection()
            $info=[Windows.Forms.Label]::new()
            $info.Dock='Top'
            $info.Height=5*$h
            $info.Padding=[Windows.Forms.Padding]::new(6)
            $hint=if (!$cut) { 'Team cutoff unavailable. ' } else { '' }
            if ($isPace) { $info.Text=$pace291.Text }
            else { $info.Text="Saved APC minus historical. Live play excluded.`r`n${hint}Last historical appearance $($rows[$n-1][0]).`r`n$($block.Note)" }
            $info.AutoSize=$true
            $info.MaximumSize=[Drawing.Size]::new(($window.ClientSize.Width-24),0)
            $page.Controls.Add($table)
            $page.Controls.Add($info)
        }
        [void]$window.ShowDialog($form)
    } catch {
        [void][Windows.Forms.MessageBox]::Show($form,$_.Exception.Message,'Replay progress')
    } finally { if ($window) { $window.Dispose() } }
}

function Get-Timing292($block,$slot,$expected) {
    if (!$block.Reliable -or [string]$expected -notmatch '^\d+$') { return }
    $count=0
    $dates=@{}
    $appearance=0
    foreach ($game in $block.Rows) {
        $appearance++
        if ($slot -in 'W','SV') {
            $add=[int]($game[5].Split('/') -contains $slot)
        } else {
            $raw=$game[[int]$slot]
            if ([string]$raw -notmatch '^\d+$') { return }
            $add=[int]$raw
        }
        if ($count+$add -gt [int]$expected) { return }
        for ($i=0;$i -lt $add;$i++) {
            $count++
            $dates[$count]="$($game[0])  (#$appearance)"
        }
    }
    if ($count -eq [int]$expected) { return $dates }
}

function Get-Targets292($ctx,$block) {
    # Field, log index or decision, season interval, career interval.
    if ($ctx.Pitch) {
        $rules=@(@('W','W',5,50),@('SO',11,20,500),@('SV','SV',10,100))
    } else {
        $rules=@(@('H',9,50,500),@('HR',12,10,100),@('RBI',13,25,500),@('R',8,25,500),@('2B',10,10,100),@('SB',16,10,100))
    }
    $past=@{}
    foreach ($row in $ctx.Rows) {
        if ([string]$row[0] -notmatch '^\d{4}$' -or [int]$row[0] -ge [int]$ctx.Year) { continue }
        $yr=[string]$row[0]
        if (!$past.ContainsKey($yr) -or $row[2] -eq 'Total') { $past[$yr]=$row }
        elseif (!$past[$yr] -or $past[$yr][2] -ne 'Total') { $past[$yr]=$null }
    }
    foreach ($rule in $rules) {
        $key,$slot,$step,$careerStep=$rule
        $index=[array]::IndexOf($ctx.Columns,$key)
        if ($index -lt 0 -or [string]$ctx.Saved[$key] -notmatch '^\d+$') { continue }
        $now=[int]$ctx.Saved[$key]
        $previous=0
        $high=-1
        $valid=$true
        foreach ($yr in ($past.Keys | Sort-Object)) {
            $line=$past[$yr]
            if (!$line -or [string]$line[$index] -notmatch '^\d+$') { $valid=$false; break }
            $v=[int]$line[$index]
            $previous+=$v
            if ($v -gt $high) { $high=$v; $bestYear=$yr }
        }
        $dates=Get-Timing292 $block $slot $ctx.Actual[$key]
        $last=$now-($now%$step)
        $targets=[Collections.ArrayList]::new()
        if ($last) { [void]$targets.Add(@('Season',$last,0)) }
        [void]$targets.Add(@('Season',($last+$step),0))
        if ($valid -and $high -ge 0) {
            [void]$targets.Add(@("Best $high ($bestYear)",($high+1),0))
        }
        if ($valid) {
            $career=$previous+$now
            $mark=$career-($career%$careerStep)
            if ($mark -gt $previous) { [void]$targets.Add(@('Career',$mark,$previous)) }
            [void]$targets.Add(@('Career',($mark+$careerStep),$previous))
        }
        foreach ($target in $targets) {
            $label,$goal,$base=$target
            $value=$base+$now
            $needed=$goal-$base
            $when=if ($null -eq $dates) { 'Unavailable' } elseif ($dates.ContainsKey($needed)) { $dates[$needed] } else { 'Not reached' }
            $state=if ($value -ge $goal) {
                if ($label -like 'Best*') { 'New best' } else { 'Reached' }
            } elseif ($label -like 'Best*' -and $value -eq $high) { 'Tied best' } else { "$($goal-$value) to go" }
            [pscustomobject]@{Stat=$key;Type=$label;Count=$value;Goal=$goal;Status=$state;When=$when}
        }
    }
}

function Show-Targets292 {
    $ctx=$script:targets292
    $dlg=$null
    try {
        if (!$ctx) { throw 'Enable replay stats and select a player with saved appearances and a verified season total. For traded players all club rows must match.' }
        $part=if ($ctx.Pitch) { "pitch/$($ctx.Year)" } else { [string]$ctx.Year }
        $block=Get-BattingBlock282 (Join-Path $PSScriptRoot '../Data/player-games.zip') $part $ctx.Retro
        $items=@(Get-Targets292 $ctx $block)
        if (!$items.Count) { throw 'No saved milestone statistics available.' }
        $dlg=[Windows.Forms.Form]::new()
        $dlg.Text="$($ctx.Name) | $($ctx.Year) | $($ctx.Mode) replay milestones"
        $dlg.StartPosition='CenterParent'
        $dlg.AutoScaleMode='None'
        $dlg.Font=[Drawing.Font]::new('Segoe UI',[single][math]::Max(14.0,$script:statBoldFont.Height*0.8),[Drawing.GraphicsUnit]::Pixel)
        $height292=$dlg.Font.Height
        $area=[Windows.Forms.Screen]::FromControl($form).WorkingArea
        $dlg.Size=[Drawing.Size]::new([math]::Min($area.Width-32,48*$height292),[math]::Min($area.Height-48,34*$height292))
        $view=[Windows.Forms.DataGridView]::new()
        $view.Dock='Fill'
        $view.ReadOnly=$true
        $view.AllowUserToAddRows=$false
        $view.AllowUserToDeleteRows=$false
        $view.RowHeadersVisible=$false
        $view.EnableHeadersVisualStyles=$false
        $view.ColumnHeadersDefaultCellStyle.BackColor=[Drawing.Color]::FromArgb(13,37,63)
        $view.ColumnHeadersDefaultCellStyle.ForeColor=[Drawing.Color]::White
        $view.AlternatingRowsDefaultCellStyle.BackColor=[Drawing.Color]::AliceBlue
        $view.RowTemplate.Height=[int](1.5*$height292)
        $view.ColumnHeadersHeight=2*$height292
        $weights=4,11,5,5,8,13
        foreach ($caption in 'Stat','Target','Current','Goal','Replay','Historical date (# app.)') {
            $j=$view.Columns.Add($caption,$caption)
            $col=$view.Columns[$j]
            $col.MinimumWidth=[int]($weights[$j]*$height292*0.86)
            $col.FillWeight=$weights[$j]
            $col.SortMode='NotSortable'
            if ($j -in 2,3) { $col.DefaultCellStyle.Alignment='MiddleRight' }
        }
        $view.AutoSizeColumnsMode='Fill'
        foreach ($item in $items) {
            $i=$view.Rows.Add([object[]]@($item.Stat,$item.Type,$item.Count,$item.Goal,$item.Status,$item.When))
            if ($item.Count -ge $item.Goal) { $view.Rows[$i].Cells[4].Style.BackColor=[Drawing.Color]::FromArgb(198,238,214) }
            elseif ($item.Status -eq 'Tied best') { $view.Rows[$i].Cells[4].Style.BackColor=[Drawing.Color]::LemonChiffon }
        }
        $info=[Windows.Forms.Label]::new()
        $info.Dock='Top'
        $info.AutoSize=$true
        $info.Padding=[Windows.Forms.Padding]::new(8)
        $info.MaximumSize=[Drawing.Size]::new(($dlg.ClientSize.Width-24),0)
        $info.Text="Saved replay through $($ctx.Saved.G) appearances. Career adds prior historical seasons. Best shows the previous high.`r`nDates show when the player reached the goal in $($ctx.Year) historically. Unverified dates are unavailable."
        $dlg.Controls.Add($view)
        $dlg.Controls.Add($info)
        $dlg.Add_Shown({ $view.ClearSelection() })
        [void]$dlg.ShowDialog($form)
    } catch { [void][Windows.Forms.MessageBox]::Show($form,$_.Exception.Message,'Replay milestones') }
    finally { if ($dlg) { $dlg.Dispose() } }
}

# Store counts only. Widening a window never interpolates missed appearances.
function Get-Point293($s,$pitch) {
    $fields=if ($pitch) { 'H R ER BB SO HR' } else { 'AB R H 2B 3B HR RBI BB SO SB CS HBP SF' }
    $p=@{G=[int]$s.G}
    foreach ($key in $fields.Split()) {
        if ([string]$s[$key] -notmatch '^\d+$') { return }
        $p[$key]=[int]$s[$key]
    }
    if ($pitch) {
        $p.Outs=Get-ComparisonOuts $s.IP
        if ($null -eq $p.Outs) { return }
    }
    return $p
}

function Get-Delta293($end,$start,$pitch) {
    if (!$start -or !$end -or $end.G -le $start.G) { return }
    $diff=@{}
    foreach ($key in $end.Keys) {
        if ($null -eq $start[$key] -or $end[$key] -lt $start[$key]) { return }
        $diff[$key]=$end[$key]-$start[$key]
    }
    # Reuse the historical totals engine for the same rounding and IP convention.
    $line=[string[]]::new(24)
    $line[5]=''
    $names=if ($pitch) { 'Outs H R ER BB SO HR' } else { 'PA AB R H 2B 3B HR RBI BB SO SB CS HBP SH SF' }
    $i=6
    foreach ($field in $names.Split()) { $line[$i]=[string]$diff[$field]; $i++ }
    $v=Get-ProgressTotals290 (,$line) 1 $pitch
    $v['G']=$diff.G
    return $v
}

function Save-Point293($ctx,$identity293,$root293) {
    $point=Get-Point293 $ctx.Saved $ctx.Pitch
    if (!$point) { return }
    $sha=[Security.Cryptography.SHA256]::Create()
    try { $key=[BitConverter]::ToString($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes($identity293))).Replace('-','') }
    finally { $sha.Dispose() }
    $path=Join-Path $root293 ($key+'.json')
    $codec=[System.Web.Script.Serialization.JavaScriptSerializer]::new()
    $points=@{}
    if ([IO.File]::Exists($path)) {
        $old=$codec.DeserializeObject([IO.File]::ReadAllText($path))
        foreach ($k in $old.Keys) {
            $entry=@{}
            foreach ($f in $point.Keys) { $entry[$f]=$old[$k][$f] }
            if ([int]$k -gt $point.G) { $points=@{}; break }
            if ([int]$k -eq $point.G) {
                $same=$true
                foreach ($f in $point.Keys) { if ($entry[$f] -ne $point[$f]) { $same=$false; break } }
                if ($same) { $points[$k]=$entry; continue }
                $points=@{}; break
            }
            $reset293=$false
            foreach ($f in $point.Keys) { if ($point[$f] -lt $entry[$f]) { $reset293=$true; break } }
            if ($reset293) { $points=@{}; break }
            $points[$k]=$entry
        }
    }
    $id293=[string]$point.G
    if (!$points.ContainsKey($id293)) {
        $points[$id293]=$point
        [void][IO.Directory]::CreateDirectory($root293)
        $tmp=$path+'.'+[guid]::NewGuid().ToString('N')+'.tmp'
        try {
            [IO.File]::WriteAllText($tmp,$codec.Serialize($points))
            if ([IO.File]::Exists($path)) { [IO.File]::Replace($tmp,$path,($tmp+'.bak'))
                [IO.File]::Delete(($tmp+'.bak')) }
            else { [IO.File]::Move($tmp,$path) }
        } finally { if ([IO.File]::Exists($tmp)) { [IO.File]::Delete($tmp) } }
    }
    $zero=@{}
    foreach ($k in $point.Keys) { $zero[$k]=0 }
    $points['0']=$zero
    return $points
}

function Get-Rolling293($rows,$pitch,$n) {
    $metric=if ($pitch) { 'ERA' } else { 'OPS' }
    for ($end=$n;$end -le $rows.Count;$end++) {
        $start=$end-$n
        $slice=$rows[$start..($end-1)]
        $v=Get-ProgressTotals290 $slice $n $pitch
        $score=if ([string]$v[$metric] -ne '') { [decimal]$v[$metric] }
        [pscustomobject]@{End=$end;Span=($slice[0][0]+' to '+$slice[-1][0]);Values=$v;Score=$score}
    }
}

function Show-Trends293 {
    $dlg=$null
    try {
        $ctx=$script:trend293
        if (!$ctx) { throw 'Select a batting or pitching season first.' }
        $part=if ($ctx.Pitch) { "pitch/$($ctx.Year)" } else { [string]$ctx.Year }
        $block=Get-BattingBlock282 (Join-Path $PSScriptRoot '../Data/player-games.zip') $part $ctx.Retro
        $logs=if ($block.Reliable) { ,$block.Rows } else { ,@() }
        $fields=if ($ctx.Pitch) { 'IP ERA WHIP H ER BB SO HR' } else { 'AB H HR RBI BB SO BA OBP SLG OPS' }
        $metric=if ($ctx.Pitch) { 'ERA' } else { 'OPS' }
        $dlg=[Windows.Forms.Form]::new()
        $dlg.Text="$($ctx.Name) | $($ctx.Year) | $($ctx.Mode) performance trends"
        $dlg.StartPosition='CenterParent'
        $dlg.AutoScaleMode='None'
        $dlg.Font=[Drawing.Font]::new('Segoe UI',[single][math]::Max(14.0,$script:statBoldFont.Height*0.8),[Drawing.GraphicsUnit]::Pixel)
        $h=$dlg.Font.Height
        $area=[Windows.Forms.Screen]::FromControl($form).WorkingArea
        $dlg.Size=[Drawing.Size]::new([math]::Min($area.Width-32,78*$h),[math]::Min($area.Height-48,32*$h))
        $tabs=[Windows.Forms.TabControl]::new()
        $tabs.Dock='Fill'
        $dlg.Controls.Add($tabs)
        foreach ($n in 7,15,30) {
            [void]$tabs.TabPages.Add("$n appearances")
            $page=$tabs.TabPages[$tabs.TabPages.Count-1]
            $view=[Windows.Forms.DataGridView]::new()
            $view.Dock='Fill'
            $view.ReadOnly=$true
            $view.AllowUserToAddRows=$false
            $view.AllowUserToDeleteRows=$false
            $view.RowHeadersVisible=$false
            $view.EnableHeadersVisualStyles=$false
            $view.ColumnHeadersDefaultCellStyle.BackColor=[Drawing.Color]::FromArgb(13,37,63)
            $view.ColumnHeadersDefaultCellStyle.ForeColor=[Drawing.Color]::White
            $view.AlternatingRowsDefaultCellStyle.BackColor=[Drawing.Color]::AliceBlue
            $view.RowTemplate.Height=[int](1.5*$h)
            $view.ColumnHeadersHeight=2*$h
            foreach ($name in (@('Stretch','Dates or appearances')+$fields.Split())) {
                $i=$view.Columns.Add($name,$name)
                $col=$view.Columns[$i]
                $w=if ($i -eq 0) { 11 } elseif ($i -eq 1) { 17 } else { 4.5 }
                $col.MinimumWidth=[int]($h*$w)
                $col.FillWeight=$w
                $col.SortMode='NotSortable'
                if ($i -ge 2) { $col.DefaultCellStyle.Alignment='MiddleRight'; $col.HeaderCell.Style.Alignment='MiddleRight' }
            }
            $view.AutoSizeColumnsMode='Fill'
            function Add-Window293($title,$span,$values,$shade) {
                $cells=@($title,$span)
                foreach ($key in $fields.Split()) { $cells+=([string]$values[$key]) }
                $rowIndex=$view.Rows.Add([object[]]$cells)
                if ($shade) { $view.Rows[$rowIndex].DefaultCellStyle.BackColor=[Drawing.Color]::FromName($shade) }
            }
            $windows=@(Get-Rolling293 $logs $ctx.Pitch $n)
            $g=[int]$ctx.Saved.G
            $notice='No verified saved replay for this season.'
            if ($ctx.Points) {
                $notice="Saved through appearance $g. The helper records totals when you view this player."
                foreach ($stop in $g,($g-$n)) {
                    if ($stop -lt $n) { continue }
                    $start=$stop-$n
                    $v=Get-Delta293 $ctx.Points[[string]$stop] $ctx.Points[[string]$start] $ctx.Pitch
                    if ($v) {
                        $label=if ($stop -eq $g) { 'APC latest' } else { 'APC previous' }
                        Add-Window293 $label "#$($start+1) to #$stop" $v 'Honeydew'
                    } elseif ($stop -eq $g) { $notice+=" Missing snapshot at #$start. Revisit after $n more appearances." }
                }
                if ($g -lt $n) { $notice+=" Needs $($n-$g) more appearances." }
                if ($g -ge $n -and $g -le $logs.Count) {
                    $matched=$windows[$g-$n]
                    Add-Window293 'Historical at APC G' $matched.Span $matched.Values 'LightCyan'
                }
            } elseif ($ctx.SaveError) { $notice='Local replay snapshots unavailable.' }
            if ($windows.Count) {
                $ranked=@($windows | Where-Object { $null -ne $_.Score } | Sort-Object -Property @{Expression='Score';Descending=(!$ctx.Pitch)},End)
                if ($ranked.Count) {
                    Add-Window293 "Best $metric" $ranked[0].Span $ranked[0].Values 'PaleGreen'
                    if ($ranked[-1].Score -ne $ranked[0].Score) { Add-Window293 "Worst $metric" $ranked[-1].Span $ranked[-1].Values 'MistyRose' }
                }
                for ($j=$windows.Count-1;$j -ge 0;$j--) {
                    $item=$windows[$j]
                    Add-Window293 "Historical #$($item.End)" $item.Span $item.Values $null
                }
            } elseif (!$block.Reliable) { $notice+=' Historical order or coverage unverified.' }
            else { $notice+=" Only $($logs.Count) historical appearances." }
            $info=[Windows.Forms.Label]::new()
            $info.AutoSize=$true
            $info.MaximumSize=[Drawing.Size]::new(($dlg.ClientSize.Width-24),0)
            $info.Padding=[Windows.Forms.Padding]::new(8)
            $info.Dock='Top'
            $info.Text="$notice`r`nHistorical rows end at the numbered appearance, newest first. Best and worst use full $n-appearance windows ranked by $metric. No minimum AB or IP."
            $page.Controls.Add($view)
            $page.Controls.Add($info)
            $view.ClearSelection()
        }
        [void]$dlg.ShowDialog($form)
    } catch { [void][Windows.Forms.MessageBox]::Show($form,$_.Exception.Message,'Performance trends') }
    finally { if ($dlg) { $dlg.Dispose() } }
}

# All comparisons use one saved endpoint. Never infer an APC event date.
function Get-ReplayStories294($ctx,$block,$points) {
    if (!$ctx -or !$ctx.Saved.G) { return }
    $g=[int]$ctx.Saved.G
    $pitch=$ctx.Pitch
    $name=$ctx.Name
    $year=$ctx.Year
    $saved=$ctx.Saved
    $valid=$block -and $block.Reliable -and $block.Rows.Count -eq [int]$ctx.Actual.G -and $g -le $block.Rows.Count
    if ($valid -and $g -ge 3) {
        $then=Get-ProgressTotals290 $block.Rows $g $pitch
        $full=Get-ProgressTotals290 $block.Rows $block.Rows.Count $pitch
        if ($pitch) {
            $rules=@(@('W',5,'wins','win','W'),@('SV',10,'saves','save','SV'),@('SO',20,'strikeouts','strikeout',11))
        } else {
            $rules=@(@('RBI',25,'RBI','RBI',13),@('HR',10,'home runs','home run',12),@('H',50,'hits','hit',9),@('SB',10,'steals','steal',16))
        }
        $leader=$null
        $timing=$null
        $weight=0
        foreach ($rule in $rules) {
            $key,$step,$plural,$single,$slot=$rule
            if ([string]$saved[$key] -notmatch '^\d+$' -or [string]$ctx.Actual[$key] -notmatch '^\d+$' -or
                $null -eq $full[$key] -or [int]$full[$key] -ne [int]$ctx.Actual[$key]) { continue }
            $now=[int]$saved[$key]
            $old=[int]$then[$key]
            $gap=[math]::Abs($now-$old)
            if ($gap/$step -gt $weight) {
                $weight=$gap/$step
                $noun=if ($now -eq 1) { $single } else { $plural }
                $leader="Through $g appearances, $name has $now $noun in the saved replay compared with $old in $year."
            }
            if (!$timing -and $now -ge $step) {
                $goal=$now-($now%$step)
                if ($goal -gt $old -and $goal -le [int]$full[$key]) {
                    $dates=Get-Timing292 $block $slot $ctx.Actual[$key]
                    if ($dates -and $dates.ContainsKey($goal)) {
                        $timing="$name already has $goal $plural by appearance #$g in the saved replay. In $year that mark came on $($dates[$goal])."
                        if ($now -gt $goal) { $timing="$name passed $goal $plural by appearance #$g in the saved replay. In $year that mark came on $($dates[$goal])." }
                    }
                }
            }
        }
        if ($leader) { @{Topic='matched294';Text=$leader} }
        if ($timing) { @{Topic='timing294';Text=$timing} }
    }
    if (!$points) { return }
    foreach ($n in 7,15,30) {
        if ($g -le $n) { continue }
        $recent=Get-Delta293 $points[[string]$g] $points[[string]($g-$n)] $pitch
        if (!$recent) { continue }
        $prior=Get-Delta293 $points[[string]($g-$n)] $points[[string]($g-2*$n)] $pitch
        if ($pitch) {
            if ((Get-ComparisonOuts $recent.IP) -lt 9) { continue }
            $text="In his last $n saved replay appearances, $name posted a $($recent.ERA) ERA over $($recent.IP) IP with $($recent.SO) K."
            if ($prior -and (Get-ComparisonOuts $prior.IP) -ge 9) { $text+=" His ERA over the previous $n was $($prior.ERA)." }
        } else {
            if ($recent.AB -lt 10) { continue }
            $text="In his last $n saved replay appearances, $name went $($recent.H) for $($recent.AB) with a $($recent.OPS) OPS."
            if ($prior -and $prior.AB -ge 10) { $text+=" His OPS over the previous $n was $($prior.OPS)." }
        }
        @{Topic='recent294';Text=$text}
        break
    }
}

function Read-Stories294($ctx,$points) {
    $block=$null
    if ($ctx.Retro) {
        $part=if ($ctx.Pitch) { "pitch/$($ctx.Year)" } else { [string]$ctx.Year }
        $block=Get-BattingBlock282 (Join-Path $PSScriptRoot '../Data/player-games.zip') $part $ctx.Retro
    }
    Get-ReplayStories294 $ctx $block $points
}

# Saved-season audit. Record IDs are local to one BBPLAYER snapshot.

# Independent replay model. Only verified replay factors may override neutral context.
function Get-RunContext2100([double]$rate,[double]$league=1,[double]$park=1) {
    foreach ($v in $rate,$league,$park) {
        if ($v -le 0 -or [double]::IsNaN($v) -or [double]::IsInfinity($v)) { throw 'Invalid replay run environment' }
    }
    return ($rate*$league*$park)
}

function Get-Environment2100($ledger) {
    $reason=if (!$ledger.Balanced) { 'Check schedule and statistical totals' }
        elseif ($ledger.Years -ne 1) { 'Mixed or unknown player years' }
        elseif ($ledger.Starts -le 0 -or $ledger.Starts%2 -or $ledger.Wins*2 -ne $ledger.Starts -or $ledger.Losses -ne $ledger.Wins) { 'Starts and decisions disagree' }
        elseif ($ledger.AB -le 0 -or $ledger.Outs -le 0 -or $ledger.Runs -le 0 -or $ledger.ER -gt $ledger.Runs -or $ledger.H -gt $ledger.AB -or $ledger.TB -lt $ledger.H -or $ledger.TB -gt 4*$ledger.H) { 'Insufficient or inconsistent scoring data' }
    if ($reason) { return @{Ready=$false;Lines=@("Model withheld | $reason.")} }
    $ci=[cultureinfo]::InvariantCulture
    $den=$ledger.AB+$ledger.BB+$ledger.HBP+$ledger.SF
    $pa=$den+$ledger.SH
    $obp=($ledger.H+$ledger.BB+$ledger.HBP)/[double]$den
    $slg=$ledger.TB/[double]$ledger.AB
    $era=27.0*$ledger.ER/$ledger.Outs
    $whip=3.0*($ledger.H+$ledger.BB)/$ledger.Outs
    $rate=Get-RunContext2100 ($ledger.Runs/[double]$ledger.Starts)
    $rpw=3.0+1.5*$rate
    $pool=(0.500-0.294)*$ledger.Starts
    $position=$pool*0.57
    $pitch=$pool-$position
    $posRate=$position*$rpw*600/$pa
    $pitRate=$pitch*$rpw*27/$ledger.Outs
    $lines=@(
        "$($ledger.Wins) games | $pa estimated PA | $($rate.ToString('0.000',$ci)) runs per team game | $($rpw.ToString('0.00',$ci)) runs per win"
        "OBP $($obp.ToString('0.000',$ci)) | SLG $($slg.ToString('0.000',$ci)) | OPS $(($obp+$slg).ToString('0.000',$ci)) | ERA $($era.ToString('0.00',$ci)) | WHIP $($whip.ToString('0.000',$ci))"
        "Replacement pool through saved games | $($pool.ToString('0.00',$ci)) wins | Position $($position.ToString('0.00',$ci)) | Pitching $($pitch.ToString('0.00',$ci))"
        "Replacement credit in runs | $($posRate.ToString('0.00',$ci)) per 600 PA | $($pitRate.ToString('0.00',$ci)) per 9 IP"
        "APCB estimates | .294 replacement team | 57% position / 43% pitching | Pooled league, neutral park"
        "Runs per win = 3 + 1.5 times runs per team game. Early results can change sharply."
    )
    return @{Ready=$true;Lines=$lines;PA=$pa;OBP=$obp;SLG=$slg;ERA=$era;WHIP=$whip;RPW=$rpw;Pool=$pool;Position=$position;Pitching=$pitch;PositionRate=$posRate;PitchRate=$pitRate}
}

function Measure-League295([byte[]]$players,[byte[]]$teams,[byte[]]$defense,[byte[]]$schedule,$calibrate2105=$false,$board2107=$null) {
    if ($calibrate2105) { $cards2105=[Collections.ArrayList]::new() }
    if (!$players.Length -or $players.Length%1200 -or !$teams.Length -or $teams.Length%1000) { throw 'Incomplete player or team file. Reopen the season after APC finishes saving.' }
    $count=[int]($players.Length/1200)
    $clubs=[int]($teams.Length/1000)
    $scheduled=@{}
    $valid=($schedule.Length -ge 199 -and ($schedule.Length%200) -in 0,199)
    if ($valid) {
        for ($i=0;$i+107 -le $schedule.Length;$i+=200) {
            $a=[int]$schedule[$i]
            $b=[int]$schedule[$i+1]
            if ($a -lt 1 -or $b -lt 1 -or $a -gt $clubs -or $b -gt $clubs -or $a -eq $b -or $schedule[$i+5] -notin (1..12) -or $schedule[$i+6] -notin (1..31)) { $valid=$false; break }
            $scheduled[$a]++
            $scheduled[$b]++
        }
    }
    # Without a usable schedule include all clubs for inspection only.
    $owners=@{}
    $bad=0
    $duplicates=0
    $empty=0
    $active=0
    $starts=@{}
    $decisions=@{}
    for ($t=1;$t -le $clubs;$t++) {
        if ($valid -and !$scheduled[$t]) { continue }
        $active++
        $seen=@{}
        $starts[$t]=0
        $decisions[$t]=0
        for ($j=0;$j -lt 50;$j++) {
            $r=[int][BitConverter]::ToUInt16($teams,(($t-1)*1000+101+2*$j))
            if (!$r) { continue }
            if ($r -gt $count) { $bad++; continue }
            if ($seen.ContainsKey($r)) { $duplicates++; continue }
            $seen[$r]=$true
            if ($owners.ContainsKey($r)) { $owners[$r]=0 } else { $owners[$r]=$t }
        }
        if (!$seen.Count) { $empty++ }
    }
    $years=@{}
    $names=@{}
    $shared=0; $outside=0; $used=0; $invalid=0
    $bat=0; $ab=0; $runs=0; $hits=0; $walks=0; $homers=0; $so=0
    $pit=0; $outs=0; $allowed=0; $ha=0; $bba=0; $hra=0; $k=0
    $starter=0; $relief=0; $both=0; $gs=0; $w=0; $l=0
    $posRows=0; $withOuts=0; $chances=0; $fieldOuts=0; $errors=0
    $spOut=0; $rpOut=0; $spRuns=0; $rpRuns=0
    $batValue=0.0; $stealValue=0.0; $badEvents=$false
    $totalBases=0; $hitByPitch=0; $sacFly=0; $sacHit=0; $earned=0
    $clubDefense=@{}
    $great296=0; $poor296=0
    $defRows2103=@{}; $positions2103=@{}; $invalid2103=$false
    $byPosition=[int[]]::new(9)
    $missingBlocks=0; $pitchRows=0; $pitchPositive=0
    for ($r=1;$r -le $count;$r++) {
        $off=($r-1)*1200
        $bg=[int][BitConverter]::ToUInt16($players,$off+272)
        $pg=[int]$players[$off+542]
        if (!$owners.ContainsKey($r)) { if ($bg -or $pg) { $outside++ }; continue }
        $team=$owners[$r]
        if (!$team) { $shared++; continue }
        $yr=[int][BitConverter]::ToUInt16($players,$off+49)
        if ($yr -lt 1800 -or $yr -gt 2199) { $invalid++; continue }
        $years[$yr]=$true
        $name=[Text.Encoding]::Default.GetString($players,$off,30).Trim([char]0,[char]32)
        if ($name) { $names["$yr|$name"]++ }
        if (!$bg -and !$pg) { continue }
        $used++
        if (!$clubDefense.ContainsKey($team)) { $clubDefense[$team]=[int[]]::new(10) }
        $clubLine=$clubDefense[$team]
        $hasDef=($null -ne $defense -and $defense.Length -ge (($r-1)*5000+4335))
        if (!$hasDef) { $missingBlocks++ }
        $bb=Get-ReplayStats $players $r 'batting'
        $pp=Get-ReplayStats $players $r 'pitching'
        $pp.Record2108=[int]$r
        if ($null -ne $board2107) {
            $base2107=($team-1)*1000
            $code2107=[Text.Encoding]::ASCII.GetString($teams,$base2107+64,3).Trim([char]0,[char]32)
            if (!$code2107) { $code2107="Club $team" }
            $last2107=[Text.Encoding]::Default.GetString($players,$off,15).Trim([char]0,[char]32)
            $first2107=[Text.Encoding]::Default.GetString($players,$off+15,15).Trim([char]0,[char]32)
            [void]$board2107.Add(@{Id=$r;Name="$first2107 $last2107".Trim();Year=$yr;Code=$code2107;Club=$team;League=[int]$teams[$base2107+52];Bat=$bb;Pitch=$pp;Group="card$r"})
        }
        if ($calibrate2105) { [void]$cards2105.Add(@{Bat=$bb;Pitch=$pp}) }
        if ($bg) {
            $events2101=Get-Events2101 $bb
            if (!$events2101) { $badEvents=$true }
            else { $batValue+=$events2101.Bat; $stealValue+=$events2101.Steal }
            $totalBases+=$bb.TB; $hitByPitch+=$bb.HBP; $sacFly+=$bb.SF; $sacHit+=$bb.SH
            $bat++; $ab+=$bb.AB; $hits+=$bb.H; $runs+=$bb.R; $walks+=$bb.BB; $homers+=$bb.HR; $so+=$bb.SO
            if (!$pg -and $valid -and $bg -gt $scheduled[$team]) { $invalid++ }
            if ($bb.H -gt $bb.AB -or $bb.HR -gt $bb.H) { $invalid++ }
        }
        if ($pg) {
            $earned+=$pp.ER
            $pit++; $pitchOuts=[BitConverter]::ToUInt16($players,$off+561); $outs+=$pitchOuts; $clubLine[9]+=$pitchOuts
            if (!$pp.GS) { $rpOut+=$pitchOuts; $rpRuns+=$pp.R }
            elseif ($pp.GS -eq $pg) { $spOut+=$pitchOuts; $spRuns+=$pp.R }
            $allowed+=$pp.R; $ha+=$pp.H; $bba+=$pp.BB; $hra+=$pp.HR; $k+=$pp.SO
            $gs+=$pp.GS; $w+=$pp.W; $l+=$pp.L
            $starts[$team]+=$pp.GS
            $decisions[$team]+=($pp.W+$pp.L)
            if ($valid -and ($pg -gt $scheduled[$team] -or $bg -gt $scheduled[$team])) { $invalid++ }
            if ($pp.GS -gt $pg -or $pp.ER -gt $pp.R) { $invalid++ }
            elseif (!$pp.GS) { $relief++ } elseif ($pp.GS -eq $pg) { $starter++ } else { $both++ }
        }
        for ($j=0;$j -lt 9;$j++) {
            $at=$off+726+10*$j
            if (!$players[$at]) { continue }
            $posRows++
            if (!$j) { $pitchRows++ }
            $chances+=[int][BitConverter]::ToUInt16($players,$at+1)+[int][BitConverter]::ToUInt16($players,$at+3)+[int]$players[$at+5]
            $errors+=[int]$players[$at+5]
            $great296+=[int]$players[$at+8]
            if ($hasDef) {
                $poor296+=[int][BitConverter]::ToUInt16($defense,(($r-1)*5000+4225+2*$j))
                $d=[int][BitConverter]::ToUInt16($defense,(($r-1)*5000+4317+2*$j))
                if ($j -gt 0) {
                    $err=[int]$players[$at+5]
                    $ch=$err+[int][BitConverter]::ToUInt16($players,$at+1)+[int][BitConverter]::ToUInt16($players,$at+3)
                    $great=[int]$players[$at+8]
                    $poor=[int][BitConverter]::ToUInt16($defense,(($r-1)*5000+4225+2*$j))
                    if (!$d -or $poor -gt $d -or $great -gt $d) { $invalid2103=$true }
                    if (!$positions2103.ContainsKey($j)) { $positions2103[$j]=@{Outs=0;Ch=0;E=0;Net=0} }
                    $pos2103=$positions2103[$j]
                    $pos2103.Outs+=$d; $pos2103.Ch+=$ch; $pos2103.E+=$err; $pos2103.Net+=($great-$poor)
                    if (!$defRows2103.ContainsKey($r)) { $defRows2103[$r]=@{} }
                    $defRows2103[$r][$j]=@{Outs=$d;Ch=$ch;E=$err;Net=($great-$poor)}
                }
                if ($d) { $withOuts++; $fieldOuts+=$d; $byPosition[$j]+=$d; $clubLine[$j]+=$d; if (!$j) { $pitchPositive++ } }
            }
        }
    }
    $mismatch=@($starts.Keys | Where-Object { $starts[$_] -ne $decisions[$_] -or ($valid -and $starts[$_] -gt $scheduled[$_]) }).Count
    $multi=@($names.Values | Where-Object { $_ -gt 1 }).Count
    $delta=@(($runs-$allowed),($hits-$ha),($walks-$bba),($homers-$hra),($so-$k))
    $balanced=($valid -and $used -gt 0 -and $ab -gt 0 -and $outs -gt 0 -and $gs -gt 0 -and $gs%2 -eq 0 -and $w -eq $l -and !$mismatch -and !$bad -and !$shared -and !$outside -and !$empty -and !$duplicates -and !$invalid -and (@($delta | Where-Object { $_ -ne 0 }).Count -eq 0))
    $status=if (!$balanced) { 'Review required' } elseif ($years.Count -gt 1) { 'Counts reconcile / mixed years' } else { 'Counts reconcile' }
    $scope=if ($valid) { 'scheduled clubs' } else { 'all clubs (schedule unavailable or invalid)' }
    $ra=if ($outs) { (27.0*$allowed/$outs).ToString('0.00',[cultureinfo]::InvariantCulture) } else { 'n/a' }
    $avg=if ($ab) { ($hits/[double]$ab).ToString('0.000',[cultureinfo]::InvariantCulture) } else { 'n/a' }
    $environment=Get-Environment2100 @{
        Balanced=$balanced; Years=$years.Count; Starts=$gs; Wins=$w; Losses=$l
        AB=$ab; H=$hits; BB=$walks; HBP=$hitByPitch; SF=$sacFly; SH=$sacHit
        TB=$totalBases; Runs=$runs; ER=$earned; Outs=$outs
    }
    if ($environment.Ready) {
        $environment.PitchContext=New-PitchContext2102 $outs $allowed $spOut $spRuns $rpOut $rpRuns
    }
    if ($environment.Ready -and !$badEvents) {
        $environment.BatPerPA=$batValue/$environment.PA
        $environment.StealPerPA=$stealValue/$environment.PA
    }
    $uniform=0; $pitchMatch=0; $largest=0; $gap=0; $exact=0
    foreach ($clubLine in $clubDefense.Values) {
        $same=$true
        for ($j=2;$j -le 8;$j++) { if ($clubLine[$j] -ne $clubLine[1]) { $same=$false } }
        if (!$same) { continue }
        $uniform++
        if ($clubLine[0] -eq $clubLine[1]) { $pitchMatch++ }
        $diff=$clubLine[9]-$clubLine[1]
        $gap+=$diff
        $largest=[math]::Max($largest,[math]::Abs($diff))
        if (!$diff -and $clubLine[0] -eq $clubLine[1]) { $exact++ }
    }
    if ($environment.Ready -and !$missingBlocks -and !$invalid2103 -and $uniform -eq $active -and $positions2103.Count -eq 8 -and [math]::Abs($gap) -le 0.02*$outs) {
        $environment.FieldRows=$defRows2103
        $environment.Positions=$positions2103
        $environment.FieldGap=$gap
        $environment.Support2108=Get-Support2108 $environment $owners $clubDefense
    }
    $coverage=if ($missingBlocks -or !$outs -or !$balanced -or $clubDefense.Count -ne $active) { 'Incomplete' } elseif ($exact -ne $active) { 'Review required' } else { 'Outs reconcile' }
    $detail=if ($missingBlocks) { 'Missing position blocks. Club comparisons and Poor counts withheld.' } else {
        "C through RF agree within $uniform of $($clubDefense.Count) clubs with appearances. Pitcher fielding matches in $pitchMatch of those $uniform clubs."
        "For those $uniform clubs, pitching outs minus outs per non-pitcher position = $gap. Largest absolute club gap = $largest."
        "Provisional play counts from cards | Great $great296 | Poor $poor296"
    }
    $lines=@(
        "APCB 2.10.12.6  |  Replay data check  |  Batting and pitching: $status"
        "Saved totals only. Experimental APCB estimates by card, including separate traded stints."
        ""
        "REPLAY WAR FOUNDATION   |   Experimental"
        $environment.Lines
        if ($calibrate2105) {
            ""
            "REPLAY WAR CALIBRATION   |   Saved games"
            Get-Calibration2105 $cards2105 $environment
        }
        ""
        "ROSTERS"
        "$active of $clubs clubs included via $scope."
        "$count records in file, $used with appearances included. Player years: $($years.Count)."
        "Repeated name/year groups: $multi (distinct cards stay separate)."
        "Shared records excluded: $shared. Outside sample with appearances: $outside."
        "Repeated slots: $duplicates. Invalid slots: $bad. Empty clubs: $empty. Data warnings: $invalid."
        ""
        "LEAGUE TOTALS   |   Saved batting and pitching"
        "$bat batting records, $ab AB, $hits H, $runs R, $walks BB, $homers HR, $so SO. AVG $avg."
        "$pit pitching records, $outs outs, $allowed runs allowed. RA9 $ra."
        "Batting minus pitching: R $($delta[0]), H $($delta[1]), BB $($delta[2]), HR $($delta[3]), SO $($delta[4])."
        "$gs starts, $w wins, $l losses. Clubs with starts/decisions or schedule conflicts: $mismatch."
        ""
        "PITCHING ROLES AND FIELDING   |   Fielding: $coverage"
        "Starts only: $starter. Relief only: $relief. Both roles: $both."
        "Mixed-role innings cannot be separated from these totals."
        "$withOuts of $posRows position lines have positive innings."
        "Active cards missing position data blocks: $missingBlocks."
        "Pitcher fielding lines with outs: $pitchPositive of $pitchRows. Other positions: $($withOuts-$pitchPositive) of $($posRows-$pitchRows)."
        "Raw outs (P, C, 1B, 2B, 3B, SS, LF, CF, RF): $($byPosition -join ', ')."
        "$fieldOuts position outs vs $(9*$outs) expected. $chances chances, $errors errors."
        $detail
        "Runs Saved is unverified. Great minus Poor is not Runs Saved."
        "Chances exclude balls a fielder never reached. Range and leverage remain unverified."
    )
    return @{Environment=$environment;Lines=$lines;Balanced=$balanced;Shared=$shared;Outside=$outside;Active=$active;Used=$used;MixedRoles=$both;Years=$years.Count;Valid=$valid;Delta=$delta;Coverage=$coverage;Gap=$gap;Uniform=$uniform;PitchMatch=$pitchMatch;Largest=$largest;Great=$great296;Poor=$poor296;FieldOuts=$fieldOuts;MissingBlocks=$missingBlocks;PositionTotals=$byPosition;Starts=$gs;Bad=$bad;Duplicates=$duplicates}
}

function Get-AuditStamp295($dir) {
    $values=foreach ($n in 'BBPLAYER','Teamdata','BBPLAYER2','SKED.SKD') {
        $f=[IO.FileInfo]::new([IO.Path]::Combine($dir,$n))
        if ($f.Exists) { "$($f.Length)/$($f.LastWriteTimeUtc.Ticks)" } else { '-' }
    }
    return "$dir|$($values -join '|')"
}

function Read-Audit295($dir,$modelOnly=$false) {
    $stamp=Get-AuditStamp295 $dir
    $files=@{}
    foreach ($n in 'BBPLAYER','Teamdata','BBPLAYER2','SKED.SKD') {
        $file=[IO.Path]::Combine($dir,$n)
        if ([IO.File]::Exists($file)) { $files[$n]=[IO.File]::ReadAllBytes($file) }
    }
    if ($stamp -ne (Get-AuditStamp295 $dir)) { throw 'APC is updating the save. Retry after the game is saved.' }
    $result=Measure-League295 $files.BBPLAYER $files.Teamdata $files.BBPLAYER2 $files['SKED.SKD'] (!$modelOnly)
    if ($modelOnly) { return $result.Environment }
    $items=@(Get-ChildItem -LiteralPath $dir -File)
    $boxes=@($items | Where-Object { $_.Name -match '^box[0-9]+\.box$' })
    $films=@($items | Where-Object { $_.Extension -eq '.flm' })
    $result.Lines+=""
    $result.Lines+="GAME FILES   |   Inventory only, contents unverified"
    $result.Lines+="Numbered box scores: $($boxes.Count). Games implied by starts: $($result.Starts/2)."
    $result.Lines+="FLM files: $($films.Count). May include additional games."
    $result.Lines+="No player names, save paths or individual game files included."
    return ($result.Lines -join [Environment]::NewLine)
}

function Show-Audit295 {
    $dlg=$null; $watch2100=$null
    try {
        $form.UseWaitCursor=$true
        $dir=Read-ApcSeason $script:apcRoot
        $state2100=@{Stamp=(Get-AuditStamp295 $dir)}
        $report=Read-Audit295 $dir
        if ((Read-ApcSeason $script:apcRoot) -ne $dir) { throw 'Season changed. Please reopen the report.' }
        $form.UseWaitCursor=$false
        $dlg=[Windows.Forms.Form]::new()
        $dlg.Text='Replay data check | WAR research'
        $dlg.StartPosition='CenterParent'
        $dlg.AutoScaleMode='None'
        $dlg.Font=[Drawing.Font]::new('Segoe UI',[single][math]::Max(14.0,$script:statBoldFont.Height*0.8),[Drawing.GraphicsUnit]::Pixel)
        $area=[Windows.Forms.Screen]::FromControl($form).WorkingArea
        $dlg.Size=[Drawing.Size]::new([math]::Min($area.Width-32,52*$dlg.Font.Height),[math]::Min($area.Height-48,38*$dlg.Font.Height))
        $box=[Windows.Forms.TextBox]::new()
        $box.Multiline=$true
        $box.ReadOnly=$true
        $box.ScrollBars='Vertical'
        $box.Dock='Fill'
        $box.BackColor=[Drawing.Color]::AliceBlue
        $box.Text=$report
        $copy=[Windows.Forms.Button]::new()
        $copy.Text='Copy report'
        $copy.Dock='Bottom'
        $copy.Height=2*$dlg.Font.Height
        $copy.Add_Click({ $box.SelectAll(); $box.Copy(); $box.DeselectAll(); $copy.Text='Report copied' })
        $dlg.Controls.Add($box)
        $dlg.Controls.Add($copy)
        # Watch only while the diagnostic is open. Never scan boxes on player changes.
        $watch2100=[Windows.Forms.Timer]::new()
        $watch2100.Interval=10000
        $watch2100.Add_Tick({
            try {
                $newDir2100=Read-ApcSeason $script:apcRoot
                $stamp2100=Get-AuditStamp295 $newDir2100
                if ($stamp2100 -eq $state2100.Stamp) { return }
                $updated2100=Read-Audit295 $newDir2100
                if ($stamp2100 -ne (Get-AuditStamp295 $newDir2100) -or (Read-ApcSeason $script:apcRoot) -ne $newDir2100) { throw 'Save changed' }
                $box.Text=$updated2100
                $state2100.Stamp=$stamp2100
                $copy.Enabled=$true
                $copy.Text='Copy report'
            } catch {
                $state2100.Stamp=$null
                $copy.Enabled=$false
                $box.Text='Save unavailable or changing. Retrying in 10 seconds.'
            }
        })
        $watch2100.Start()
        [void]$dlg.ShowDialog($form)
    } catch { [void][Windows.Forms.MessageBox]::Show($form,$_.Exception.Message,'Replay data check') }
    finally { if ($watch2100) { $watch2100.Dispose() }; $form.UseWaitCursor=$false; if ($dlg) { $dlg.Dispose() } }
}


function Get-Events2101($row) {
    foreach ($key in 'AB','H','2B','3B','HR','BB','HBP','SF','SH','SB','CS') {
        if ($null -eq $row[$key] -or $row[$key] -lt 0) { return }
    }
    $one=$row.H-$row.'2B'-$row.'3B'-$row.HR
    if ($one -lt 0 -or $row.H -gt $row.AB) { return }
    return @{
        PA=($row.AB+$row.BB+$row.HBP+$row.SF+$row.SH)
        Bat=(0.55*$one+0.80*$row.'2B'+1.10*$row.'3B'+1.40*$row.HR+0.33*$row.BB+0.35*$row.HBP)
        Steal=(0.20*$row.SB-0.40*$row.CS)
    }
}

function Measure-Offense2101($row,$model) {
    if (!$model.Ready -or $null -eq $model.BatPerPA -or $null -eq $model.StealPerPA -or $model.RPW -le 0) { return }
    $eventLine=Get-Events2101 $row
    if (!$eventLine -or !$eventLine.PA -or $eventLine.PA -gt $model.PA) { return }
    $batRuns=$eventLine.Bat-$eventLine.PA*$model.BatPerPA
    $stealRuns=$eventLine.Steal-$eventLine.PA*$model.StealPerPA
    $credit=$eventLine.PA*$model.PositionRate/600.0
    $net=$batRuns+$stealRuns+$credit
    return @{PA=$eventLine.PA;Bat=$batRuns;Steal=$stealRuns;Credit=$credit;Net=$net;Wins=($net/$model.RPW)}
}


function New-PitchContext2102($outs,$runs,$spOut,$spRuns,$rpOut,$rpRuns) {
    if ($outs -le 0 -or $runs -lt 0 -or $spOut+$rpOut -gt $outs -or $spRuns+$rpRuns -gt $runs) { return }
    $ctx=@{Outs=$outs;Rate=($runs/[double]$outs);Starter=0.0;Relief=0.0;Adjusted=$false}
    # Require 100 innings per exclusive group. Center adjustments on those groups only.
    if ($spOut -ge 300 -and $rpOut -ge 300) {
        $avg=($spRuns+$rpRuns)/[double]($spOut+$rpOut)
        $ctx.Starter=$spRuns/[double]$spOut-$avg
        $ctx.Relief=$rpRuns/[double]$rpOut-$avg
        $ctx.Adjusted=$true
    }
    return $ctx
}

function Measure-Pitch2102($parts,$model) {
    $pc=$model.PitchContext
    if (!$model.Ready -or !$pc -or !$parts.Count -or $model.RPW -le 0 -or $null -eq $model.PitchRate) { return }
    $support=0.0; $adjust=[bool]$model.Support2108
    $outs=0; $runs=0; $role=0.0; $mixed=$false
    foreach ($line in $parts) {
        $o=Get-ComparisonOuts $line.IP
        if ($null -eq $o -or $null -eq $line.R -or $line.R -lt 0 -or $line.G -le 0 -or $null -eq $line.GS -or $line.GS -lt 0 -or $line.GS -gt $line.G) { return }
        $outs+=$o; $runs+=$line.R
        if ($adjust) {
            $teamId=$model.Support2108.Owners[[int]$line.Record2108]
            if (!$teamId -or !$model.Support2108.Rates.ContainsKey($teamId)) { $adjust=$false }
            else { $support-=$model.Support2108.Rates[$teamId]*$o }
        }
        if (!$line.GS) { $role+=$pc.Relief*$o }
        elseif ($line.GS -eq $line.G) { $role+=$pc.Starter*$o }
        else { $mixed=$true }
    }
    if ($outs -gt $pc.Outs) { return }
    $prevent=$pc.Rate*$outs-$runs
    $credit=$model.PitchRate*$outs/27.0
    if (!$adjust) { $support=0.0 }
    $net=$prevent+$role+$credit+$support
    return @{Outs=$outs;Prevent=$prevent;Role=$role;Support=$support;AdjustedDefense=$adjust;Mixed=$mixed;Credit=$credit;Net=$net;Wins=($net/$model.RPW)}
}


function Measure-Defense2103($ids,$model) {
    if (!$model.Ready -or !$model.FieldRows -or $model.RPW -le 0) { return }
    $rates=0,12,-12,3,2,8,-7.5,2,-7.5
    $names='P','C','1B','2B','3B','SS','LF','CF','RF'
    $errors=0.0; $plays=0.0; $position=0.0; $seen=@{}; $work=[int[]]::new(9)
    foreach ($rid in $ids) {
        if ($seen.ContainsKey($rid) -or !$model.FieldRows.ContainsKey($rid)) { return }
        $seen[$rid]=$true
        $card=$model.FieldRows[$rid]
        foreach ($j in $card.Keys) {
            $line=$card[$j]; $lg=$model.Positions[$j]
            if ($j -lt 1 -or $j -gt 8 -or $lg.Ch -le 0 -or $lg.Outs -le 0 -or $line.Outs -le 0) { return }
            $work[$j]+=$line.Outs
            $errors+=0.70*($line.Ch*([double]$lg.E/$lg.Ch)-$line.E)
            $plays+=0.35*($line.Net-$line.Outs*([double]$lg.Net/$lg.Outs))
            $position+=$rates[$j]*$line.Outs/4374.0
        }
    }
    $breakdown=@(for ($j=1;$j -le 8;$j++) {
        if ($work[$j]) { '{0} {1}.{2} IP' -f $names[$j],[math]::Floor($work[$j]/3),($work[$j]%3) }
    })
    if (!$breakdown.Count) { return }
    $net=$errors+$plays+$position
    return @{FieldOuts=($work | Measure-Object -Sum).Sum;Errors=$errors;Plays=$plays;Position=$position;Net=$net;Wins=($net/$model.RPW);Summary=($breakdown -join '   |   ')}
}

function Get-Model2104($dir,$snapshot) {
    if ($snapshot -ne (Get-AuditStamp295 $dir)) { throw 'Save changed' }
    if ($script:cached2104.Stamp -eq $snapshot) { return $script:cached2104.Model }
    $model=Read-Audit295 $dir $true
    if ($snapshot -ne (Get-AuditStamp295 $dir)) { throw 'Save changed' }
    $script:cached2104=@{Stamp=$snapshot;Model=$model}
    return $model
}

function Format-Wins2104([double]$wins) {
    $rounded=[math]::Round($wins,1,[MidpointRounding]::AwayFromZero)
    if ($rounded -eq 0) { return '0.0' }
    return $rounded.ToString('0.0',[cultureinfo]::InvariantCulture)
}

function Get-Values2104($kind,$stats,$parts,$ids,$model) {
    $out=@{}
    if (!$model.Ready) { return $out }
    if ($kind -eq 'pitching') {
        $pitch=Measure-Pitch2102 $parts $model
        if ($pitch) { $out.bWAR=$pitch.Wins }
        return $out
    }
    $def=Measure-Defense2103 $ids $model
    if (!$def) { return $out }
    $out.dWAR=$def.Wins
    if ($kind -eq 'batting') {
        $off=Measure-Offense2101 $stats $model
        if ($off) { $out.bWAR=$off.Wins+$def.Wins }
    } else {
        $names='P','C','1B','2B','3B','SS','LF','CF','RF'
        $best=0
        $card=$model.FieldRows[[int]$ids[0]]
        for ($j=1;$j -le 8;$j++) {
            if ($card[$j].Outs -gt $best) { $best=$card[$j].Outs; $out.Primary=$names[$j] }
        }
    }
    return $out
}

function Show-War2102 {
    # ShowDialog pumps Windows messages, including the main refresh timer.
    $refresh21041=$script:timer
    $resume21041=$refresh21041.Enabled
    try {
        $refresh21041.Stop()
        Show-WarDetails21041
    } finally {
        if ($resume21041 -and !$form.IsDisposed -and !$form.Disposing) {
            $refresh21041.Start()
        }
    }
}

function Show-WarDetails21041 {
    $body=$null; $bold=$null; $big=$null
    $window2101=$null
    try {
        $ctx=$script:war2102
        if (!$ctx -or !$replay.Checked) { throw 'Enable replay stats and select a matched player with saved appearances.' }
        $form.UseWaitCursor=$true
        $dir=Read-ApcSeason $script:apcRoot
        $file=Get-Item -LiteralPath (Join-Path $dir 'BBPLAYER') -ErrorAction Stop
        $stamp="$($file.FullName)|$($file.Length)|$($file.LastWriteTimeUtc.Ticks)"
        $auditStamp=Get-AuditStamp295 $dir
        $model=Get-Model2104 $dir $auditStamp
        $file.Refresh()
        if ($stamp -ne $ctx.Stamp -or $stamp -ne "$($file.FullName)|$($file.Length)|$($file.LastWriteTimeUtc.Ticks)" -or $auditStamp -ne (Get-AuditStamp295 $dir) -or $dir -ne (Read-ApcSeason $script:apcRoot)) {
            throw 'The save changed. Refresh the player card and reopen Replay WAR.'
        }
        if (!$model.Ready) { throw ($model.Lines -join ' ') }
        $row=$ctx.Stats

        $ci=[cultureinfo]::InvariantCulture
        if ($ctx.Defense) {
            $value=Measure-Defense2103 $ctx.Records $model
            if (!$value) { throw 'Defensive WAR needs matched C through RF innings and usable league totals. Pitcher and DH innings are excluded. See Replay data check.' }
            $kind='Defensive'
            $warSummary21041=$value.Summary
            $first='Error prevention vs. position'; $second='Great / Poor plays (provisional)'
            $v1=$value.Errors; $v2=$value.Plays
            $method="Experimental APCB model. Errors avoided vs. the position average per chance earn 0.70 runs each. Great minus Poor above the position average per out earns 0.35 per play. Position runs per 1,458 innings are C +12, 1B -12, 2B +3, 3B +2, SS +8, LF/RF -7.5 and CF +2. Saved fielding outs only. Pitching minus fielding outs per position = $($model.FieldGap). No pitcher, DH, replacement credit or APC Runs Saved included."
        } elseif ($ctx.Pitch) {

            $value=Measure-Pitch2102 $ctx.Parts $model
            if (!$value) { throw 'Pitching data incomplete. See Replay data check.' }
            $kind='Pitching'
            $warSummary21041="$($row.IP) IP    |    $($row.G) games    |    $($row.GS) starts    |    $($row.R) runs allowed"
            $roleText=if (!$model.PitchContext.Adjusted) { 'Role adjustment (small sample)' } elseif ($value.Mixed) { 'Role adjustment (mixed stints neutral)' } else { 'Role adjustment' }
            $first='Runs prevented vs. league'; $second=$roleText
            $v1=$value.Prevent; $v2=$value.Role
            $ra=(27*$model.PitchContext.Rate).ToString('0.00',$ci)
            $method="Expected runs use league RA9 ($ra) and recorded outs. We subtract all runs allowed, including unearned runs. After 100 innings each for starter-only and relief-only groups, each group is compared with their pooled rate. Mixed stints stay neutral. Stints are scored separately. Parks and leverage are excluded."
            if ($value.AdjustedDefense) {
                $method+=' We subtract the share of team error prevention and provisional Great/Poor runs for each stint by outs pitched. Position bonuses stay with fielders.'
            } else { $method+=' Team defense omitted because coverage or team matching is incomplete.' }
        } else {
            $value=Measure-Offense2101 $row $model
            if (!$value) { throw 'A valid batting line with at least one estimated PA is required.' }
            $kind='Offensive'
            $warSummary21041="$($value.PA) estimated PA    |    $($row.G) games    |    $($row.SB) SB    |    $($row.CS) CS"
            $first='Batting runs vs. league'; $second='Stealing runs vs. league'
            $v1=$value.Bat; $v2=$value.Steal
            $method="Hits from singles to homers score 0.55, 0.80, 1.10 and 1.40 runs. Walks score 0.33 and HBP 0.35. Steals add 0.20 and caught stealing costs 0.40. We subtract replay averages for the same PA. GIDP ($($row.GIDP)), other baserunning, fielding, position and park effects are excluded."
        }
        $form.UseWaitCursor=$false
        $window2101=[Windows.Forms.Form]::new()
        $win=$window2101
        $combined2104=$null
        if ($kind -eq 'Offensive') {
            $combined2104=Get-Values2104 batting $row $null $ctx.Records $model
            if ($combined2104.ContainsKey('bWAR')) {
                $kind='Position player'
                $method+=' Combined WAR adds defensive runs including position once. See Fielding for the experimental defensive model.'
            }
        }
        $win.Text="Replay WAR | $kind estimate"
        $win.StartPosition='CenterParent'
        $win.AutoScaleMode='None'
        $area=[Windows.Forms.Screen]::FromControl($form).WorkingArea
        $px=[single][math]::Max(22.0,[math]::Min(34.0,1.18*$script:statBoldFont.Height))
        $body=[Drawing.Font]::new('Segoe UI',$px,[Drawing.GraphicsUnit]::Pixel)
        $bold=[Drawing.Font]::new($body,[Drawing.FontStyle]::Bold)
        $big=[Drawing.Font]::new('Segoe UI',[single]($px*1.35),[Drawing.FontStyle]::Bold,[Drawing.GraphicsUnit]::Pixel)
        $win.Font=$body
        $win.BackColor=[Drawing.Color]::White
        $win.ForeColor=[Drawing.Color]::FromArgb(15,40,67)
        $win.AutoScroll=$true
        $win.MinimumSize=[Drawing.Size]::new([math]::Min(460,$area.Width),[math]::Min(300,$area.Height))
        $win.ClientSize=[Drawing.Size]::new([math]::Min(($area.Width-60),[int](46*$px)),[math]::Min(500,($area.Height-80)))
        $warLayout=@{Rows=[Collections.ArrayList]::new();Busy=$false;Open=$false;Column=0}
        function Add-WarLine2102($caption,$font,$amount=$null,$shade='White') {
            $label=[Windows.Forms.Label]::new()
            $label.Font=$font
            $label.UseMnemonic=$false
            $label.Text=$caption
            $label.BackColor=[Drawing.Color]::FromName($shade)
            $label.TextAlign='MiddleLeft'
            $label.Padding=[Windows.Forms.Padding]::new(14,7,8,7)
            $win.Controls.Add($label)
            $num=$null
            if ($null -ne $amount) {
                $num=[Windows.Forms.Label]::new()
                $num.Text=$amount.ToString('+0.00;-0.00;0.00',$ci)
                $num.Font=$font
                $num.TextAlign='MiddleRight'
                $num.Padding=[Windows.Forms.Padding]::new(4,7,16,7)
                $num.BackColor=$label.BackColor
                if ($amount -ge 0.005) { $num.ForeColor=[Drawing.Color]::DarkGreen }
                elseif ($amount -le -0.005) { $num.ForeColor=[Drawing.Color]::Firebrick }
                $win.Controls.Add($num)
                $warLayout.Column=[math]::Max($warLayout.Column,($num.GetPreferredSize([Drawing.Size]::Empty).Width+12))
            }
            [void]$warLayout.Rows.Add(@{Caption=$label;Number=$num})
        }
        Add-WarLine2102 "$($ctx.Name)   |   $($ctx.Year)   |   $($ctx.Club)" $bold
        if ($kind -eq 'Position player') {
            Add-WarLine2102 'Combined replay WAR' $big $combined2104.bWAR 'AliceBlue'
            Add-WarLine2102 'Offensive WAR' $bold $value.Wins
            Add-WarLine2102 'Defensive WAR (experimental)' $bold $combined2104.dWAR
        } else { Add-WarLine2102 "$kind WAR" $big $value.Wins 'AliceBlue' }
        Add-WarLine2102 $warSummary21041 $body
        $pace2106=$ctx.Pace2106
        if ($pace2106 -and $kind -in 'Position player','Pitching' -and $ctx.Snapshot2106 -eq $auditStamp) {
            Add-WarLine2102 "$($pace2106.Label) APCB WAR ($($pace2106.Progress) team games)" $bold $pace2106.Wins 'AliceBlue'
            if ($null -ne $pace2106.Actual) {
                Add-WarLine2102 "$($ctx.Year) historical bWAR" $bold $pace2106.Actual
            }
            if ($pace2106.Best) {
                Add-WarLine2102 "Above prior bWAR high ($($pace2106.PeakYear))" $body $pace2106.Peak
            }
            $method+=' Pace scales unrounded saved WAR by scheduled team games divided by games played. Historical bWAR uses a different model.'
        } elseif ($kind -in 'Position player','Pitching') {
            $method+=' Pace requires a verified schedule, at least 20% played and complete season coverage.'
        }
        Add-WarLine2102 $first $bold $v1 'WhiteSmoke'
        Add-WarLine2102 $second $bold $v2
        if ($ctx.Pitch -and $value.AdjustedDefense) { Add-WarLine2102 'Team defense adjustment (experimental)' $bold $value.Support }
        if ($ctx.Defense) {
            Add-WarLine2102 'Position adjustment' $bold $value.Position 'WhiteSmoke'
            Add-WarLine2102 'Total defensive runs' $bold $value.Net 'AliceBlue'
            Add-WarLine2102 'Experimental estimate using recorded fielding outs' $body
        } else {
            Add-WarLine2102 'Replacement runs' $bold $value.Credit 'WhiteSmoke'
            if ($kind -eq 'Position player') {
                Add-WarLine2102 'Offensive runs above replacement' $bold $value.Net 'AliceBlue'
            } else { Add-WarLine2102 'Total runs above replacement' $bold $value.Net 'AliceBlue' }
            $method+=' Replacement runs scale with workload.'
        }
        $sample2109=if ($ctx.Defense) { Get-Sample2109 Defensive $value.FieldOuts } elseif ($ctx.Pitch) { Get-Sample2109 Pitching $value.Outs } else { Get-Sample2109 Offensive $value.PA }
        Add-WarLine2102 "$sample2109    |    $($model.RPW.ToString('0.00',$ci)) runs per win" $body
        $toggle=[Windows.Forms.Button]::new()
        $toggle.Text='Show calculation details'
        $toggle.Font=$body
        $win.Controls.Add($toggle)
        [void]$warLayout.Rows.Add(@{Caption=$toggle;Number=$null})
        Add-WarLine2102 "$method Total runs divided by runs per win gives this independent APCB estimate." $body
        $detail=$warLayout.Rows[-1].Caption
        $detail.TextAlign='TopLeft'
        $detail.Visible=$false
        function Resize-War21021($fit) {
            if ($warLayout.Busy) { return }
            $warLayout.Busy=$true
            $win.SuspendLayout()
            try {
                $win.AutoScrollPosition=[Drawing.Point]::Empty
                $available=[math]::Max(100,($win.ClientSize.Width-[Windows.Forms.SystemInformation]::VerticalScrollBarWidth-8))
                $top=4
                foreach ($item in $warLayout.Rows) {
                    $ctl=$item.Caption
                    if ($ctl -eq $detail -and !$warLayout.Open) { continue }
                    $col=if ($item.Number) { $warLayout.Column } else { 0 }
                    $leftWidth=$available-$col
                    $h=$ctl.GetPreferredSize([Drawing.Size]::new(($leftWidth-6),0)).Height+4
                    if ($ctl -eq $toggle) { $h=[math]::Max($h,($body.Height+20)) }
                    if ($item.Number) {
                        $h=[math]::Max($h,($item.Number.GetPreferredSize([Drawing.Size]::Empty).Height+4))
                        $item.Number.SetBounds((4+$leftWidth),$top,$col,$h)
                    }
                    $ctl.SetBounds(4,$top,$leftWidth,$h)
                    $top+=$h
                }
                if ($fit) {
                    $frame=$win.Height-$win.ClientSize.Height
                    $win.Height=[math]::Min(($area.Height-12),($top+$frame+8))
                    if ($win.Visible -and $win.Bottom -gt $area.Bottom) { $win.Top=$area.Bottom-$win.Height }
                }
            } finally {
                $win.ResumeLayout($true)
                $warLayout.Busy=$false
            }
        }
        $toggle.Add_Click({
            $warLayout.Open=!$warLayout.Open
            $detail.Visible=$warLayout.Open
            $toggle.Text=if ($warLayout.Open) { 'Hide calculation details' } else { 'Show calculation details' }
            Resize-War21021 ($win.WindowState -eq 'Normal')
        })
        $win.Add_ClientSizeChanged({ if (!$win.IsDisposed -and !$win.Disposing -and $win.WindowState -ne 'Minimized') { Resize-War21021 $false } })
        $win.Add_Shown({ Resize-War21021 $true })
        Resize-War21021 $true
        [void]$win.ShowDialog($form)
    } catch { [void][Windows.Forms.MessageBox]::Show($form,$_.Exception.Message,'Replay WAR') }
    finally {
        $form.UseWaitCursor=$false
        if ($window2101) { $window2101.Dispose() }
        foreach ($f2102 in $body,$bold,$big) { if ($f2102 -is [Drawing.Font]) { $f2102.Dispose() } }
    }
}


function Get-Balance2105($label,$values,[double]$target,$missing) {
    if (!$values.Count -or $missing) { return "$label unavailable | $missing incomplete estimates" }
    $stats=$values | Measure-Object -Sum -Minimum -Maximum
    $status=if ([math]::Abs($stats.Sum-$target) -lt 0.00001) { 'Balanced' } else { 'Review' }
    return ('{0} | {1} cards | {2:F2} wins vs {3:F2} expected | range {4:F2} to {5:F2} | {6}' -f $label,$values.Count,$stats.Sum,$target,$stats.Minimum,$stats.Maximum,$status)
}

function Get-Sample2109($kind,$amount) {
    if ($kind -eq 'Pitching' -and $amount -lt 60) { return 'Small sample (<20 IP)' }
    if ($kind -eq 'Defensive' -and $amount -lt 300) { return 'Small sample (<100 innings)' }
    if ($kind -eq 'Offensive' -and $amount -lt 100) { return 'Small sample (<100 PA)' }
    return 'Saved replay estimate'
}

function Get-PoolCheck2109($bat,$arm,$field,$model,$missing) {
    if ($missing -or !$bat.Count -or !$arm.Count -or !$field.Count) { return 'Full pool unavailable | Incomplete coverage' }
    $sum=0.0
    $status='Balanced'
    foreach ($part in @(@{Values=$bat;Target=$model.Position},@{Values=$arm;Target=$model.Pitching},@{Values=$field;Target=0})) {
        $total=($part.Values | Measure-Object -Sum).Sum
        $sum+=$total
        if ([math]::Abs($total-$part.Target) -ge 0.00001) { $status='Review' }
    }
    if ([math]::Abs($sum-$model.Pool) -ge 0.00001) { $status='Review' }
    'Full pool | {0:F3} WAR vs {1:F3} expected | {2}' -f $sum,$model.Pool,$status
}

function Get-Calibration2105($cards,$model) {
    if (!$model.Ready) { return 'Unavailable until league totals reconcile.' }
    $batWins=[Collections.ArrayList]::new()
    $pitchWins=[Collections.ArrayList]::new()
    $defWins=[Collections.ArrayList]::new()
    $badBat=0; $badPitch=0; $badDef=0; $zeroPA=0
    $supportRuns=0.0; $adjustedCards=0
    $roleRuns=0.0; $errRuns=0.0; $playRuns=0.0; $posRuns=0.0
    foreach ($card in $cards) {
        if ($card.Bat.G) {
            $v=Measure-Offense2101 $card.Bat $model
            if ($v) { [void]$batWins.Add($v.Wins) }
            else {
                $eventLine=Get-Events2101 $card.Bat
                if ($eventLine -and !$eventLine.PA -and !$eventLine.Steal) { $zeroPA++ }
                else { $badBat++ }
            }
        }
        if ($card.Pitch.G) {
            $v=Measure-Pitch2102 @($card.Pitch) $model
            if ($v) { [void]$pitchWins.Add($v.Wins); $roleRuns+=$v.Role; if ($v.AdjustedDefense) { $supportRuns+=$v.Support; $adjustedCards++ } }
            else { $badPitch++ }
        }
    }
    Get-Balance2105 'Offense' $batWins $model.Position $badBat
    if ($zeroPA) { "Excluded $zeroPA cards with no PA or stealing value." }
    Get-Balance2105 'Pitching' $pitchWins $model.Pitching $badPitch
    if (!$badPitch -and $pitchWins.Count) {
        $pc=$model.PitchContext
        'Team defense adjustment | {0} of {1} pitching cards | Net runs {2:F3}' -f $adjustedCards,$pitchWins.Count,([math]::Round($supportRuns,3)+0.0)
        'Role runs per 9 IP | Starter {0:F3} | Relief {1:F3} | Mixed neutral | Net runs {2:F3}' -f ($pc.Starter*27),($pc.Relief*27),$roleRuns
    }
    if (!$model.FieldRows) { 'Defense unavailable. Review fielding coverage.'; return }
    $maxShift=0.0; $sensitive=0
    foreach ($rid in $model.FieldRows.Keys) {
        $v=Measure-Defense2103 @($rid) $model
        if (!$v) { $badDef++; continue }
        [void]$defWins.Add($v.Wins)
        $shift=[math]::Abs($v.Plays*0.5/$model.RPW)
        if ($shift -ge 0.25) { $sensitive++ }
        if ($shift -gt $maxShift) { $maxShift=$shift }
        $errRuns+=$v.Errors; $playRuns+=$v.Plays; $posRuns+=$v.Position
    }
    Get-Balance2105 'Defense' $defWins 0 $badDef
    if (!$badDef) {
        'Net defensive runs | Errors {0:F3} | Great/Poor {1:F3} | Position {2:F3}' -f $errRuns,$playRuns,$posRuns
    }
    Get-PoolCheck2109 $batWins $pitchWins $defWins $model ($badBat+$badPitch+$badDef)
    if (!$badDef -and $defWins.Count) {
        'Half Great/Poor weight | Largest defensive shift {0:F3} WAR | {1} cards move at least 0.25 WAR' -f $maxShift,$sensitive
    }
    'Balance checks unrounded league totals only. Individual fielding estimates remain provisional.'
}


function Get-Pace2106($wins,$played,$length,$known,$year,$actual,$rows,$columns) {
    if ($null -eq $wins -or !$known -or $played -le 0 -or $length -lt $played) { return }
    $end=$played -eq $length
    if (!$end -and $played*5 -lt $length) { return }
    $basis=[double]$wins*$length/$played
    $shown=Format-Wins2104 $basis
    $label=if ($end) { 'Final' } else { 'Projected' }
    $text="$label APCB WAR $shown ($played/$length team games)"
    $comp=$null
    if ([string]$actual -match '^[+-]?[0-9]+([.][0-9]+)?$') {
        $comp=[double]$actual
        $text+=" vs. $year bWAR $actual"
    }
    $idx=[array]::IndexOf($columns,'bWAR')
    $peak=$null; $peakYear=0; $complete=$true
    $seasons=@{}
    foreach ($line in $rows) {
        if ($line[0] -notmatch '^[0-9]{4}$' -or [int]$line[0] -ge [int]$year) { continue }
        $yr=[string]$line[0]
        if (!$seasons.ContainsKey($yr)) { $seasons[$yr]=@{Count=0;Totals=0} }
        $slot=$seasons[$yr]
        $slot.Count++
        if ($line[2] -eq 'Total') { $slot.Totals++; $slot.Row=$line }
        elseif (!$slot.Totals) { $slot.Row=$line }
    }
    foreach ($yr in $seasons.Keys) {
        $slot=$seasons[$yr]
        if ($idx -lt 0 -or ($slot.Count -gt 1 -and $slot.Totals -ne 1) -or [string]$slot.Row[$idx] -notmatch '^[+-]?[0-9]+([.][0-9]+)?$') { $complete=$false; continue }
        $score=[double]$slot.Row[$idx]
        if ($null -eq $peak -or $score -gt $peak -or ($score -eq $peak -and [int]$yr -lt $peakYear)) {
            $peak=$score; $peakYear=[int]$yr
        }
    }
    $best=$complete -and $null -ne $peak -and [double]$shown -gt $peak -and $played*2 -ge $length
    if ($best) { $text+=". Above prior career high of $(Format-Wins2104 $peak) bWAR ($peakYear)" }
    return @{Wins=$basis;Text=($text+'.');Actual=$comp;Best=$best;Peak=$peak;PeakYear=$peakYear;Label=$label;Progress="$played/$length"}
}


function Join-Leaders2107($cards,$bytes) {
    # Only join distinct historical clubs with one unique player and corroborating real stats.
    $groups=@{}
    foreach ($x in $cards) {
        $key="$($x.Year)|$(Convert-NameKey $x.Name)"
        if (!$groups.ContainsKey($key)) { $groups[$key]=@() }
        $groups[$key]+= @($x)
    }
    foreach ($key in $groups.Keys) {
        $set=$groups[$key]
        if ($set.Count -lt 2 -or !$script:index.ContainsKey($key) -or $script:index[$key].Length -ne 1) { continue }
        $choice=$script:index[$key][0]
        $seen=@{}
        foreach ($x in $set) {
            $code=Get-TeamCode $x.Code
            if ($code -notin $choice[1] -or $seen.ContainsKey($code)) { break }
            $offset=1200*($x.Id-1)
            $isPitch=$bytes[$offset+516] -gt 0
            $entry=if ($isPitch) { "pitch/$($choice[0])" } else { [string]$choice[0] }
            if (!$script:history.GetEntry($entry)) { break }
            $rows=$script:json.DeserializeObject((Read-Entry $entry))
            $hits=@(foreach ($line in $rows) {
                if ($line[0] -ne $x.Year -or $line[2] -eq 'Total') { continue }
                if ($isPitch) {
                    if ($line[8] -eq $bytes[$offset+516] -and $line[4] -eq $bytes[$offset+524] -and $line[5] -eq $bytes[$offset+525]) { $line[2] }
                } elseif ($line[5] -gt 0 -and $line[5] -eq [BitConverter]::ToUInt16($bytes,$offset+932) -and $line[7] -eq [BitConverter]::ToUInt16($bytes,$offset+937)) { $line[2] }
            })
            if ($hits.Count -ne 1 -or $hits[0] -ne $code) { break }
            $seen[$code]=$true
        }
        if ($seen.Count -eq $set.Count) { foreach ($x in $set) { $x.Group=$key } }
    }
}

function Read-Leaders2107($dir) {
    $stamp=Get-AuditStamp295 $dir
    if ($script:leadersCache2107.Stamp -eq $stamp) { return $script:leadersCache2107 }
    $data=@{}
    foreach ($n in 'BBPLAYER','Teamdata','BBPLAYER2','SKED.SKD') {
        $path=[IO.Path]::Combine($dir,$n)
        if ([IO.File]::Exists($path)) { $data[$n]=[IO.File]::ReadAllBytes($path) }
    }
    $cards=[Collections.ArrayList]::new()
    $report=Measure-League295 $data.BBPLAYER $data.Teamdata $data.BBPLAYER2 $data['SKED.SKD'] $false $cards
    $model=$report.Environment
    if (!$model.Ready) { throw ($model.Lines -join ' ') }
    Join-Leaders2107 $cards $data.BBPLAYER
    $clubs=@{}; $leagues=@{}
    foreach ($x in $cards) {
        $clubs[$x.Club]=$x.Code
        $leagues[$x.League]=$true
        if ($x.Bat.G) { $x.Off=Measure-Offense2101 $x.Bat $model }
        if ($x.Pitch.G) { $x.Arm=Measure-Pitch2102 @($x.Pitch) $model }
        $x.Def=Measure-Defense2103 @($x.Id) $model
    }
    if ($stamp -ne (Get-AuditStamp295 $dir) -or $dir -ne (Read-ApcSeason $script:apcRoot)) { throw 'Save changed. Reopen the leaderboards.' }
    $script:leadersCache2107=@{Stamp=$stamp;Cards=$cards;Clubs=$clubs;Leagues=$leagues;Games=($report.Starts/2);Year=$cards[0].Year}
    return $script:leadersCache2107
}

function Get-Ranks2107($cards,[int]$category,[int]$league,[int]$club) {
    $groups21071=New-Object System.Collections.Hashtable
    foreach ($card21071 in $cards) {
        if ($league -ne -1 -and [int]$card21071.League -ne $league) { continue }
        if ($club -ne 0 -and [int]$card21071.Club -ne $club) { continue }
        $key21071=[string]$card21071.Group
        if (!$key21071) { $key21071="card$($card21071.Id)" }
        if (!$groups21071.ContainsKey($key21071)) {
            $newGroup=New-Object System.Collections.Hashtable
            $newGroup['Player']=[string]$card21071.Name
            $newGroup['Id']=[int]$card21071.Id
            $newGroup['Codes']=New-Object System.Collections.Hashtable
            $newGroup['Off']=0.0
            $newGroup['Def']=0.0
            $newGroup['Pitch']=0.0
            $newGroup['PA']=0
            $newGroup['Outs']=0
            $newGroup['Field']=$false
            $newGroup['Arm']=$false
            $newGroup['Incomplete']=$false
            $groups21071[$key21071]=$newGroup
        }
        $bucket=$groups21071[$key21071]
        $bucket.Codes[[string]$card21071.Code]=$true
        if ($null -ne $card21071.Off) {
            $bucket.Off+=[double]$card21071.Off.Wins
            $bucket.PA+=[int]$card21071.Off.PA
            if ($null -eq $card21071.Def) { $bucket.Incomplete=$true }
        }
        if ($null -ne $card21071.Def) {
            $bucket.Def+=[double]$card21071.Def.Wins
            $bucket.Field=$true
        }
        if ($null -ne $card21071.Arm) {
            $bucket.Pitch+=[double]$card21071.Arm.Wins
            $bucket.Outs+=[int]$card21071.Arm.Outs
            $bucket.Arm=$true
        }
    }
    $results21071=[Collections.ArrayList]::new()
    foreach ($bucket in $groups21071.Values) {
        $eligible=$bucket.Field -and $bucket.PA -gt 0 -and !$bucket.Incomplete
        $raw21071=$null
        if ($category -eq 5) {
            if ($bucket.PA -gt 0) { $raw21071=$bucket.Off }
        } elseif ($category -eq 1 -or $category -eq 4) {
            if ($bucket.Arm) { $raw21071=$bucket.Pitch }
        } elseif ($category -eq 2) {
            if ($bucket.Field) { $raw21071=$bucket.Def }
        } else {
            if ($eligible) { $raw21071=$bucket.Off+$bucket.Def }
            if ($category -eq 3 -and $bucket.Arm -and ($null -eq $raw21071 -or $bucket.Pitch -gt $raw21071)) { $raw21071=$bucket.Pitch }
        }
        if ($null -eq $raw21071) { continue }
        $fields21072=New-Object System.Collections.Hashtable
        $fields21072['Player']=$bucket.Player
        $fields21072['Clubs']=($bucket.Codes.Keys | Sort-Object) -join ' + '
        $fields21072['Id']=$bucket.Id
        $fields21072['Score']=[double]$raw21071
        $fields21072['SortKey']=-1.0 * [double]$raw21071
        $fields21072['PA']=$bucket.PA
        $fields21072['Outs']=$bucket.Outs
        $fields21072['Off']=$null
        $fields21072['Def']=$null
        $fields21072['Pitch']=$null
        if ($bucket.PA) { $fields21072['Off']=$bucket.Off }
        if ($bucket.Field) { $fields21072['Def']=$bucket.Def }
        if ($bucket.Arm) { $fields21072['Pitch']=$bucket.Pitch }
        [void]$results21071.Add([pscustomobject]$fields21072)
    }
    $sorted21071=@($results21071 | Sort-Object -Property SortKey,Player,Clubs,Id)
    if ($category -in 3,4) { $sorted21071 | Select-Object -First 10 } else { $sorted21071 }
}

function Show-Leaders2107 {
    $resume2107=$script:timer.Enabled
    $window2107=$null; $font2107=$null; $bold2107=$null
    try {
        $script:timer.Stop()
        $form.UseWaitCursor=$true
        $book2107=Read-Leaders2107 (Read-ApcSeason $script:apcRoot)
        $window2107=[Windows.Forms.Form]::new()
        $w=$window2107
        $w.Text="Replay WAR leaderboards  |  $($book2107.Year)  |  $($book2107.Games) saved games"
        $w.StartPosition='CenterParent'; $w.AutoScaleMode='None'
        $area2107=[Windows.Forms.Screen]::FromControl($form).WorkingArea
        $font2107=$script:statBodyFont.Clone()
        $bold2107=$script:statBoldFont.Clone()
        $w.Font=Get-DialogFont271 Bio
        $h21073=[math]::Max($font2107.Height,$bold2107.Height)
        $layout21073=Get-LeaderLayout21073 $area2107.Width $area2107.Height $h21073 $w.Font.Height
        $gap21073=$layout21073.Gap
        $px2107=$w.Font.Height
        $w.Size=[Drawing.Size]::new($layout21073.Width,$layout21073.Height)
        $w.MinimumSize=[Drawing.Size]::new([math]::Min($w.Width,[int](32*$px2107)),[math]::Min($w.Height,[int](18*$px2107)))
        $w.BackColor=[Drawing.Color]::White
        $table2107=[Windows.Forms.DataGridView]::new()
        $t2107=$table2107
        $t2107.Dock='Fill'; $t2107.ReadOnly=$true; $t2107.AllowUserToAddRows=$false
        $t2107.RowHeadersVisible=$false; $t2107.SelectionMode='FullRowSelect'; $t2107.MultiSelect=$false
        $t2107.BackgroundColor=[Drawing.Color]::White; $t2107.EnableHeadersVisualStyles=$false
        $t2107.ColumnHeadersDefaultCellStyle.BackColor=[Drawing.Color]::FromArgb(14,38,65)
        $t2107.ColumnHeadersDefaultCellStyle.ForeColor=[Drawing.Color]::White
        $t2107.ColumnHeadersDefaultCellStyle.Font=$bold2107
        $t2107.AlternatingRowsDefaultCellStyle.BackColor=[Drawing.Color]::AliceBlue
        $t2107.Font=$font2107
        $t2107.DefaultCellStyle.Font=$font2107
        $t2107.DefaultCellStyle.Padding=[Windows.Forms.Padding]::new((2*$gap21073),$gap21073,(2*$gap21073),$gap21073)
        $t2107.ColumnHeadersDefaultCellStyle.Padding=$t2107.DefaultCellStyle.Padding
        $t2107.ColumnHeadersDefaultCellStyle.WrapMode='False'
        $t2107.GridColor=[Drawing.Color]::FromArgb(218,228,237)
        $t2107.RowTemplate.Height=$layout21073.Row
        $t2107.RowTemplate.MinimumHeight=$layout21073.Row
        $t2107.ColumnHeadersHeightSizeMode='DisableResizing'
        $t2107.ColumnHeadersHeight=$layout21073.Header
        foreach ($col2107 in '#','Player','Team','PA','IP','Off','Def','Pitch','WAR') {
            $i2107=$t2107.Columns.Add($col2107,$col2107)
            $column2107=$t2107.Columns[$i2107]
            $column2107.SortMode='NotSortable'
            $column2107.AutoSizeMode='AllCells'
            $column2107.HeaderCell.Style.Alignment=if ($i2107 -in 1,2) { 'MiddleLeft' } else { 'MiddleCenter' }
            if ($i2107 -notin 1,2) { $column2107.DefaultCellStyle.Alignment='MiddleRight' }
        }
        $t2107.Columns['Player'].MinimumWidth=$h21073*8
        $t2107.Columns['Player'].AutoSizeMode='Fill'
        $t2107.Columns['WAR'].DefaultCellStyle.Font=$bold2107
        $bar2107=[Windows.Forms.FlowLayoutPanel]::new()
        $bar2107.Dock='Top'; $bar2107.AutoSize=$true; $bar2107.Padding=[Windows.Forms.Padding]::new((2*$gap21073))
        $bar2107.WrapContents=$true; $bar2107.Font=$w.Font
        $foot2107=[Windows.Forms.Label]::new()
        $foot2107.Dock='Bottom'; $foot2107.Height=$w.Font.Height*4
        $foot2107.Padding=[Windows.Forms.Padding]::new((3*$gap21073),(2*$gap21073),(3*$gap21073),(2*$gap21073))
        $foot2107.Font=$w.Font
        $foot2107.ForeColor=[Drawing.Color]::FromArgb(38,61,82)
        $foot2107.BackColor=[Drawing.Color]::FromArgb(242,247,252)
        function Fit-LeaderFooter21073 {
            $limit21073=[math]::Max(100,($w.ClientSize.Width-$foot2107.Padding.Horizontal-12))
            $textSize21073=[Windows.Forms.TextRenderer]::MeasureText($foot2107.Text,$foot2107.Font,[Drawing.Size]::new($limit21073,10000),[Windows.Forms.TextFormatFlags]::WordBreak)
            $foot2107.Height=$textSize21073.Height+$foot2107.Padding.Vertical+6
        }
        $w.Controls.Add($t2107); $w.Controls.Add($bar2107); $w.Controls.Add($foot2107)
        $picks2107=@(foreach ($width2107 in 12,9,10) {
            $box2107=[Windows.Forms.ComboBox]::new()
            $box2107.DropDownStyle='DropDownList'; $box2107.Width=$width2107*$px2107
            $box2107.Font=$w.Font
            $box2107.Margin=[Windows.Forms.Padding]::new($gap21073)
            $bar2107.Controls.Add($box2107)
            $box2107
        })
        $picks2107[0].Items.AddRange([object[]]@('Position players','Pitchers','Defense','MVP candidates','Cy Young candidates','Offense only'))
        $lg2107=@(-1)+@($book2107.Leagues.Keys | Sort-Object)
        $tm2107=@(0)+@($book2107.Clubs.Keys | Sort-Object { $book2107.Clubs[$_] })
        [void]$picks2107[1].Items.Add('All leagues')
        foreach ($n2107 in $lg2107) {
            if ($n2107 -lt 0) { continue }
            $name2107=if ($n2107 -eq 1) { 'NL (1)' } elseif ($n2107 -eq 2) { 'AL (2)' } else { "League $n2107" }
            [void]$picks2107[1].Items.Add($name2107)
        }
        [void]$picks2107[2].Items.Add('All teams')
        foreach ($n2107 in $tm2107) { if ($n2107) { [void]$picks2107[2].Items.Add("$($book2107.Clubs[$n2107])  (#$n2107)") } }
        foreach ($pick2107 in $picks2107) { $pick2107.SelectedIndex=0 }
        function Update-Leaders2107 {
            $cat=$picks2107[0].SelectedIndex
            $list=@(Get-Ranks2107 $book2107.Cards $cat $lg2107[$picks2107[1].SelectedIndex] $tm2107[$picks2107[2].SelectedIndex])
            $t2107.Rows.Clear()
            $rank=0
            foreach ($item in $list) {
                $rank++
                $ip=if ($item.Outs) { '{0}.{1}' -f [math]::Floor($item.Outs/3),($item.Outs%3) }
                $pa=if ($item.PA) { $item.PA }
                $nums=@(foreach ($key in 'Off','Def','Pitch','Score') {
                    if ($null -eq $item.$key) { '' } else { $item.$key.ToString('0.00',[cultureinfo]::InvariantCulture) }
                })
                [void]$t2107.Rows.Add([object[]]@($rank,$item.Player,$item.Clubs,$pa,$ip,$nums[0],$nums[1],$nums[2],$nums[3]))
            }
            $note=if (!$list.Count) { 'No eligible players. Check filters and Replay data check.' } elseif ($cat -eq 5) { 'Offensive WAR includes DH-only cards. No defense or position adjustment.' } elseif ($cat -eq 3) { 'Top 10 by higher of position or pitching WAR. No voting simulation.' } elseif ($cat -eq 4) { 'Top 10 by pitching WAR. No voting simulation.' } elseif ($cat -eq 2) { 'Experimental defense across all recorded non-pitcher positions.' } elseif ($cat -eq 1) { 'Pitching WAR by saved runs allowed and workload.' } else { 'Offense plus experimental defense. Requires both components.' }
            $foot2107.Text="$rank shown  |  $note"+[Environment]::NewLine+'APCB estimates. Filters select stints before combining verified trades. Reopen after saving.'
            Fit-LeaderFooter21073
            $t2107.ClearSelection()
        }
        foreach ($pick2107 in $picks2107) { $pick2107.Add_SelectedIndexChanged({ Update-Leaders2107 }) }
        $w.Add_ClientSizeChanged({ if (!$w.Disposing -and !$w.IsDisposed -and $w.WindowState -ne 'Minimized') { Fit-LeaderFooter21073 } })
        Update-Leaders2107
        $form.UseWaitCursor=$false
        [void]$w.ShowDialog($form)
    } catch {
        [void][Windows.Forms.MessageBox]::Show($form,$_.Exception.Message,'Replay WAR leaderboards')
    } finally {
        $form.UseWaitCursor=$false
        if ($window2107) { $window2107.Dispose() }
        if ($bold2107) { $bold2107.Dispose() }
        if ($font2107) { $font2107.Dispose() }
        if ($resume2107 -and !$form.IsDisposed) { $script:timer.Start() }
    }
}


function Get-LeaderLayout21073([int]$sw,[int]$sh,[int]$bodyHeight,[int]$controlHeight) {
    $h=[math]::Max($bodyHeight,$controlHeight)
    $pad=[math]::Max(4,[int]($h/5.0))
    $row=$h+2*$pad+4
    $width=[math]::Min([int]($sw*0.92),[int](47*$h))
    $height=[math]::Min([int]($sh*0.85),[int](20*$row+7*$controlHeight))
    return @{Width=$width;Height=$height;Row=$row;Header=($row+4);Gap=$pad}
}


function Get-Support2108($model,$owners,$clubs) {
    if (!$model.Ready -or !$model.FieldRows -or !$clubs.Count) { return }
    $totals=@{}
    foreach ($teamId in $clubs.Keys) {
        $clubOuts=[int]$clubs[$teamId][9]
        if ($clubOuts -le 0 -or [math]::Abs($clubOuts-$clubs[$teamId][1]) -gt 0.05*$clubOuts) { return }
        $totals[$teamId]=0.0
    }
    foreach ($recordId in $model.FieldRows.Keys) {
        $teamId=$owners[$recordId]
        if (!$teamId -or !$totals.ContainsKey($teamId)) { return }
        $defenseLine=Measure-Defense2103 @($recordId) $model
        if (!$defenseLine) { return }
        $totals[$teamId]+=$defenseLine.Errors+$defenseLine.Plays
    }
    $rates=@{}
    $balance=0.0
    foreach ($teamId in $totals.Keys) {
        $balance+=$totals[$teamId]
        $rates[$teamId]=$totals[$teamId]/[double]$clubs[$teamId][9]
    }
    if ([math]::Abs($balance) -gt 0.00001) { return }
    return @{Rates=$rates;Owners=$owners}
}

function Open-BufferedArchive($path) {
    $stream=[IO.BufferedStream]::new([IO.File]::OpenRead($path),65536)
    try { return [IO.Compression.ZipArchive]::new($stream,[IO.Compression.ZipArchiveMode]::Read) }
    catch { $stream.Dispose(); throw }
}
function Write-LoadTime($stage) {
    if (!$script:loadClock -or $script:loadMarks.ContainsKey($stage)) { return }
    $script:loadMarks[$stage]=$true
    try {
        $folder121=Join-Path $env:LOCALAPPDATA 'APC Career Card'
        [void][IO.Directory]::CreateDirectory($folder121)
        [IO.File]::AppendAllText((Join-Path $folder121 'performance.txt'),"$stage $($script:loadClock.ElapsedMilliseconds) ms`r`n")
    } catch {}
}
function Request-CardModel($dir,$snapshot) {
    if (!$snapshot -or $snapshot -ne (Get-AuditStamp295 $dir)) { return }
    if ($script:cached2104.Stamp -eq $snapshot) { return $script:cached2104.Model }
    if ($script:warJob121 -or $script:failed121 -eq $snapshot) { return }
    $ps121=[PowerShell]::Create()
    try {
        $source121='param($path,$folder,$stamp); $ErrorActionPreference="Stop"; . $path'+"`n"
        foreach ($fn121 in 'Get-ReplayStats','Get-ComparisonOuts') {
            $source121+="function $fn121 {`n$((Get-Command $fn121).Definition)`n}`n"
        }
        [void]$ps121.AddScript($source121+'Get-Model2104 $folder $stamp').AddArgument((Join-Path $PSScriptRoot 'Games.ps1')).AddArgument($dir).AddArgument($snapshot)
        $script:warJob121=@{PS=$ps121;Dir=$dir;Stamp=$snapshot;Handle=$ps121.BeginInvoke()}
        Write-LoadTime 'WAR started'
    } catch { $ps121.Dispose(); $script:failed121=$snapshot; Write-LoadTime 'WAR start failed' }
}
function Receive-CardModel {
    $job121=$script:warJob121
    if (!$job121 -or !$job121.Handle.IsCompleted) { return }
    $script:warJob121=$null
    try {
        $data121=$job121.PS.EndInvoke($job121.Handle)
        if ($job121.Stamp -ne (Get-AuditStamp295 $job121.Dir)) { $script:lastKey=''; return }
        if ($data121.Count -ne 1 -or $job121.PS.HadErrors) { throw 'Missing model' }
        $script:cached2104=@{Stamp=$job121.Stamp;Model=$data121[0]}
        Write-LoadTime 'WAR ready'
        if (Get-Command Update-VisibleWins122 -ErrorAction SilentlyContinue) {
            try { Update-VisibleWins122 $job121.Stamp }
            catch { $script:lastKey=''; Write-LoadTime 'WAR update retry' }
        }
    } catch {
        $script:failed121=$job121.Stamp
        $script:lastKey=''
        Write-LoadTime 'WAR failed'
    } finally { $job121.PS.Dispose() }
}

function Start-Lookups124($decoder124,$inputs124,$archive125=$null) {
    $worker124=[PowerShell]::Create()
    try {
        [void]$worker124.AddScript({
            param($decoder,$inputs,$archive)
            $ErrorActionPreference='Stop'
            $tables=@{}
            foreach ($n in $inputs.Keys) { $tables[$n]=$decoder.DeserializeObject($inputs[$n]) }
            if ($archive) { [void]$archive.Entries.Count }
            return $tables
        }.ToString()).AddArgument($decoder124).AddArgument($inputs124).AddArgument($archive125)
        return @{Worker=$worker124;Handle=$worker124.BeginInvoke()}
    } catch { $worker124.Dispose(); throw }
}
function Finish-Lookups124($task124,$inputs124,$fallback124) {
    if ($task124) {
        try {
            $result124=$task124.Worker.EndInvoke($task124.Handle)
            if (!$task124.Worker.HadErrors -and $result124.Count -eq 1) {
                $ok124=$true
                foreach ($n124 in $inputs124.Keys) {
                    if ($result124[0][$n124] -isnot [Collections.IDictionary]) { $ok124=$false }
                }
                if ($ok124) { return $result124[0] }
            }
        } catch { Write-Verbose 'Retrying lookup load' }
        finally { $task124.Worker.Dispose() }
    }
    Write-LoadTime 'Lookup fallback'
    $tables124=@{}
    foreach ($n124 in $inputs124.Keys) { $tables124[$n124]=$fallback124.DeserializeObject($inputs124[$n124]) }
    return $tables124
}
function Start-IdleReplay124 {
    if ($script:idleDone124 -or !$replay.Checked -or !$script:apcRoot -or $script:warJob121 -or $script:cached2104) { return }
    try {
        $dir124=Read-ApcSeason $script:apcRoot
        if (!$dir124 -or ![IO.File]::Exists([IO.Path]::Combine($dir124,'BBPLAYER'))) { return }
        $script:idleDone124=$true
        $stamp124=Get-AuditStamp295 $dir124
        [void](Request-CardModel $dir124 $stamp124)
    } catch { Write-Verbose 'Replay preparation deferred' }
}
