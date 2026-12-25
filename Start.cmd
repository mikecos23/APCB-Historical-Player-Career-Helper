@echo off
setlocal DisableDelayedExpansion
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoLogo -NoProfile -STA -ExecutionPolicy Bypass -File "%~dp0Launch.ps1"
if errorlevel 1 (
  echo Start failed. Run Check Installation.cmd and review the log below.
  echo "%LOCALAPPDATA%\APC Career Card\startup.log"
  pause
  exit /b 1
)
exit /b 0
