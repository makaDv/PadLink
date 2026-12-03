@echo off
rem Avvia PadLink da sorgente: prepara l'ambiente Python e il client web se mancano,
rem poi apre il programma PC (icona nell'area di notifica + finestra di associazione).
setlocal
cd /d "%~dp0"
title PadLink - Avvio

set "VENV=server\.venv"
set "PY=%VENV%\Scripts\python.exe"
set "PYW=%VENV%\Scripts\pythonw.exe"

rem ---- 1. Ambiente Python ----------------------------------------------------------
if not exist "%PY%" (
    echo [1/3] Creo l'ambiente Python in %VENV% ...
    where py >nul 2>nul
    if not errorlevel 1 (
        py -3 -m venv "%VENV%"
    ) else (
        python -m venv "%VENV%"
    )
    if not exist "%PY%" (
        echo ERRORE: Python 3 non trovato. Installalo da https://www.python.org e riprova.
        goto :fail
    )
    set "NEED_DEPS=1"
)
if not exist "%VENV%\.deps-ok" set "NEED_DEPS=1"
if defined NEED_DEPS (
    echo [1/3] Installo le dipendenze Python ...
    "%PY%" -m pip install --disable-pip-version-check -q -r server\requirements.txt -r server\requirements-desktop.txt
    if errorlevel 1 (
        echo ERRORE: installazione delle dipendenze Python non riuscita.
        goto :fail
    )
    type nul > "%VENV%\.deps-ok"
) else (
    echo [1/3] Ambiente Python pronto.
)

rem ---- 2. Client web (servito dal PC durante l'associazione) ----------------------
if not exist "client\dist\index.html" (
    echo [2/3] Compilo il client web ...
    where npm >nul 2>nul
    if errorlevel 1 (
        echo ERRORE: Node.js/npm non trovato. Installalo da https://nodejs.org e riprova.
        goto :fail
    )
    pushd client
    if not exist "node_modules" call npm install --no-audit --no-fund
    call npm run build
    popd
    if not exist "client\dist\index.html" (
        echo ERRORE: compilazione del client web non riuscita.
        goto :fail
    )
) else (
    echo [2/3] Client web pronto.
)

rem ---- 3. Avvio del programma PC ----------------------------------------------------
echo [3/3] Avvio PadLink ...
set "PYTHONPATH=%~dp0server"
if exist "%PYW%" (
    start "" "%PYW%" -m padlink desktop
) else (
    start "" "%PY%" -m padlink desktop
)
echo PadLink avviato: cerca l'icona vicino all'orologio. Per chiuderlo usa CHIUDI_PROGETTO.bat
timeout /t 4 >nul 2>&1
exit /b 0

:fail
echo.
pause
exit /b 1
