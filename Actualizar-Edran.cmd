@echo off
setlocal
cd /d "%~dp0"
echo Cierra Godot y cualquier partida de Edran antes de actualizar.
pause
where git >nul 2>&1
if errorlevel 1 (
  echo Git no esta en PATH. Usa GitHub Desktop: Fetch origin, luego Pull origin.
  goto :end
)
git rev-parse --is-inside-work-tree >nul 2>&1
if errorlevel 1 goto :fail
set "BRANCH="
for /f "delims=" %%B in ('git branch --show-current') do set "BRANCH=%%B"
if not "%BRANCH%"=="test/edran-pc" (
  echo Rama inesperada. Actualiza solo la rama test/edran-pc desde GitHub Desktop.
  goto :end
)
git status --porcelain >nul
if errorlevel 1 goto :fail
for /f "delims=" %%S in ('git status --porcelain') do (
  echo Hay cambios locales. No se modificara ni se borrara nada.
  echo Revisa los cambios en GitHub Desktop antes de actualizar.
  goto :end
)
git pull --ff-only origin test/edran-pc
if errorlevel 1 goto :fail
echo.
echo Actualizacion descargada. Abre el mismo proyecto en Godot y pulsa F5.
goto :end
:fail
echo.
echo No se pudo actualizar. No se hizo reset ni se forzaron cambios.
echo Revisa el mensaje de Git o usa GitHub Desktop.
:end
pause
endlocal
