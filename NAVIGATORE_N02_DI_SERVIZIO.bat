@echo off
chcp 65001 >nul
rem ==========================================================================
rem  MSYS_GESTIONE_ATTIVITA.bat - NAVIGATORE unico delle attivita' di MSYS
rem  Unico bat nella cartella madre. Tutti gli altri bat stanno in 08_BAT\.
rem  Menu a lettere: ogni voce apre un sottomenu; 0 torna al livello sopra.
rem  Disco locale C:.
rem
rem  M MASTER PLAN   A apri  R rigenera generale+menu  M microprogetti  C collaudo
rem  G GIT COLLETT.  T stato  P pull  C commit  U push  F manifesti hash
rem  S SALVATAGGI    T tutti i progetti  U un solo progetto
rem  R PROFILI WT    A aggiorna profili  O apri profilo ACCESS MSYS
rem  Z RICOSTRUZIONE DA ZERO  aiuto e doppia conferma SI
rem  I ISTRUZIONI    numeri 1-13 con la spiegazione di ogni attivita'
rem ==========================================================================
setlocal
rem copia di riserva del navigatore: la radice MSYS e' la cartella sopra 08_BAT
set "ROOT=%~dp0..\"
cd /d "%ROOT%"
set "DEF=00_PROGETTO_MASTER_PLAN\MSys_DEF_MSYS_PROJECT"
set "STR=%DEF%\STRUMENTI"
set "AGG=%STR%\AGGIORNA_TUTTO.ps1"
set "BAT=%ROOT%08_BAT"
set "PS=powershell -NoProfile -ExecutionPolicy Bypass -File"
set "PY=py -3"
where py >nul 2>nul
if errorlevel 1 set "PY=python"
set "FILECMD=%ROOT%MSYS_COMANDI.txt"
set "MSGF=%TEMP%\msys_nav_esito.txt"
if exist "%MSGF%" del "%MSGF%"
rem registro dei lavori: nel livello 20 (20_LOG), in aggiunta, mai sovrascritto (CLAUDE.md, sezione 4)
set "LOGDIR=%ROOT%20_LOG"
set "LOGNAV=%LOGDIR%\NAVIGATORE_LOG.txt"
call :LOGNAV "AVVIO" "navigatore N02 di servizio"

rem ============================ MENU PRINCIPALE ============================
:menu
cls
call :intestazione
echo   M  MASTER PLAN
echo   G  GIT COLLETTIVO   (stato, pull, commit, push, manifesti)
echo   S  SALVATAGGI 7z    (Access chiuso)
echo   R  PROFILI WINDOWS TERMINAL
echo   I  ISTRUZIONI D'USO
echo   C  COMANDI DA FILE  (MSYS_COMANDI.txt)
echo   L  ELENCO COMANDI IMPORTATI  (mostra o nascondi)
echo   Z  RICOSTRUZIONE DA ZERO DA GITHUB  (aiuto e doppia conferma)
echo   0  ESCI
echo ************************************************************
if defined LISTA_ON call :mostra_lista
set "SCELTA="
set /p "SCELTA=Scelta: "
rem la voce scelta va nel registro solo se e' una lettera del menu (testo fisso, niente input libero)
if /I "%SCELTA%"=="M" call :LOGVOCE "M" "MASTER PLAN"
if /I "%SCELTA%"=="G" call :LOGVOCE "G" "GIT COLLETTIVO"
if /I "%SCELTA%"=="S" call :LOGVOCE "S" "SALVATAGGI"
if /I "%SCELTA%"=="R" call :LOGVOCE "R" "PROFILI WT"
if /I "%SCELTA%"=="I" call :LOGVOCE "I" "ISTRUZIONI"
if /I "%SCELTA%"=="C" call :LOGVOCE "C" "COMANDI DA FILE"
if /I "%SCELTA%"=="L" call :LOGVOCE "L" "ELENCO COMANDI"
if /I "%SCELTA%"=="Z" call :LOGVOCE "Z" "RICOSTRUZIONE DA ZERO"
if /I "%SCELTA%"=="M" goto m_menu
if /I "%SCELTA%"=="G" goto g_menu
if /I "%SCELTA%"=="S" goto s_menu
if /I "%SCELTA%"=="R" goto r_menu
if /I "%SCELTA%"=="I" goto i_menu
if /I "%SCELTA%"=="C" goto c_menu
if /I "%SCELTA%"=="L" goto l_toggle
if /I "%SCELTA%"=="Z" goto z_ricostruisci
if "%SCELTA%"=="0" goto fine
echo Scelta non valida.
pause
goto menu

