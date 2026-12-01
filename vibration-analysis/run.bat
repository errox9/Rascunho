@echo off
chcp 65001 >nul
cd /d "%~dp0"

set "INSTALOU_FERRAMENTA=0"

echo [0/3] Verificando dependencias do ambiente...

:: 1. Verificar Python (usa --version para evitar o atalho falso da Microsoft Store)
python --version >nul 2>&1
if errorlevel 1 (
    echo [AVISO] Python nao encontrado. Tentando instalar via winget...
    winget install -e --id Python.Python.3.13 --accept-package-agreements --accept-source-agreements
    if errorlevel 1 goto :erro_winget
    set "INSTALOU_FERRAMENTA=1"
)

:: 2. Verificar CMake
cmake --version >nul 2>&1
if errorlevel 1 (
    echo [AVISO] CMake nao encontrado. Tentando instalar via winget...
    winget install -e --id Kitware.CMake --accept-package-agreements --accept-source-agreements
    if errorlevel 1 goto :erro_winget
    set "INSTALOU_FERRAMENTA=1"
)

:: 3. Verificar compilador C++ (MinGW g++)
g++ --version >nul 2>&1
if errorlevel 1 (
    echo [AVISO] Compilador C++ ^(MinGW^) nao encontrado. Tentando instalar via winget...
    winget install -e --id BrechtSanders.WinLibs.POSIX.UCRT --accept-package-agreements --accept-source-agreements
    if errorlevel 1 goto :erro_winget
    set "INSTALOU_FERRAMENTA=1"
)

:: Se alguma ferramenta de sistema foi instalada agora, exige reabrir o script para atualizar o PATH
if "%INSTALOU_FERRAMENTA%"=="1" (
    echo.
    echo =====================================================================
    echo Ferramentas instaladas com sucesso!
    echo Feche esta janela e execute o run.bat novamente para atualizar o PATH.
    echo =====================================================================
    pause
    exit /b 0
)

:: 4. Verificar NumPy (instala via pip e segue direto na mesma execucao)
python -c "import numpy" >nul 2>&1
if errorlevel 1 (
    echo [AVISO] Biblioteca NumPy nao encontrada. Instalando via pip...
    python -m pip install numpy
    if errorlevel 1 goto :erro
)

echo.
echo [1/3] Gerando sinal em Python...
python python\generate_signal.py
if errorlevel 1 goto :erro

echo.
echo [2/3] Compilando C++...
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
echo.
echo Ocorreu um erro durante a execucao.
pause
exit /b 1
