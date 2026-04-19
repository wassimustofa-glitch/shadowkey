@echo off
setlocal EnableDelayedExpansion

set "TASK_NAME=ShadowKey_Aurora"
set "SCRIPT=%~dp0aurora.py"
set "VBS=%~dp0run_aurora_hidden.vbs"

echo ============================================================
echo   ShadowKey - Auto-Start Installer
echo ============================================================
echo.
echo   Script folder : %~dp0
echo   aurora.py     : %SCRIPT%
echo   Task name     : %TASK_NAME%
echo.

rem --- sanity checks ---
if not exist "%SCRIPT%" (
  echo   [FAIL] aurora.py not found next to this .bat
  pause & exit /b 1
)

set "PYW="
for /f "delims=" %%F in ('where pythonw.exe 2^>nul') do (
  if not defined PYW set "PYW=%%F"
)
if not defined PYW (
  if exist "C:\Python314\pythonw.exe" (
    set "PYW=C:\Python314\pythonw.exe"
  ) else if exist "C:\Windows\pyw.exe" (
    set "PYW=C:\Windows\pyw.exe"
  ) else (
    echo   [FAIL] Could not locate pythonw.exe
    pause & exit /b 1
  )
)
echo   pythonw.exe   : !PYW!
echo.

rem --- Create the hidden-launch VBS ---
rem We want one VBS line like:
rem   s.Run """C:\Python314\pythonw.exe"" ""C:\...\aurora.py""", 0, False
rem In batch, `"""` echoes as `"""`, and VBS reads `""` as an escaped quote.
> "%VBS%" echo Set s = CreateObject("Wscript.Shell")
>>"%VBS%" echo s.CurrentDirectory = "%~dp0"
>>"%VBS%" echo s.Run """!PYW!"" ""%SCRIPT%""", 0, False

echo   Generated launcher :
type "%VBS%"
echo.

rem --- Delete any old task first (ignore errors) ---
schtasks /Delete /TN "%TASK_NAME%" /F >nul 2>&1

rem --- Register new scheduled task (ONLOGON, current user, highest available) ---
schtasks /Create /SC ONLOGON /TN "%TASK_NAME%" /TR "wscript.exe \"%VBS%\"" /RL LIMITED /F
set "RC=%ERRORLEVEL%"

echo.
if "%RC%"=="0" (
  echo   [OK] Scheduled task registered. Will auto-start at every logon.
) else (
  echo   [FAIL] schtasks returned %RC%. Try running this .bat as Administrator.
)

rem --- Start it now in background ---
echo.
echo   Starting aurora in the background now...
start "" /b wscript.exe "%VBS%"
timeout /t 2 /nobreak >nul

rem --- Verify it's listening on 8765 ---
netstat -ano | findstr /r /c:":8765 .*LISTENING" >nul
if %ERRORLEVEL% EQU 0 (
  echo   [OK] Agent is now listening on 127.0.0.1:8765
) else (
  echo   [WARN] Nothing listening on 8765 yet. Check Task Manager for pythonw.exe
  echo          or open a terminal here and run:  pyw aurora.py
)

echo.
echo   Done. Reload the dashboard; the LIVE pill should turn green.
echo   To remove auto-start later, run uninstall_autostart.bat
echo.
pause