rem ============================ C COMANDI DA FILE ==========================
rem Legge MSYS_COMANDI.txt ogni volta che si apre la voce (cosi' vede le modifiche da GitHub).
rem Formato: ID|MENU|COMANDO|SIGNIFICATO|CONFERMA. CONFERMA=S chiede SI prima.
rem Nei comandi non usare | & % ( ) perche' il file viene letto da cmd.
:c_menu
cls
call :intestazione
if not exist "%FILECMD%" ( echo File comandi non trovato: %FILECMD% & pause & goto menu )
call :mostra_lista
echo ************************************************************
echo Digita l'ID del comando. Invio da solo = scegli con le frecce. 0 = torna.
set "SCELTA="
set /p "SCELTA=ID: "
if "%SCELTA%"=="0" goto menu
if "%SCELTA%"=="" goto c_scegli
:c_risolvi
set "CMDSEL="
set "CONFSEL="
for /f "usebackq skip=1 tokens=1-5 delims=|" %%a in ("%FILECMD%") do if "%%a"=="%SCELTA%" ( set "CMDSEL=%%c" & set "CONFSEL=%%e" )
if not defined CMDSEL ( echo ID non trovato. & pause & goto c_menu )
if /I "%CONFSEL%"=="S" goto c_conferma
goto c_esegui
:c_conferma
set "CONF="
set /p "CONF=Comando che modifica file. Digita SI per eseguire (altro = annulla): "
if /I not "%CONF%"=="SI" ( echo Annullato, nulla e' stato toccato. & pause & goto c_menu )
:c_esegui
rem l'esito va nel file di messaggi: compare in alto alla schermata, sotto l'intestazione
echo ESEGUITO ID %SCELTA%> "%MSGF%"
call :LOGNAV "COMANDO" "ID %SCELTA% - %CMDSEL%"
call %CMDSEL% >> "%MSGF%" 2>&1
call :LOGNAV "FINE" "ID %SCELTA% terminato"
goto c_menu

:c_scegli
rem Invio senza ID: apre il selettore con le frecce (MSYS_SELETTORE.ps1). Esc = torna alla voce C.
set "PICK="
for /f "delims=" %%i in ('powershell -NoProfile -ExecutionPolicy Bypass -File "%ROOT%MSYS_SELETTORE.ps1" "%FILECMD%"') do set "PICK=%%i"
if not defined PICK goto c_menu
set "SCELTA=%PICK%"
goto c_risolvi

rem ============================ INTESTAZIONE, ELENCO, ESITO ================
:intestazione
echo ************************************************************
echo ***   MSYS - NAVIGATORE N02 DI SERVIZIO   (disco locale C:)
echo CARTELLA CORRENTE: %ROOT%
echo.
echo I COMANDI SONO CARICATI DA MSYS_COMANDI.txt (voce C e L).
echo Dopo un pull riapri questo navigatore.
echo ************************************************************
if exist "%MSGF%" (
  echo ---- ESITO DELL'ULTIMO LAVORO ----
  type "%MSGF%"
  echo ----------------------------------
)
echo.
echo.
goto :eof

:mostra_lista
echo.
echo ===================== COMANDI IMPORTATI DA MSYS_COMANDI.txt =====================
echo.
echo   ID   MENU       SIGNIFICATO
for /f "usebackq skip=1 tokens=1-5 delims=|" %%a in ("%FILECMD%") do echo   %%a   %%b   %%d
echo.
echo   COMANDO ESEGUITO DA CIASCUN ID:
for /f "usebackq skip=1 tokens=1-5 delims=|" %%a in ("%FILECMD%") do echo   %%a   %%c
echo.
echo =================================================================================
goto :eof

:l_toggle
rem primo L: mostra l'elenco; L di nuovo: lo nasconde
if defined LISTA_ON (set "LISTA_ON=") else (set "LISTA_ON=1")
goto menu

rem ============================ M MASTER PLAN ==============================
:m_menu
cls
echo ************************************************************
echo ***   M  MASTER PLAN
echo ************************************************************
echo   A  Apri il master plan generale
echo   R  Rigenera master plan generale e menu, poi apri
echo   M  Rigenera il master plan dei microprogetti
echo   C  Collaudo di tutti i database  (Access chiuso)
echo   0  torna al menu principale
echo ************************************************************
set "SCELTA="
set /p "SCELTA=Scelta: "
if /I "%SCELTA%"=="A" goto m_apri
if /I "%SCELTA%"=="R" goto m_rigenera
if /I "%SCELTA%"=="M" goto m_micro
if /I "%SCELTA%"=="C" goto m_collaudo
if "%SCELTA%"=="0" goto menu
echo Scelta non valida.
pause
goto m_menu

:m_apri
start "" "%ROOT%%DEF%\MASTER_PLAN\MSYS_00_MASTER_PLAN.html"
goto m_menu

:m_rigenera
%PY% "%STR%\genera_master_plan.py"
if errorlevel 1 ( echo ERRORE nel master plan generale. & goto fine_azione_m )
%PY% "%STR%\menu_msys.py"
if errorlevel 1 ( echo ERRORE nel menu. & goto fine_azione_m )
start "" "%ROOT%%DEF%\MASTER_PLAN\MSYS_00_MASTER_PLAN.html"
goto fine_azione_m

:m_micro
%PS% "%AGG%" -Azione MASTERPLAN
goto fine_azione_m

:m_collaudo
call :controlla_access
if errorlevel 1 goto fine_azione_m
call "%ROOT%%DEF%\COLLAUDO_MSYS.bat"
goto m_menu

:fine_azione_m
echo.
echo --- fine azione ---
pause
goto m_menu

rem ============================ G GIT COLLETTIVO ===========================
:g_menu
cls
echo ************************************************************
echo ***   G  GIT COLLETTIVO
echo ************************************************************
echo   T  STATO      (solo lettura)
echo   P  PULL       (pull --ff-only, mai forzato)
echo   C  COMMIT     (solo locale, chiede messaggio e SI)
echo   U  PUSH       (solo repository con commit pendenti, chiede SI)
echo   F  MANIFESTI hash (CASA o UFFICIO)
echo   0  torna al menu principale
echo ************************************************************
set "SCELTA="
set /p "SCELTA=Scelta: "
if /I "%SCELTA%"=="T" goto g_stato
if /I "%SCELTA%"=="P" goto g_pull
if /I "%SCELTA%"=="C" goto g_commit
if /I "%SCELTA%"=="U" goto g_push
if /I "%SCELTA%"=="F" goto g_manifesti
if "%SCELTA%"=="0" goto menu
echo Scelta non valida.
pause
goto g_menu

:g_stato
%PS% "%AGG%" -Azione STATO
goto fine_azione_g

:g_pull
%PS% "%AGG%" -Azione PULL
goto fine_azione_g

:g_commit
set "MSG="
set /p "MSG=Messaggio del commit (vuoto = aggiornamento MSYS): "
if "%MSG%"=="" set "MSG=aggiornamento MSYS"
%PS% "%AGG%" -Azione COMMIT -Messaggio "%MSG%"
goto fine_azione_g

:g_push
%PS% "%AGG%" -Azione PUSH
goto fine_azione_g

:g_manifesti
set "LUOGO="
set /p "LUOGO=Luogo (UFFICIO o CASA): "
if /I "%LUOGO%"=="UFFICIO" ( %PS% "%AGG%" -Azione MANIFESTI -Luogo UFFICIO & goto fine_azione_g )
if /I "%LUOGO%"=="CASA" ( %PS% "%AGG%" -Azione MANIFESTI -Luogo CASA & goto fine_azione_g )
echo Luogo non valido: scrivi UFFICIO oppure CASA.
goto fine_azione_g

:fine_azione_g
echo.
echo --- fine azione ---
pause
goto g_menu

rem ============================ S SALVATAGGI ===============================
:s_menu
cls
echo ************************************************************
echo ***   S  SALVATAGGI 7z  (Access chiuso, chiede SI)
echo ************************************************************
echo   T  Tutti i progetti
echo   U  Un solo progetto
echo   0  torna al menu principale
echo ************************************************************
set "SCELTA="
set /p "SCELTA=Scelta: "
if /I "%SCELTA%"=="T" goto s_tutti
if /I "%SCELTA%"=="U" goto s_uno
if "%SCELTA%"=="0" goto menu
echo Scelta non valida.
pause
goto s_menu

:s_tutti
set "SOLO="
goto s_esegui

:s_uno
set "SOLO="
set /p "SOLO=Progetto, es. DF14: "
if "%SOLO%"=="" goto s_menu

:s_esegui
call :controlla_access
if errorlevel 1 goto fine_azione_s
set "CONF="
set /p "CONF=Per creare gli archivi digita SI: "
if not "%CONF%"=="SI" ( echo Salvataggi annullati. & goto fine_azione_s )
if "%SOLO%"=="" (
    %PS% "%STR%\SALVATAGGI_COLLETTIVI.ps1"
) else (
    %PS% "%STR%\SALVATAGGI_COLLETTIVI.ps1" -Solo "%SOLO%"
)
goto fine_azione_s

:fine_azione_s
echo.
echo --- fine azione ---
pause
goto s_menu

rem ============================ R PROFILI WT ===============================
:r_menu
cls
echo ************************************************************
echo ***   R  PROFILI WINDOWS TERMINAL
echo ************************************************************
echo   A  Aggiorna i profili ACCESS  (backup di settings.json prima)
echo   O  Apri il profilo ACCESS MSYS
echo   0  torna al menu principale
echo ************************************************************
set "SCELTA="
set /p "SCELTA=Scelta: "
if /I "%SCELTA%"=="A" goto r_aggiorna
if /I "%SCELTA%"=="O" goto r_apri
if "%SCELTA%"=="0" goto menu
echo Scelta non valida.
pause
goto r_menu

:r_aggiorna
call "%BAT%\AGGIORNA_PROFILI_WT.bat"
goto r_menu

:r_apri
wt -p "ACCESS MSYS"
goto r_menu

:z_ricostruisci
rem La MSYS si ricostruisce SEMPRE in C:\CASA\LINGUAGGI\ACCESS\PROGETTI_MDB\MSYS.
rem Il navigatore puo' stare in PROGETTI_MDB o in una cartella di prova (tmp), ma NON dentro MSYS.
set "NAVDIR=%ROOT%"
if "%NAVDIR:~-1%"=="\" set "NAVDIR=%NAVDIR:~0,-1%"
set "TGT=C:\CASA\LINGUAGGI\ACCESS\PROGETTI_MDB\MSYS"
echo %NAVDIR%\| findstr /I /C:"\ACCESS\PROGETTI_MDB\MSYS\\" >nul && goto z_blocca_dentro
if not exist "%TGT%\" goto z_blocca_manca
set "NONVUOTA="
for /f "delims=" %%F in ('dir /b /a "%TGT%" 2^>nul') do set "NONVUOTA=1"
if defined NONVUOTA goto z_blocca_piena
cls
echo ************************************************************
echo ***   Z  RICOSTRUZIONE DA ZERO DA GITHUB  (aiuto)
echo ************************************************************
echo PRIMA DI CONFERMARE, a mano:
echo  1. la MSYS originale (C:\CASA\LINGUAGGI\ACCESS\PROGETTI_MDB\MSYS) deve essere rinominata in MSYS2;
echo  2. deve esistere una cartella MSYS VUOTA, creata da te nella stessa PROGETTI_MDB;
echo  3. il navigatore puo' stare in PROGETTI_MDB oppure in una cartella di prova (per esempio tmp),
echo     ma NON dentro MSYS.
echo Se una di queste cose manca, Z si blocca e non tocca nulla.
echo.
echo Cartella da ricostruire: %TGT%
echo Navigatore:              %NAVDIR%
echo.
echo COSA FA, PASSO PER PASSO:
echo  1. controlla che Access sia chiuso;
echo  2. clona da GitHub il repository MSYS_RADICE dentro la MSYS vuota
echo     (navigatore e file liberi);
echo  3. clona da GitHub MSys_DEF_MSYS_PROJECT (script e master plan);
echo  4. clona da GitHub tutti gli altri repository e crea i livelli di cartelle;
echo  5. se tutto va bene: la nuova MSYS e' pronta;
echo     se qualcosa fallisce: la cartella nuova diventa MSYS_FALLITA_data-ora
echo     e tu rinomini MSYS2 di nuovo in MSYS (cioe' la situazione di prima).
echo.
echo NON TORNA DA GITHUB: database .mdb, archivi 06_SALVATAGGI, log.
echo Restano in MSYS2: li copi tu nella nuova MSYS.
echo.
echo CESTINO: MSYS2 NON viene cancellata in automatico. Quando sei sicuro
echo (dopo il collaudo M poi C e i salvataggi) la mandi tu nel cestino a mano.
echo ************************************************************
set "CONF="
set /p "CONF=Per continuare digita SI (altro = annulla): "
if /I not "%CONF%"=="SI" ( echo Annullato, nulla e' stato toccato. & pause & goto menu )
echo.
echo ULTIMA CONFERMA: la cartella %TGT% verra' riempita con il contenuto di GitHub.
set "CONF="
set /p "CONF=Digita di nuovo SI per procedere (altro = annulla): "
if /I not "%CONF%"=="SI" ( echo Annullato, nulla e' stato toccato. & pause & goto menu )
call :controlla_access
if errorlevel 1 ( pause & goto menu )
goto z_esegui

:z_blocca_dentro
cls
echo ************************************************************
echo ***   Z  BLOCCATA: il navigatore e' dentro la cartella MSYS
echo ************************************************************
echo Sposta MSYS_GESTIONE_ATTIVITA.bat fuori da MSYS, per esempio in
echo PROGETTI_MDB oppure in una cartella di prova (tmp), e lancia Z da li'.
echo Navigatore: %NAVDIR%
echo ************************************************************
pause
goto menu

:z_blocca_manca
cls
echo ************************************************************
echo ***   Z  BLOCCATA: manca la cartella MSYS vuota
echo ************************************************************
echo Prima fai a mano:
echo  1. rinomina la MSYS originale in MSYS2 (in C:\CASA\LINGUAGGI\ACCESS\PROGETTI_MDB);
echo  2. crea una cartella nuova e vuota chiamata MSYS nella stessa cartella;
echo  3. torna qui e lancia Z dal navigatore (fuori da MSYS).
echo Nulla e' stato toccato.
echo ************************************************************
pause
goto menu

:z_blocca_piena
cls
echo ************************************************************
echo ***   Z  BLOCCATA: la cartella MSYS non e' vuota
echo ************************************************************
echo %TGT%
echo contiene gia' dei file. Z non cancella e non sovrascrive nulla.
echo Per procedere: rinomina MSYS in MSYS2 (se non l'hai gia' fatto)
echo e crea una nuova cartella MSYS vuota, poi lancia Z di nuovo.
echo Nulla e' stato toccato.
echo ************************************************************
pause
goto menu

:z_esegui
set "STAMP="
for /f %%i in ('powershell -NoProfile -Command "Get-Date -Format yyyy_MM_dd_HHmmss"') do set "STAMP=%%i"
set "OLDNAME="
set "FALLITO=0"
echo Clono MSYS_RADICE da GitHub ...
git clone -q https://github.com/icivixwalter/MSYS_RADICE.git "%TGT%"
if errorlevel 1 set "FALLITO=1"
set "TDEF=%TGT%\00_PROGETTO_MASTER_PLAN\MSys_DEF_MSYS_PROJECT"
if "%FALLITO%"=="0" if not exist "%TDEF%\.git" git clone -q https://github.com/icivixwalter/MSys_DEF_MSYS_PROJECT.git "%TDEF%"
if "%FALLITO%"=="0" if not exist "%TDEF%\.git" set "FALLITO=1"
if "%FALLITO%"=="0" echo Ricostruisco livelli e repository da GitHub ...
if "%FALLITO%"=="0" powershell -NoProfile -ExecutionPolicy Bypass -File "%TDEF%\STRUMENTI\RICOSTRUISCI_LIVELLI.ps1"
if errorlevel 1 set "FALLITO=1"
set "HAVE_NEW="
if exist "%TGT%\" set "HAVE_NEW=1"
if "%FALLITO%"=="1" (
  echo.
  echo RICOSTRUZIONE NON RIUSCITA: la nuova cartella diventa MSYS_FALLITA_%STAMP%.
  set "ZTGT=%TGT%"
  powershell -NoProfile -Command "if (Test-Path $env:ZTGT) { Rename-Item -LiteralPath $env:ZTGT -NewName ('MSYS_FALLITA_'+$env:STAMP) }"
  echo Per tornare com'era rinomina MSYS2 di nuovo in MSYS (a mano).
  if defined HAVE_NEW echo MSYS_FALLITA_%STAMP% puoi cancellarla a mano.
  echo Dai messaggi sopra capisci dove si e' fermato.
  pause
  goto menu
)
echo.
echo MSYS NUOVA RICOSTRUITA DA GITHUB.
echo La cartella precedente e' in MSYS2 : e' il recupero.
echo Passi successivi:
echo  1. copia nella nuova MSYS i database .mdb e gli archivi 06_SALVATAGGI;
echo  2. fai il collaudo: M poi C;
echo  3. quando sei sicuro, manda MSYS2 nel cestino A MANO.
pause
goto menu

rem ============================ I ISTRUZIONI ===============================
:i_menu
cls
echo ************************************************************
echo ***   I  ISTRUZIONI D'USO - scegli il numero dell'attivita'
echo ************************************************************
echo 1    Apri il master plan generale                 (M - A)
echo 2    Rigenera master plan generale e menu         (M - R)
echo 3    Rigenera il master plan dei microprogetti    (M - M)
echo 4    Collaudo di tutti i database                 (M - C)
echo 5    Stato git                                    (G - T)
echo 6    Pull collettivo                              (G - P)
echo 7    Commit collettivo                            (G - C)
echo 8    Push collettivo                              (G - U)
echo 9    Manifesti hash                               (G - F)
echo 10   Salvataggi di tutti i progetti               (S - T)
echo 11   Salvataggi di un solo progetto               (S - U)
echo 12   Aggiorna i profili Windows Terminal          (R - A)
echo 13   Apri il profilo ACCESS MSYS                  (R - O)
echo 0    torna al menu principale                    
echo ************************************************************
set "IST="
set /p "IST=Attivita': "
if "%IST%"=="1" goto ist1
if "%IST%"=="2" goto ist2
if "%IST%"=="3" goto ist3
if "%IST%"=="4" goto ist4
if "%IST%"=="5" goto ist5
if "%IST%"=="6" goto ist6
if "%IST%"=="7" goto ist7
if "%IST%"=="8" goto ist8
if "%IST%"=="9" goto ist9
if "%IST%"=="10" goto ist10
if "%IST%"=="11" goto ist11
if "%IST%"=="12" goto ist12
if "%IST%"=="13" goto ist13
if "%IST%"=="0" goto menu
echo Scelta non valida.
pause
goto i_menu

:ist1
echo 1  APRI IL MASTER PLAN GENERALE
echo Apre MSYS_00_MASTER_PLAN.html cosi' com'e' gia' generato. Non rigenera niente.
echo Per consultare il progetto parti dalla guida MSYS_07 (menu a sinistra).
goto ist_fine
:ist2
echo 2  RIGENERA MASTER PLAN GENERALE E MENU
echo Esegue genera_master_plan.py (pagine HTML e inventario) e menu_msys.py
echo (menu MSYS_MENU.js), poi apre il master plan. Usala dopo modifiche ai .md del livello 0.
echo Non tocca i master plan dei microprogetti (per quelli usa la 3).
goto ist_fine
:ist3
echo 3  RIGENERA IL MASTER PLAN DEI MICROPROGETTI
echo Per ogni microprogetto con OBJECT e database aggiorna solo la sezione GENERATA
echo del suo master plan. Legge i database in sola lettura: Access puo' restare aperto.
echo Saltati i microprogetti senza database o senza i marcatori GENERATO.
goto ist_fine
:ist4
echo 4  COLLAUDO DI TUTTI I DATABASE
echo Richiede Access CHIUSO. Lancia il collaudo: compila i database su copie in TEMP,
echo controlla collegamenti rotti, Declare senza PtrSafe, riferimenti VBA mancanti.
echo SOLO A 64 BIT: i database con codice a 32 bit (Declare senza PtrSafe) sono
echo ESCLUSI dal collaudo e segnalati in una sezione a parte di MSYS_03_COLLAUDO.
echo Esito in MSYS_03_COLLAUDO. Va fatto prima del push (13 - 8).
goto ist_fine
:ist5
echo 5  STATO GIT (solo lettura)
echo Per ogni repository mostra branch, modifiche locali e commit avanti/indietro
echo rispetto a GitHub (dopo un fetch). Non cambia niente.
goto ist_fine
:ist6
echo 6  PULL COLLETTIVO (git pull --ff-only)
echo Aggiorna i repository da GitHub. Mai forzato: quelli non aggiornabili in modo
echo pulito sono elencati e si risolvono a mano. All'UFFICIO si usa questa.
goto ist_fine
:ist7
echo 7  COMMIT COLLETTIVO (solo locale)
echo Mostra i repository con modifiche locali, chiede un messaggio e la parola SI,
echo poi committa ciascuno. NON fa push: l'invio su GitHub e' la voce 8.
echo Il file .gitignore resta escluso secondo .git\info\exclude di ogni repository.
goto ist_fine
:ist8
echo 8  PUSH COLLETTIVO
echo Invia su GitHub solo i repository con commit pendenti e senza divergenza.
echo Chiede SI prima di inviare. I repository divergenti sono saltati.
echo Ordine consigliato a CASA: stato, collaudo (4), manifesti CASA (9), poi push (8).
goto ist_fine
:ist9
echo 9  MANIFESTI HASH
echo Chiede il luogo (CASA o UFFICIO) e genera il manifest SHA-256 del codice puro
echo (cartella OBJECT) di ogni microprogetto in 05_HASH. Serve al confronto (MSYS_00 #14).
goto ist_fine
:ist10
echo 10  SALVATAGGI DI TUTTI I PROGETTI
echo Richiede Access CHIUSO e la parola SI. Crea un archivio con data per ogni
echo microprogetto in 06_SALVATAGGI. Non cancella mai un archivio esistente.
echo Log: 20_LOG\SALVATAGGI_LOG.txt. Non va su GitHub.
goto ist_fine
:ist11
echo 11  SALVATAGGI DI UN SOLO PROGETTO
echo Come la 10, ma per un solo progetto, per esempio DF14.
goto ist_fine
:ist12
echo 12  AGGIORNA I PROFILI WINDOWS TERMINAL
echo Lancia 08_BAT\AGGIORNA_PROFILI_WT.bat: crea o aggiorna i profili ACCESS (cartella,
echo colore, comando Claude Code). Backup di settings.json prima di scrivere.
echo Se una cartella del profilo manca non scrive nulla. Dettagli: MSYS_08.
goto ist_fine
:ist13
echo 13  APRI IL PROFILO ACCESS MSYS
echo Apre una scheda di Windows Terminal nella cartella MSYS con Claude Code.
echo Richiede che il profilo sia gia' creato con la 12.
goto ist_fine

:ist_fine
echo.
pause
goto i_menu

rem ============================ FINE ======================================
:fine
call :LOGNAV "USCITA" "navigatore N02 chiuso"
endlocal
exit /b 0

rem ---- sottoprogramma: una riga nel registro del livello 20 (20_LOG), testo fisso o da comando del file ----
:LOGNAV
if not exist "%LOGDIR%\" mkdir "%LOGDIR%"
>>"%LOGNAV%" echo %DATE% %TIME:~0,8% - N02 - %~1 - %~2
goto :eof

rem ---- sottoprogramma: voce del menu principale nel registro (lettera e nome fissi) ----
:LOGVOCE
call :LOGNAV "VOCE" "%~1 %~2"
goto :eof

rem ---- sottoprogramma: esce con errorlevel 1 se MSACCESS e' aperto ----
:controlla_access
tasklist /FI "IMAGENAME eq MSACCESS.EXE" 2>nul | find /I "MSACCESS.EXE" >nul
if errorlevel 1 exit /b 0
echo NON ESEGUITO: Access e' aperto. Chiudilo prima di continuare.
exit /b 1
