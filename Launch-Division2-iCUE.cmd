@echo off
setlocal
cd /d "%~dp0"
echo.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Launch-Division2-iCUE.ps1"
if errorlevel 1 (
  echo.
  echo Launcher stopped with an error. Read the message above.
  pause
)
endlocal
