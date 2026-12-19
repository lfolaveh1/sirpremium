@echo off
set CANT=
set /p CANT=Valor a enviar [50000]: 
if not defined CANT set CANT=50000
powershell -ExecutionPolicy Bypass -File "%~dp0gen.ps1" -Cantidad %CANT%