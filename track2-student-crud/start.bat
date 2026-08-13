@echo off
:: Launch the PowerShell launcher in a new PowerShell window and keep it open on completion/errors
start "Start Track2 App" powershell -NoLogo -NoProfile -ExecutionPolicy Bypass -NoExit -File "%~dp0scripts\run-all.ps1"
exit /b 0
