@echo off
rem Chiude PadLink: termina il programma PC e il server (da sorgente o installato).
rem Chiudere il processo chiude subito ogni connessione dei telefoni ancora collegati;
rem le associazioni restano valide per la prossima volta.
setlocal
cd /d "%~dp0"
title PadLink - Chiusura

echo Chiudo PadLink e disconnetto i telefoni collegati ...
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$p = Get-CimInstance Win32_Process | Where-Object { $_.Name -eq 'PadLink.exe' -or ($_.Name -match '^pythonw?\.exe$' -and $_.CommandLine -match '-m\s+padlink') };" ^
  "if (-not $p) { Write-Host 'PadLink non era in esecuzione.'; exit 0 };" ^
  "$p | ForEach-Object { Write-Host ('  termino PID ' + $_.ProcessId + ' (' + $_.Name + ')'); Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue };" ^
  "Start-Sleep -Milliseconds 800;" ^
  "$left = Get-NetTCPConnection -LocalPort 8443 -ErrorAction SilentlyContinue | Where-Object { $_.State -ne 'TimeWait' };" ^
  "if ($left) { Write-Host 'ATTENZIONE: la porta 8443 risulta ancora in uso.'; exit 1 } else { Write-Host 'Fatto: nessuna connessione attiva sulla porta 8443.' }"
set "RC=%errorlevel%"

rem Chiude anche un'eventuale finestra di associazione rimasta aperta (PIN/QR non piu' validi).
if exist "server\.venv\Scripts\python.exe" (
    set "PYTHONPATH=%~dp0server"
    "server\.venv\Scripts\python.exe" -c "from padlink.config import Settings; Settings().pairing_file.unlink(missing_ok=True)" 2>nul
)

if not "%RC%"=="0" pause
timeout /t 3 >nul 2>&1
exit /b %RC%
