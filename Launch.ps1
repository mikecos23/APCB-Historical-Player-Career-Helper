$ErrorActionPreference = 'Stop'
try {
    foreach ($name in 'Card.ps1','DataFolder.ps1','CardHeading.ps1','history.zip','profiles.zip','teams.json','milestones.zip','honors.zip','transactions.zip','uniforms.json') {
        $path = Join-Path $PSScriptRoot $name
        if (!(Test-Path -LiteralPath $path -PathType Leaf)) { throw "Missing required file: $path" }
    }
    & (Join-Path $PSScriptRoot 'Card.ps1')
} catch {
    $failure = $_
    try {
        $directory = Join-Path $env:LOCALAPPDATA 'APC Career Card'
        [void][IO.Directory]::CreateDirectory($directory)
        $entry = "{0:u}  {1}
{2}
{3}
" -f [DateTime]::UtcNow,$failure.Exception.Message,$failure.InvocationInfo.PositionMessage,$failure.ScriptStackTrace
        [IO.File]::AppendAllText((Join-Path $directory 'startup.log'),$entry,[Text.Encoding]::Unicode)
    } catch {
        Add-Type -AssemblyName System.Windows.Forms
        [void][Windows.Forms.MessageBox]::Show($failure.Exception.Message, 'APC Career Card')
    }
    exit 1
}
exit 0
