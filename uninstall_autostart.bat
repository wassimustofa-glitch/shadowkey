@echo off
setlocal

set "TASK_NAME=ShadowKey_Aurora"
set "VBS=%~dp0run_aurora_hidden.vbs"

echo ============================================================
echo   ShadowKey - Auto-Start Uninstaller
echo ============================================================
echo.

rem Remove scheduled task
schtasks /Delete /TN "%TASK_NAME%" /F >nul 2>&1
if %ERRORLEVEL% EQU 0 (
  echo   [OK] Scheduled task removed.
) else (
  echo   [i]  No scheduled task found.
)

rem Remove launcher VBS
if exist "%VBS%" (
  del "%VBS%"
  echo   [OK] Hidden launcher removed.
)

rem Kill any running aurora (pythonw + port 8765)
for /f "tokens=5" %%P in ('netstat -ano ^| findstr /r /c:":8765 .*LISTENING"') do (
  echo   [..] Killing running agent PID %%P
  taskkill /F /PID %%P >nul 2>&1
)

echo.
echo   Done. Aurora will no longer auto-start.
echo.
pause
