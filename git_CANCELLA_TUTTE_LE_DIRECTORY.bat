@echo off
setlocal EnableExtensions
REM ==========================================================================
REM  NOME FILE : git_CANCELLA_TUTTE_LE_DIRECTORY.bat
REM  POSIZIONE : c:\CASA\LINGUAGGI\ACCESS\PROGETTI_MDB\MSYS\
REM  SCOPO     : per ciascun microprogetto MSys:
REM              1) controlla che non ci siano modifiche non salvate
REM              2) fa una COPIA DI BACKUP fuori da MSYS
REM              3) cancella la cartella
REM              4) la riscarica da GitHub
REM              5) rimette i file locali che non sono su GitHub
REM                 (.gitignore, git_LOG.txt, AA_BACKUP_GITHUB, AA_SALVATAGGI, ...)
REM
REM  PROTEZIONI
REM   - tocca SOLO le 20 cartelle elencate nei CONTROLLI e nell'ELABORAZIONE,
REM     mai la cartella MSYS ne' altre cartelle
REM   - controllo preventivo (sola lettura): si ferma se in una cartella ci sono
REM     modifiche non committate o commit non ancora inviati su GitHub
REM   - chiede di digitare CANCELLA prima di qualunque modifica
REM   - chiede S/N per OGNI cartella
REM   - non cancella nulla se il backup non e' completo
REM   - il backup e' in  ..\BACKUP_MSYS_PRIMA_RICLONA_<data_ora>\  (fuori da MSYS)
REM   - il backup NON viene mai cancellato dal bat: eliminarlo a mano quando non serve
REM   - log: git_CANCELLA_TUTTE_LE_DIRECTORY_LOG.txt, accanto al bat
REM ==========================================================================

REM --- SETTORE 1 - INIZIALIZZAZIONE ------------------------------------------
cd /d "%~dp0.."
set "BASE=%~dp0..\"
set "LOG=%~dpn0_LOG.txt"
set "URL_BASE=https://github.com/icivixwalter/"
for %%P in ("%BASE%..") do set "PARENT=%%~fP"
for /f "usebackq delims=" %%D in (`powershell -NoProfile -Command "Get-Date -Format 'yyyy-MM-dd_HH-mm-ss'"`) do set "ADESSO=%%D"
if not defined ADESSO set "ADESSO=SENZA_DATA"
set "BKROOT=%PARENT%\BACKUP_MSYS_PRIMA_RICLONA_%ADESSO%"
set /a N_OK=0
set /a N_SALT=0
set /a N_ERR=0
set /a N_PROB=0

call :SCRIVI ""
call :SCRIVI "##########################################################################"
call :SCRIVI "  RICLONA MICROPROGETTI MSYS - avvio %ADESSO%"
call :SCRIVI "  cartella base : %BASE%"
call :SCRIVI "  backup in     : %BKROOT%"
call :SCRIVI "##########################################################################"

REM --- SETTORE 2 - CONTROLLI PRELIMINARI -------------------------------------
call :SCRIVI "SETTORE 2 - CONTROLLI PRELIMINARI"
where git >nul 2>&1
if errorlevel 1 (
    call :SCRIVI "  git non trovato nel PATH: impossibile proseguire."
    goto :FINE
)
call :SCRIVI "  git presente: OK"

REM --- SETTORE 3 - CONTROLLO PREVENTIVO (sola lettura, nulla viene modificato)
REM  per escludere una cartella: mettere REM davanti alla riga
call :SCRIVI "SETTORE 3 - CONTROLLO PREVENTIVO (nessuna modifica)"
call :CONTROLLA "MSYS_ATTIVA_GEST" "MSYS_ATTIVA_GEST" "main"
call :CONTROLLA "MSys_AA_PROJECT_E_MASTER_PLAN" "MSys_AA_PROJECT_E_MASTER_PLAN" "main"
call :CONTROLLA "MSys_DF00" "MSys_DF00" "main"
call :CONTROLLA "MSys_DF01" "MSys_DF01" "main"
call :CONTROLLA "MSys_DF02" "MSys_DF02" "main"
call :CONTROLLA "MSys_DF03" "MSys_DF03" "main"
call :CONTROLLA "MSys_DF04" "MSys_DF04" "main"
call :CONTROLLA "MSys_DF05" "MSys_DF05" "main"
call :CONTROLLA "MSys_DF06" "MSys_DF06" "main"
call :CONTROLLA "MSys_DF10" "MSys_DF10" "main"
call :CONTROLLA "MSys_DF11" "MSys_DF11" "main"
call :CONTROLLA "MSys_DF12" "MSys_DF12" "main"
call :CONTROLLA "MSys_DF13" "MSys_DF13" "main"
call :CONTROLLA "MSys_DF14" "MSys_DF14" "main"
call :CONTROLLA "MSys_TB01_PROGETTI" "MSys_TB01_PROGETTI" "main"
call :CONTROLLA "MSys_TB06_MENU" "MSys_TB06_MENU" "main"
call :CONTROLLA "Msys_TB12_FILES" "Msys_TB12_FILES" "main"
call :CONTROLLA "Msys_TB30_UTIL" "Msys_TB30_UTIL" "calcolo"
call :CONTROLLA "MSys_TB99_LINK" "MSys_TB99_LINK" "main"
call :CONTROLLA "MSys_TREEVIEW" "MSys_TREEVIEW" "main"

