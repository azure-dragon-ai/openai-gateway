@echo off
setlocal EnableDelayedExpansion
cd /d "%~dp0"

rem ============================================================
rem  openai-gateway - non-interactive launcher for boot startup.
rem  Differences from start.bat:
rem    * never prompts (start.bat does `set /p` when the port is busy)
rem    * appends output to autostart.log for post-mortem debugging
rem  Port is hard-coded to 8800 to match config.yaml server.port.
rem ============================================================
set "PORT=8800"
set "PY="

rem --- pick the first interpreter that already has all dependencies ---
call :probe "%USERPROFILE%\miniconda3\python.exe"
if defined PY goto :ready
call :probe ".venv\Scripts\python.exe"
if defined PY goto :ready
call :probe "%USERPROFILE%\anaconda3\python.exe"
if defined PY goto :ready
call :probe "%USERPROFILE%\miniforge3\python.exe"
if defined PY goto :ready
call :probe "C:\ProgramData\miniconda3\python.exe"
if defined PY goto :ready
call :probe "C:\ProgramData\anaconda3\python.exe"
if defined PY goto :ready
if defined PYTHON_EXE call :probe "%PYTHON_EXE%"
if defined PY goto :ready

echo [%DATE% %TIME%] no interpreter with deps found >> autostart.log
goto :eof

:ready
rem --- skip silently if the port is already listening ---
netstat -ano | findstr /C:":%PORT% " | findstr /I LISTENING >nul
if not errorlevel 1 (
    echo [%DATE% %TIME%] port %PORT% already in use, skip >> autostart.log
    goto :eof
)

echo [%DATE% %TIME%] starting with !PY! on port %PORT% >> autostart.log
"!PY!" main.py --config config.yaml --port %PORT% >> autostart.log 2>&1
echo [%DATE% %TIME%] gateway exited with code %errorlevel% >> autostart.log
goto :eof

:probe
if "%~1"=="" exit /b 1
if not exist "%~1" exit /b 1
"%~1" -c "import fastapi, uvicorn, httpx, yaml" >nul 2>&1
if errorlevel 1 exit /b 1
set "PY=%~1"
exit /b 0
