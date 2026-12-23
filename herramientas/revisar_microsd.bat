@echo off
setlocal
title Revisar microSD de la Thor
rem Uso: revisar_microsd.bat [etiqueta]   (por defecto THOR)
set "ETIQUETA=%~1"
if not defined ETIQUETA set "ETIQUETA=THOR"
net session >nul 2>&1
if errorlevel 1 (
  powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -ArgumentList '%ETIQUETA%' -Verb RunAs"
  exit /b
)
set "U="
for /f %%L in ('powershell -NoProfile -Command "$v=@(Get-Volume | Where-Object {$_.FileSystemLabel -eq $env:ETIQUETA -and $_.FileSystem -eq 'exFAT' -and $_.DriveLetter}); if($v.Count -eq 1){$v[0].DriveLetter}"') do set "U=%%L"
if not defined U (
  echo No encuentro una unica tarjeta exFAT llamada %ETIQUETA%.
  pause
  exit /b 1
)
echo microSD encontrada en %U%:
chkdsk %U%: /f
echo.
echo Terminado. Expulsa la tarjeta desde Windows antes de sacarla.
pause
