@echo off
setlocal EnableDelayedExpansion
rem ==========================================================================
rem  build_exe.bat - crea el .exe de Torrente On-Line Server Manager con PyInstaller
rem  Resultado: dist\Torrente_On-Line_Server_Manager_<version>.exe  (un solo archivo)
rem  Version: se lee de APP_VERSION en tol_server_manager.py
rem  Icono:   el primer .ico de la carpeta "icon"
rem ==========================================================================
cd /d "%~dp0"

rem --- buscar un Python 3.10 - 3.13 (en ese orden de preferencia)
set PY=
for %%V in (3.13 3.12 3.11 3.10) do (
    if not defined PY (
        py -%%V -c "import sys" >nul 2>&1 && set "PY=py -%%V"
    )
)
if not defined PY (
    for %%C in (python3 python) do (
        if not defined PY (
            %%C -c "import sys; sys.exit(0 if (3,10) <= sys.version_info[:2] <= (3,13) else 1)" >nul 2>&1 && set "PY=%%C"
        )
    )
)
if not defined PY (
    echo.
    echo No se encontro Python 3.10 a 3.13.
    echo Instala Python 3.12 desde https://www.python.org/downloads/ ^(marca "Add python.exe to PATH"^)
    pause
    exit /b 1
)
echo Usando Python: %PY%
%PY% --version

rem --- tkinter es obligatorio (viene con el instalador oficial de Python)
%PY% -c "import tkinter" >nul 2>&1
if errorlevel 1 (
    echo.
    echo Este Python no tiene tkinter. Reinstala Python marcando "tcl/tk and IDLE".
    pause
    exit /b 1
)

rem --- version (APP_VERSION = "v1.03" en tol_server_manager.py)
set VER=
for /f "usebackq delims=" %%A in (`%PY% -c "import re;print(re.search(r'^APP_VERSION\s*=\s*[\x22\x27]([^\x22\x27]+)', open('tol_server_manager.py',encoding='utf-8').read(), re.M).group(1))"`) do set "VER=%%A"
if not defined VER (
    echo No pude leer APP_VERSION de tol_server_manager.py
    pause
    exit /b 1
)
set "NAME=Torrente_On-Line_Server_Manager_%VER%"
echo Version: %VER%

rem --- PyInstaller
%PY% -m pip install --upgrade pyinstaller
if errorlevel 1 (
    echo.
    echo pip fallo ^(ver el mensaje de arriba^). Hace falta pyinstaller para crear el .exe.
    pause
    exit /b 1
)

rem --- icono
set ICON_ARG=
set DATA_ARG=
for %%F in (icon\*.ico) do (
    if not defined ICON_ARG (
        set "ICON_ARG=--icon "%%~fF""
        echo Icono: %%~nxF
    )
)
if exist icon\ set "DATA_ARG=--add-data "icon;icon""
if not defined ICON_ARG echo Sin icono: pone un .ico en la carpeta icon para usarlo.

rem --- compilar
if exist build rmdir /s /q build
%PY% -m PyInstaller --noconfirm --clean --onefile --windowed --name "%NAME%" ^
    !ICON_ARG! !DATA_ARG! ^
    tol_server_manager.py
if errorlevel 1 (
    echo.
    echo PyInstaller fallo ^(ver el mensaje de arriba^).
    pause
    exit /b 1
)
if exist build rmdir /s /q build
if exist "%NAME%.spec" del "%NAME%.spec"

echo.
echo Listo: dist\%NAME%.exe
echo Copialo a la carpeta que quieras; tol_manager.json y log.txt se guardan junto al .exe.
pause
