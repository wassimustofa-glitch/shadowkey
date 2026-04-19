@echo off
title aurora agent
cd /d "%~dp0"
echo Installing / checking dependencies...
py -3.14 -m pip install --user --quiet pynput websockets pygetwindow
echo.
py -3.14 aurora.py
pause
