@echo off
rem DOS_ATTIVA_7ZIP_INCREMENTALE_INTERNO.bat - SALVATAGGI collettivi: collegato a SALVATAGGI_COLLETTIVI (sostituisce l'elenco vecchio)
cd /d "%~dp0.."
powershell -NoProfile -ExecutionPolicy Bypass -File "00_PROGETTO_MASTER_PLAN\MSys_DEF_MSYS_PROJECT\STRUMENTI\SALVATAGGI_COLLETTIVI.ps1"
echo.
pause
exit /b 0