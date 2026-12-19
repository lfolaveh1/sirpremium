@echo off
setlocal
cd /d "%~dp0"
title Cambiar rol
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0menu.ps1" %*
echo.
pause
endlocal