$ErrorActionPreference = 'Stop'
$logPath = Join-Path $env:LOCALAPPDATA 'APC Career Card\startup.log'
function Write-LaunchLog($message) {
    try {
        [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($logPath))
        [IO.File]::AppendAllText($logPath, ("{0:u}  {1}" -f [DateTime]::UtcNow,$message) + [Environment]::NewLine,[Text.Encoding]::Unicode)
    } catch { Write-Verbose $_ }
}
try {
    $scriptFile = Join-Path $PSScriptRoot 'Launch.ps1'
    $info = New-Object Diagnostics.ProcessStartInfo
    $info.FileName = Join-Path $PSHOME 'powershell.exe'
    $info.Arguments = '-NoLogo -NoProfile -STA -ExecutionPolicy Bypass -File "' + $scriptFile + '"'
    $info.WorkingDirectory = $PSScriptRoot
    $info.UseShellExecute = $false
    $info.CreateNoWindow = $true
    Write-LaunchLog "Starting Career Card from $PSScriptRoot"
    $child = [Diagnostics.Process]::Start($info)
    try {
        Write-LaunchLog "Started Career Card process $($child.Id)"
        $child.WaitForExit()
        $code = $child.ExitCode
    } finally { $child.Dispose() }
    exit $code
} catch {
    Write-LaunchLog $_.Exception.Message
    exit 1
}
