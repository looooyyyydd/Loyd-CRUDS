@echo off
:: Launch backend launcher in a new PowerShell window and keep it open on completion/errors
start "Start Track2 Backend" powershell -NoLogo -NoProfile -ExecutionPolicy Bypass -NoExit -File "%~dp0scripts\run-backend.ps1"
exit /b 0
