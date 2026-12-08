@echo off
rem Aggiunge o aggiorna i profili di Windows Terminal dei microprogetti ACCESS.
rem Modifica il file: %LOCALAPPDATA%\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json
rem I profili da creare/aggiornare sono in AGGIORNA_PROFILI_WT.ps1 (lista $defs).
chcp 65001 >nul
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0AGGIORNA_PROFILI_WT.ps1"
echo.
pause
