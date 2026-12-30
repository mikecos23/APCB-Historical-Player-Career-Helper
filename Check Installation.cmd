@echo off
setlocal DisableDelayedExpansion
if not exist "%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" (
  echo Windows PowerShell is missing. See Security and Privacy.txt.
  pause
  exit /b 1
)
echo Checking APCB Historical Player Career Helper 2.10.12.6...
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -NonInteractive -ExecutionPolicy Bypass -File "%~dp0Verify-Data.ps1"
if errorlevel 1 (
  echo Checks failed. Please copy the error above.
  pause
  exit /b 1
)
echo All checks passed. Review any text recognition warning above.
echo Open APCB Career Helper.exe in the main folder.
echo No VBScript is needed for the EXE.
echo For setup help, open Read Me.txt.
pause
