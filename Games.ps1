function Get-Games280($path280,$season280,$retro280) {
    if (!$retro280) { return }
    $key280='@'+$retro280+':'
    $book280=[IO.Compression.ZipFile]::OpenRead($path280)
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
    $games280=@(Get-Games280 (Join-Path $PSScriptRoot 'game-logs.zip') $ctx280.Year $ctx280.Retro)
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
        $script:logCache282=@{Path=$path282;Book=[IO.Compression.ZipFile]::OpenRead($path282);Blocks=@{};Order=[Collections.ArrayList]::new()}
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
        $path283=Join-Path $PSScriptRoot 'player-games.zip'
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
