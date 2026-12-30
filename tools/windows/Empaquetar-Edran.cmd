@echo off
setlocal
if "%~1"=="" (
  echo Arrastra el Edran.exe recien exportado sobre este archivo.
  pause
  exit /b 1
)
where py >nul 2>nul
if errorlevel 1 (
  python "%~dp0empaquetar.py" "%~f1"
) else (
  py -3 "%~dp0empaquetar.py" "%~f1"
)
if errorlevel 1 echo No se genero un paquete usable. Revisa el mensaje anterior.
pause
