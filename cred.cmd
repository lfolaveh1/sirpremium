@echo off
cd /d "%~dp0"
set /p M=Correo: 
set /p P=Clave: 
> cred.txt echo %M%
>> cred.txt echo %P%
echo.
echo Guardado en cred.txt
pause