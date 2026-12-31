@echo off
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0actualizar.ps1"
if errorlevel 1 (
echo No se pudo renovar la edicion. Se conserva la anterior.
) else (
start "" "%~dp0index.html"
)
pause