if %N_PROB% gtr 0 (
    call :SCRIVI ""
    call :SCRIVI "  *** %N_PROB% cartella/e con modifiche NON salvate su GitHub: NESSUNA cartella toccata."
    call :SCRIVI "  *** Lanciare prima DOS_ATTIVA_TUTTI_GIT.bat, poi rilanciare questo bat."
    goto :FINE
)
call :SCRIVI "  Controllo preventivo: tutte le cartelle sono allineate con GitHub"

REM --- SETTORE 4 - CONFERMA GENERALE -----------------------------------------
call :SCRIVI ""
echo.
echo  ATTENZIONE: le cartelle scelte verranno copiate in backup, cancellate e riclonate da GitHub.
echo  Il backup restera' in: %BKROOT%
echo.
set "CONF="
set /p "CONF=Digitare CANCELLA (tutto maiuscolo) per proseguire, altro per uscire: "
if not "%CONF%"=="CANCELLA" (
    call :SCRIVI "  Conferma non data: uscita senza modifiche."
    goto :FINE
)
call :SCRIVI "  Conferma data: si procede cartella per cartella."
mkdir "%BKROOT%" 2>nul

REM --- SETTORE 5 - ELABORAZIONE, UNA CARTELLA ALLA VOLTA (S/N per ciascuna) --
call :SCRIVI "SETTORE 5 - ELABORAZIONE"
call :PROCESSA "MSYS_ATTIVA_GEST" "MSYS_ATTIVA_GEST" "main"
call :PROCESSA "MSys_AA_PROJECT_E_MASTER_PLAN" "MSys_AA_PROJECT_E_MASTER_PLAN" "main"
call :PROCESSA "MSys_DF00" "MSys_DF00" "main"
call :PROCESSA "MSys_DF01" "MSys_DF01" "main"
call :PROCESSA "MSys_DF02" "MSys_DF02" "main"
call :PROCESSA "MSys_DF03" "MSys_DF03" "main"
call :PROCESSA "MSys_DF04" "MSys_DF04" "main"
call :PROCESSA "MSys_DF05" "MSys_DF05" "main"
call :PROCESSA "MSys_DF06" "MSys_DF06" "main"
call :PROCESSA "MSys_DF10" "MSys_DF10" "main"
call :PROCESSA "MSys_DF11" "MSys_DF11" "main"
call :PROCESSA "MSys_DF12" "MSys_DF12" "main"
call :PROCESSA "MSys_DF13" "MSys_DF13" "main"
call :PROCESSA "MSys_DF14" "MSys_DF14" "main"
call :PROCESSA "MSys_TB01_PROGETTI" "MSys_TB01_PROGETTI" "main"
call :PROCESSA "MSys_TB06_MENU" "MSys_TB06_MENU" "main"
call :PROCESSA "Msys_TB12_FILES" "Msys_TB12_FILES" "main"
call :PROCESSA "Msys_TB30_UTIL" "Msys_TB30_UTIL" "calcolo"
call :PROCESSA "MSys_TB99_LINK" "MSys_TB99_LINK" "main"
call :PROCESSA "MSys_TREEVIEW" "MSys_TREEVIEW" "main"

REM --- SETTORE 6 - RIEPILOGO ------------------------------------------------
:FINE
call :SCRIVI ""
call :SCRIVI "SETTORE 6 - RIEPILOGO"
call :SCRIVI "  riclonate                       : %N_OK%"
call :SCRIVI "  saltate                         : %N_SALT%"
call :SCRIVI "  in errore                       : %N_ERR%"
call :SCRIVI "  bloccate al controllo preventivo : %N_PROB%"
if %N_ERR% gtr 0 (
    call :SCRIVI "  *** ESITO: CI SONO ERRORI - vedere il log e il backup in %BKROOT%"
) else (
    call :SCRIVI "  ESITO: nessun errore"
)
echo.
pause
endlocal
exit /b 0

