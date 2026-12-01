@echo off
chcp 65001 >nul
cd /d "%~dp0"

set "INSTALOU_FERRAMENTA=0"

echo [0/3] Verificando dependencias do ambiente...

:: 1. Verificar Python
python --version >nul 2>&1
if errorlevel 1 (
    echo [AVISO] Python nao encontrado. Instalando via winget...
    winget install -e --id Python.Python.3.13 --accept-package-agreements --accept-source-agreements
    if errorlevel 1 goto :erro_winget
    set "INSTALOU_FERRAMENTA=1"
)

:: 2. Verificar CMake
cmake --version >nul 2>&1
if errorlevel 1 (
    echo [AVISO] CMake nao encontrado. Instalando via winget...
    winget install -e --id Kitware.CMake --accept-package-agreements --accept-source-agreements
    if errorlevel 1 goto :erro_winget
    set "INSTALOU_FERRAMENTA=1"
)

:: 3. Verificar compilador C++ (MinGW g++)
g++ --version >nul 2>&1
if errorlevel 1 (
    echo [AVISO] Compilador C++ ^(MinGW^) nao encontrado. Instalando via winget...
    winget install -e --id BrechtSanders.WinLibs.POSIX.UCRT --accept-package-agreements --accept-source-agreements
    if errorlevel 1 goto :erro_winget
    set "INSTALOU_FERRAMENTA=1"
)

if "%INSTALOU_FERRAMENTA%"=="1" (
    echo.
    echo =====================================================================
    echo Ferramentas instaladas com sucesso!
    echo Feche esta janela e execute o run.bat novamente para atualizar o PATH.
    echo =====================================================================
    pause
    exit /b 0
)

:: 4. Verificar NumPy
python -c "import numpy" >nul 2>&1
if errorlevel 1 (
    echo [AVISO] Biblioteca NumPy nao encontrada. Instalando via pip...
    python -m pip install numpy
    if errorlevel 1 goto :erro
)

:: Mapear pasta atual para uma unidade virtual sem acentos/espacos (evita bug do MinGW)
set "PROJETO_DIR=%~dp0"
if "%PROJETO_DIR:~-1%"=="\" set "PROJETO_DIR=%PROJETO_DIR:~0,-1%"
set "DRIVE_TEMP="

for %%D in (Z Y X W V U T S R Q P O N M L K J I H G F E D) do (
    if not exist "%%D:\" (
        subst %%D: "%PROJETO_DIR%" >nul 2>&1
        if not errorlevel 1 (
            set "DRIVE_TEMP=%%D:"
            goto :drive_pronto
        )
    )
)

:drive_pronto
if defined DRIVE_TEMP pushd "%DRIVE_TEMP%\"

echo.
echo [1/3] Gerando sinal em Python...
python python\generate_signal.py
if errorlevel 1 goto :erro

echo.
echo [2/3] Compilando C++...
:: Se existir um build antigo de outro caminho (ex: com acentos), limpa antes de configurar
if exist "build\CMakeCache.txt" (
    if defined DRIVE_TEMP (
        findstr /C:"%DRIVE_TEMP%" "build\CMakeCache.txt" >nul 2>&1
        if errorlevel 1 rmdir /s /q build
    )
)

if not exist "build\CMakeCache.txt" (
    cmake -S . -B build -G "MinGW Makefiles"
    if errorlevel 1 goto :erro
)
cmake --build build
if errorlevel 1 goto :erro

echo.
echo [3/3] Executando analise em C++...
.\build\vibration_analysis.exe
if errorlevel 1 goto :erro

call :limpar_drive
echo.
echo Concluido com sucesso!
pause
exit /b 0

:erro_winget
echo.
echo [ERRO] Nao foi possivel instalar automaticamente via winget.
echo Instale manualmente: Python 3, CMake e MinGW ^(g++^) e adicione-os ao PATH.
pause
exit /b 1

:erro
call :limpar_drive
echo.
echo Ocorreu um erro durante a execucao.
pause
exit /b 1

:limpar_drive
if defined DRIVE_TEMP (
    popd
    subst %DRIVE_TEMP% /D >nul 2>&1
    set "DRIVE_TEMP="
)
exit /b 0
