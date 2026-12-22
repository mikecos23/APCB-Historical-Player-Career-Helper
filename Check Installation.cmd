@echo off
setlocal
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -NonInteractive -ExecutionPolicy Bypass -File "%~dp0Verify-Data.ps1"
if errorlevel 1 (
  echo Checks failed. Please copy the error above.
  pause
  exit /b 1
)
echo All checks passed.
pause
