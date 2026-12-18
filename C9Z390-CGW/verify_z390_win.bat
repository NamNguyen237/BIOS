@echo off
:: Tu dong xin quyen Administrator va chay verify_z390_win.ps1
net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0verify_z390_win.ps1"
echo.
pause
