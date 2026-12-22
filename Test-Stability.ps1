# Load only pure functions and file readers from the released script. No APC process required.
$ErrorActionPreference='Stop'
. (Join-Path $PSScriptRoot 'DataFolder.ps1')
$tokens=$null
$errors=$null
$tree=[Management.Automation.Language.Parser]::ParseFile((Join-Path $PSScriptRoot 'Card.ps1'),[ref]$tokens,[ref]$errors)
if ($errors.Count) { throw $errors[0].Message }
foreach ($fn in 'Convert-NameKey','Get-PlayerYears','Get-ReplayRecord','Get-TeamCode','Get-ProjectionStamp','Get-ProjectionGames','Get-ComparisonOuts','Get-ProjectedCount','Convert-LiveBattingRow','Convert-LiveReplayRow') {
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
