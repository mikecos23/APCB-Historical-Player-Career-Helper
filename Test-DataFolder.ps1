$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'DataFolder.ps1')
$temp = Join-Path ([IO.Path]::GetTempPath()) ('APCB test '+[guid]::NewGuid())
try {
    $roots = @(foreach ($name in 'APC one','APC two') {
        $dir = Join-Path $temp $name
        $save = Join-Path $dir 'Seasons\1977B'
        [void][IO.Directory]::CreateDirectory($save)
        $bytes = New-Object byte[] 17017
        $field = if ($name -eq 'APC one') { $save } else { 'Seasons\1977B' }
        [Text.Encoding]::Default.GetBytes($field).CopyTo($bytes,16867)
        [IO.File]::WriteAllBytes((Join-Path $dir 'BaseballSetup.dat'),$bytes)
        [IO.File]::WriteAllBytes((Join-Path $save 'BBPLAYER'),(New-Object byte[] 1200))
        if ((Read-ApcSeason $dir) -ne $save) { throw "Incorrect season for $name" }
        $dir
    })
    $script:apcPref = Join-Path $temp 'preference.txt'
    [IO.File]::WriteAllText($script:apcPref,$roots[1])
    Initialize-ApcFolder
    if ($script:apcRoot -ne $roots[1]) { throw 'Saved selection failed' }
    if (@(Find-ApcRoots ($roots + $roots)).Count -ne 2) { throw 'Ambiguous installation detection failed' }
    [IO.File]::Delete((Join-Path $roots[0] 'Seasons\1977B\BBPLAYER'))
    if (@(Find-ApcRoots $roots).Count -ne 1) { throw 'Missing roster accepted' }
    [IO.File]::WriteAllBytes((Join-Path $roots[1] 'BaseballSetup.dat'),[byte[]]@(1,2))
    if (@(Find-ApcRoots $roots).Count) { throw 'Truncated setup accepted' }
    Write-Output 'APC folder checks passed.'
} finally {
    if ([IO.Directory]::Exists($temp)) { [IO.Directory]::Delete($temp,$true) }
}
