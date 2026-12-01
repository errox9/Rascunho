@echo off
chcp 65001 >nul
cd /d "%~dp0"

echo =====================================================================
echo Limpando ambiente de desenvolvimento instalado para o teste...
echo =====================================================================
echo.

:: 1. Remover biblioteca NumPy antes de remover o Python
python --version >nul 2>&1
if not errorlevel 1 (
    echo [1/5] Removendo biblioteca NumPy...
    python -m pip uninstall -y numpy >nul 2>&1
) else (
    echo [1/5] Python nao encontrado, pulando remocao do NumPy.
)

:: 2. Desinstalar MinGW (WinLibs)
echo [2/5] Desinstalando compilador C++ ^(MinGW^)...
winget uninstall -e --id BrechtSanders.WinLibs.POSIX.UCRT --accept-source-agreements >nul 2>&1

:: 3. Desinstalar CMake
echo [3/5] Desinstalando CMake...
winget uninstall -e --id Kitware.CMake --accept-source-agreements >nul 2>&1

:: 4. Desinstalar Python 3.13
echo [4/5] Desinstalando Python 3.13...
winget uninstall -e --id Python.Python.3.13 --accept-source-agreements >nul 2>&1

:: 5. Limpar arquivos gerados localmente na pasta do teste
echo [5/5] Removendo pastas temporarias ^(build e data^)...
if exist "build" rmdir /s /q build
if exist "data" rmdir /s /q data

echo.
echo =====================================================================
echo Desinstalacao concluida! O computador esta limpo novamente.
echo =====================================================================
pause
exit /b 0