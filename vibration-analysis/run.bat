@echo off
chcp 65001 >nul
cd /d "%~dp0"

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

:erro
echo.
echo Ocorreu um erro durante a execucao.
pause
exit /b 1