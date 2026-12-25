@echo off
setlocal DisableDelayedExpansion
echo Checking APCB Historical Player Career Helper 2.7.6...
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -NonInteractive -ExecutionPolicy Bypass -File "%~dp0Verify-Data.ps1"
if errorlevel 1 (
  echo Checks failed. Please copy the error above.
  pause
  exit /b 1
)
echo All checks passed.
echo Start Career Card.vbs opens the helper without a console.
echo For setup help, open Read Me.txt.
pause