REM ==========================================================================
REM  ROUTINE
REM ==========================================================================

REM --- :CONTROLLA NOME REPO BRANCH  (sola lettura) ---------------------------
:CONTROLLA
set "NOME=%~1"
set "DIR=%BASE%%~1"
if not exist "%DIR%\.git" (
    call :SCRIVI "  %NOME% : non presente, verra' solo clonata (nessun backup necessario)"
    exit /b 0
)
git -C "%DIR%" fetch origin >nul 2>&1
if errorlevel 1 (
    call :SCRIVI "  %NOME% : *** ERRORE fetch da GitHub: controllo non possibile"
    set /a N_PROB+=1
    exit /b 0
)
set "NMOD=0"
for /f %%N in ('git -C "%DIR%" status --porcelain ^| find /c /v ""') do set "NMOD=%%N"
set "NAVANTI=x"
for /f %%N in ('git -C "%DIR%" rev-list --count "@{u}..HEAD" 2^>nul') do set "NAVANTI=%%N"
if not "%NMOD%"=="0" (
    call :SCRIVI "  %NOME% : *** %NMOD% modifiche NON committate"
    set /a N_PROB+=1
    exit /b 0
)
if not "%NAVANTI%"=="0" (
    call :SCRIVI "  %NOME% : *** commit NON inviati su GitHub (%NAVANTI%) oppure upstream mancante"
    set /a N_PROB+=1
    exit /b 0
)
call :SCRIVI "  %NOME% : OK (nessuna modifica non salvata)"
exit /b 0

REM --- :PROCESSA NOME REPO BRANCH --------------------------------------------
:PROCESSA
set "NOME=%~1"
set "DIR=%BASE%%~1"
set "BK=%BKROOT%\%~1"
set "BR=%~3"
set "RISP="
set /p "RISP=Riclonare %NOME% ? (S=si, N=salta): "
if /i not "%RISP%"=="S" (
    call :SCRIVI "  %NOME% : SALTATA su richiesta"
    set /a N_SALT+=1
    exit /b 0
)

set "HAGIT=0"
if exist "%DIR%\.git" set "HAGIT=1"
if "%HAGIT%"=="1" (
    call :SCRIVI "  %NOME% : backup in corso..."
    robocopy "%DIR%" "%BK%" /E /R:1 /W:1 /NFL /NDL /NJH /NJS >nul
    if errorlevel 8 (
        call :SCRIVI "  %NOME% : *** ERRORE backup: cartella NON toccata"
        set /a N_ERR+=1
        exit /b 1
    )
    if not exist "%BK%\.git" (
        call :SCRIVI "  %NOME% : *** ERRORE backup incompleto (manca .git): cartella NON toccata"
        set /a N_ERR+=1
        exit /b 1
    )
    call :SCRIVI "  %NOME% : backup OK in %BK%"
    rd /s /q "%DIR%" 2>nul
    if exist "%DIR%" (
        call :SCRIVI "  %NOME% : *** ERRORE: cartella non cancellabile (file aperto?). Backup in %BK%"
        set /a N_ERR+=1
        exit /b 1
    )
    call :SCRIVI "  %NOME% : cartella cancellata"
)

git clone -q -b %BR% %URL_BASE%%~2.git "%DIR%"
if errorlevel 1 (
    call :SCRIVI "  %NOME% : *** ERRORE clone da GitHub. Backup in %BK%"
    set /a N_ERR+=1
    exit /b 1
)
call :SCRIVI "  %NOME% : riclonata da GitHub (branch %BR%)"

if "%HAGIT%"=="1" (
    REM rimette i file locali NON su GitHub (copia solo i file mancanti, mai sovrascrive)
    robocopy "%BK%" "%DIR%" /E /XD .git /XC /XN /XO /R:0 /W:0 /NFL /NDL /NJH /NJS >nul
    call :SCRIVI "  %NOME% : file locali mancanti ripristinati dal backup"
)
set /a N_OK+=1
exit /b 0

REM --- :SCRIVI "testo"  -> a video e nel log -------------------------------
:SCRIVI
if "%~1"=="" goto :SCRIVI_VUOTO
echo(%~1
>> "%LOG%" echo(%~1
exit /b 0
:SCRIVI_VUOTO
echo.
>> "%LOG%" echo.
exit /b 0
