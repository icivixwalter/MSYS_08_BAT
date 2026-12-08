@echo off
rem ==========================================================================
rem  MSYS_MASTER_PLAN.bat - apre il master plan generale di MSYS con il menu
rem  ad albero a scomparsa che naviga tutti i master plan dei microprogetti.
rem
rem  1) rigenera le pagine HTML dai file .md (sola scrittura nei soli HTML)
rem  2) rigenera il menu unico MSYS_MENU.js
rem  3) apre MASTER_PLAN\MSYS_00_MASTER_PLAN.html nel browser
rem
rem  Non tocca database, non tocca i .md dei microprogetti, non fa git.
rem  Per aprire senza rigenerare: scegliere 1.
rem ==========================================================================
setlocal
cd /d "%~dp0.."
set "STR=00_PROGETTO_MASTER_PLAN\MSys_DEF_MSYS_PROJECT\STRUMENTI"
set "PAGINA=00_PROGETTO_MASTER_PLAN\MSys_DEF_MSYS_PROJECT\MASTER_PLAN\MSYS_00_MASTER_PLAN.html"

echo ************************************************************
echo ***   MSYS - MASTER PLAN GENERALE
echo ************************************************************
echo   1  APRI          (apre la pagina come e' gia' generata)
echo   2  RIGENERA e APRI  (aggiorna HTML e menu, poi apre)
echo   0  ESCI
echo ************************************************************
set "SCELTA="
set /p "SCELTA=Scelta: "

if "%SCELTA%"=="0" goto fine
if "%SCELTA%"=="1" goto apri
if "%SCELTA%"=="2" goto rigenera
echo Scelta non valida.
pause
goto fine

:rigenera
echo.
echo === 1) pagine HTML
where py >nul 2>nul
if %errorlevel%==0 (py -3 "%STR%\genera_master_plan.py") else (python "%STR%\genera_master_plan.py")
if errorlevel 1 (
    echo ERRORE nella generazione delle pagine HTML.
    pause
    goto fine
)
echo.
echo === 2) menu ad albero unico
if %errorlevel%==0 (py -3 "%STR%\menu_msys.py") else (python "%STR%\menu_msys.py")
if errorlevel 1 (
    echo ERRORE nella generazione del menu.
    pause
    goto fine
)

:apri
if not exist "%PAGINA%" (
    echo Pagina non trovata: %PAGINA%
    pause
    goto fine
)
echo.
echo Apro: %PAGINA%
start "" "%~dp0..\%PAGINA%"

:fine
endlocal
exit /b 0
