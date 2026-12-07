@echo off
setlocal
cd /d "%~dp0"
title ECORESCUE - Estacion operativa
if not exist "%~dp0ECORESCUE-Windows.ps1" (
  echo Falta el asistente. Extraiga todo el ZIP antes de ejecutar.
  pause
  exit /b 1
)
powershell.exe -NoLogo -NoProfile -ExecutionPolicy RemoteSigned -File "%~dp0ECORESCUE-Windows.ps1"
if errorlevel 1 (
  echo.
  echo No se pudo completar el inicio. Revise los mensajes anteriores.
  echo Si Windows bloqueo el archivo descargado, revise su contenido y propiedades.
  pause
)
