@echo off
rem DOS_ATTIVA_TUTTI_PULL_GIT.bat - PULL collettivo: collegato a AGGIORNA_TUTTO (sostituisce l'elenco vecchio per cartella)
cd /d "%~dp0.."
powershell -NoProfile -ExecutionPolicy Bypass -File "00_PROGETTO_MASTER_PLAN\MSys_DEF_MSYS_PROJECT\STRUMENTI\AGGIORNA_TUTTO.ps1" -Azione PULL
echo.
pause
exit /b 0