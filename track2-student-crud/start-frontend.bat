@echo off
:: Launch frontend launcher in a new PowerShell window and keep it open on completion/errors
start "Start Track2 Frontend" powershell -NoLogo -NoProfile -ExecutionPolicy Bypass -NoExit -File "%~dp0scripts\run-frontend.ps1"
exit /b 0
