@echo off
REM Repara la conexion con GitHub cuando aparece "fatal: not a git repository" u otro error de Git
REM (suele pasar despues de un corte de luz). No toca datos\ (tu sesion de Facebook).
cd /d "%~dp0"
set REPO=https://github.com/GermanValoy/AgentePublicitarioFacebook.git
set RAMA=claude/cool-einstein-1k9uxt

where git >nul 2>nul || (echo Primero instala Git desde https://git-scm.com/download/win & pause & exit /b 1)
if not exist .git (echo Esta carpeta no esta conectada: ejecuta conectar_github.bat & pause & exit /b 1)

echo Deteniendo el agente si esta en marcha...
echo.> datos\DETENER 2>nul
timeout /t 5 /nobreak >nul

echo Paso 1: reparando el archivo HEAD de Git...
del /f /q .git\index.lock 2>nul
del /f /q .git\ORIG_HEAD 2>nul
echo ref: refs/heads/%RAMA%> .git\HEAD
git status >nul && git fetch -q origin %RAMA% && git reset -q --hard origin/%RAMA% && goto listo

echo Paso 2: Git sigue danado. Se vuelve a descargar todo desde GitHub...
xcopy /E /I /Y /Q publicaciones respaldo\publicaciones >nul
xcopy /E /I /Y /Q config respaldo\config >nul
if exist .git-danado (attrib -h -s .git-danado & rmdir /s /q .git-danado)
REM .git es una carpeta oculta y REN no encuentra carpetas ocultas: primero se le quita el atributo.
attrib -h -s -r .git
ren .git .git-danado || (echo No se pudo renombrar .git. Cerra las ventanas del agente y volve a intentar. & pause & exit /b 1)
git init -q
git remote add origin %REPO%
git fetch -q origin %RAMA% || (echo No se pudo descargar. Revisa tu internet. & pause & exit /b 1)
git checkout -q -f -B %RAMA% origin/%RAMA% || (echo Error al preparar los archivos. & pause & exit /b 1)
git branch -q --set-upstream-to=origin/%RAMA%

:listo
del /f /q datos\DETENER 2>nul
echo.
echo Listo: la carpeta quedo conectada con GitHub y con el calendario nuevo.
echo Ahora ejecuta iniciar_en_segundo_plano.bat
pause
