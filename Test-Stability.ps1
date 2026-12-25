# Load only pure functions and file readers from the released script. No APC process required.
$ErrorActionPreference='Stop'
. (Join-Path $PSScriptRoot 'DataFolder.ps1')
$tokens=$null
$errors=$null
$tree=[Management.Automation.Language.Parser]::ParseFile((Join-Path $PSScriptRoot 'Card.ps1'),[ref]$tokens,[ref]$errors)
if ($errors.Count) { throw $errors[0].Message }
foreach ($fn in 'Convert-NameKey','Get-PlayerYears','Find-Roster273','Find-Season273','Test-SeasonLine273','Get-ReplayRecord','Get-TeamCode','Get-ProjectionStamp','Get-ProjectionGames','Get-ComparisonOuts','Get-ProjectedCount','Convert-LiveBattingRow','Convert-LiveReplayRow') {
    $node=$tree.Find({param($item) $item -is [Management.Automation.Language.FunctionDefinitionAst] -and $item.Name -eq $fn},$false)
    if (!$node) { throw "Missing function $fn" }
    . ([scriptblock]::Create($node.Extent.Text))
}
$checks=0
function Assert-Case($ok,$label) {
    if (!$ok) { throw "Regression failed - $label" }
    $script:checks++
}
# Use a controlled row with exactly representable rates.
$row='1|4|4|2|1|0|0|1|1|0|0|0|0|0|0|0|0|-|0|.500|.500|.750|1.250|0'
Assert-Case ((Convert-LiveReplayRow $row 'batting').TB -eq 3) 'valid batting row'
Assert-Case ($null -eq (Convert-LiveReplayRow ($row.Replace('1.250','1.950')) 'batting')) 'bad OPS'
Assert-Case ($null -eq (Convert-LiveReplayRow '1|2' 'batting')) 'partial row'
$pitch='1|0|1.00|1|1|1|0|0|9.0|7|1|1|0|0|1|2|0|7|0|0|0|36|7.0|1.0|2.0|7.0|1.000|.206'
Assert-Case ((Convert-LiveReplayRow $pitch 'pitching').SO -eq 7) 'valid pitching row'
Assert-Case ($null -eq (Convert-LiveReplayRow ($pitch.Replace('9.0','9.3')) 'pitching')) 'invalid outs'
Assert-Case ((Get-ProjectedCount 'RBI' @{G=86;RBI=84} 86 162) -eq '158') 'Mattingly projection'
Assert-Case ((Get-ProjectedCount 'IP' @{G=17;IP='134.2'} 84 161) -eq '258.0') 'Clemens projection'
Assert-Case ((Get-ProjectedCount 'IP' @{G=2;IP='2.3'} 2 162) -eq [string][char]8212) 'invalid innings'
Assert-Case ((Get-ProjectedCount 'RBI' @{G=3;RBI=5} 2 162) -eq [string][char]8212) 'excess appearances'
Assert-Case ((Get-ProjectedCount 'H' @{G=2;H=2} 3 2) -eq [string][char]8212) 'short schedule'
$dir=Join-Path ([IO.Path]::GetTempPath()) ('APCB regression '+[guid]::NewGuid())
try {
    [void][IO.Directory]::CreateDirectory($dir)
    $script:apcPref=Join-Path $dir 'choice.txt'
    function Get-ApcCandidates { $dir }
    function Select-ApcFolder { throw 'Unexpected folder prompt' }
    Set-ApcRoot ''
    Initialize-ApcFolder -Quiet
    Assert-Case (!$script:apcRoot) 'no league yet'
    $setup=New-Object byte[] 17017
    [Text.Encoding]::ASCII.GetBytes('.').CopyTo($setup,16867)
    [IO.File]::WriteAllBytes((Join-Path $dir 'BaseballSetup.dat'),$setup)
    $file=Join-Path $dir 'BBPLAYER'
    $records=New-Object byte[] 3600
    foreach ($i in 0,1200,2400) {
        [Text.Encoding]::ASCII.GetBytes('Griffey').CopyTo($records,$i)
        [Text.Encoding]::ASCII.GetBytes('Ken').CopyTo($records,($i+15))
        [BitConverter]::GetBytes([uint16]1991).CopyTo($records,($i+49))
    }
    [BitConverter]::GetBytes([uint16]1986).CopyTo($records,2449)
    $records[543]=2
    $records[550]=2
    [IO.File]::WriteAllBytes($file,$records)
    Initialize-ApcFolder -Quiet
    Assert-Case ($script:apcRoot -eq $dir) 'automatic recovery'
    $years=@(Get-PlayerYears $dir 'KENGRIFFEY')
    Assert-Case ($years.Count -eq 2 -and $script:recordYears['KENGRIFFEY']['1991'].Count -eq 2) 'duplicate names and years'
    $team=New-Object byte[] 2000
    $team[101]=1
    $team[103]=2
    [Text.Encoding]::ASCII.GetBytes('SEA').CopyTo($team,64)
    [BitConverter]::GetBytes([uint16]1991).CopyTo($team,50)
    [IO.File]::WriteAllBytes((Join-Path $dir 'Teamdata'),$team)
    Assert-Case ($null -eq (Get-ReplayRecord $dir @('1','2') '')) 'ambiguous roster'
    $teams273=New-Object byte[] 3000
    foreach ($source273 in @(@(0,'New York','Yankees','NYY',1),@(1000,'New York','Mets','NYM',2),@(2000,'St. Louis','Stars','STX',3))) {
        $pos273=[int]$source273[0]
        [Text.Encoding]::ASCII.GetBytes($source273[1]).CopyTo($teams273,$pos273)
        [Text.Encoding]::ASCII.GetBytes($source273[2]).CopyTo($teams273,($pos273+15))
        [Text.Encoding]::ASCII.GetBytes($source273[3]).CopyTo($teams273,($pos273+64))
        $teams273[$pos273+101]=$source273[4]
    }
    $ids273=@('1','2','3')
    Assert-Case (@(Find-Roster273 $teams273 $ids273 'New York').Count -eq 2) 'shared city stays ambiguous'
    Assert-Case ((Find-Roster273 $teams273 $ids273 'New York (A)') -eq '1') 'AL team qualifier'
    Assert-Case ((Find-Roster273 $teams273 $ids273 'New York (N)') -eq '2') 'NL team qualifier'
    Assert-Case ((Find-Roster273 $teams273 $ids273 'NYN') -eq '2') 'historical team code'
    Assert-Case ((Find-Roster273 $teams273 $ids273 'NYY') -eq '1') 'modern team code'
    Assert-Case ((Find-Roster273 $teams273 $ids273 'New York Mets') -eq '2') 'full club'
    Assert-Case ((Find-Roster273 $teams273 $ids273 'Yankees') -eq '1') 'nickname'
    Assert-Case ((Find-Roster273 $teams273 $ids273 'St Louis Stars') -eq '3') 'custom punctuation'
    Assert-Case (!(Find-Roster273 $teams273 @('1','2') 'Stars')) 'unrelated record'
    Assert-Case (!(Find-Roster273 ([byte[]]@(1,2,3)) $ids273 'NYY')) 'partial team file'
    $bytes273=New-Object byte[] 3600
    [BitConverter]::GetBytes([uint16]677).CopyTo($bytes273,932)
    $bytes273[937]=238
    $bytes273[1716]=33
    $bytes273[1724]=24
    $bytes273[1725]=4
    $bat273='162|0|677|238|0|0|31'+('|0'*17)
    $pit273='24|4|0|33|33'+('|0'*23)
    Assert-Case ((Find-Season273 $ids273 $bytes273 identityBat $bat273) -eq '1') 'historical batting evidence'
    Assert-Case ((Find-Season273 $ids273 $bytes273 identityPitch $pit273) -eq '2') 'historical pitching evidence'
    Assert-Case (!(Find-Season273 $ids273 $bytes273 identityBat ($bat273.Replace('238','?')))) 'unreadable hit count'
    Assert-Case (!(Find-Season273 $ids273 $bytes273 identityPitch '24|4')) 'short card row'
    [Array]::Copy($bytes273,0,$bytes273,2400,1200)
    Assert-Case (!(Find-Season273 $ids273 $bytes273 identityBat $bat273)) 'identical seasons unresolved'
    $old273=@('1991',41,'SEA','AL',30,85,0,24,0,0,1)
    $young273=@('1991',21,'SEA','AL',154,548,0,179,0,0,22)
    Assert-Case (Test-SeasonLine273 $old273 '1991' @(4,5,7,10) '30|85|24|1') 'Griffey Sr line'
    Assert-Case (!(Test-SeasonLine273 $young273 '1991' @(4,5,7,10) '30|85|24|1')) 'Griffey Jr distinct'
    Assert-Case (!(Test-SeasonLine273 $old273 '1990' @(4,5,7,10) '30|85|24|1')) 'different year'
    Assert-Case (Test-SeasonLine273 @('1986',23,'BOS','AL',24,4,'.857','2.48',33,33) '1986' @(4,5,8,9) '24|4|33|33') 'pitcher season'
    Assert-Case (Test-SeasonLine273 @('1977',28,'NYA','AL',8,24,5,6,2,0,4) '1977' @(4,5,7,10) '8|24|6|4') 'Kingman stint'

    Assert-Case ((Get-ProjectionGames $dir 1 1991 'SEA') -eq 2) 'team games'
    $before=Get-ProjectionStamp $dir
    $sked=New-Object byte[] 600
    foreach ($i in 0,200,400) {
        $sked[$i]=1
        $sked[$i+1]=2
        $sked[$i+5]=4
        $sked[$i+6]=1
    }
    [IO.File]::WriteAllBytes((Join-Path $dir 'SKED.SKD'),$sked)
    Assert-Case ($before -ne (Get-ProjectionStamp $dir)) 'schedule refresh'
    Assert-Case ((Get-ProjectionGames $dir 1 1991 'SEA') -eq 2 -and $script:seasonByRecord[1] -eq 3) 'schedule length'
    $before=Get-ProjectionStamp $dir
    [IO.File]::Delete((Join-Path $dir 'Teamdata'))
    Assert-Case ($before -ne (Get-ProjectionStamp $dir)) 'roster refresh'
    Assert-Case ($null -eq (Get-ProjectionGames $dir 1 1991 'SEA')) 'missing team file'
    [IO.File]::WriteAllBytes($file,[byte[]]@(1))
    $failedRead=$false
    try { [void](Get-PlayerYears $dir 'KENGRIFFEY') } catch { $failedRead=$true }
    Assert-Case ($failedRead -and $script:replayBytes.Length -eq 3600) 'partial roster never cached'
    $script:verifiedReplay=@{Key='old'}
    Set-ApcRoot ''
    Assert-Case (!$script:verifiedReplay -and !$script:projectionKey) 'reset replay state'
} finally {
    if ([IO.Directory]::Exists($dir)) { [IO.Directory]::Delete($dir,$true) }
}
Write-Output "$checks stability checks passed."
