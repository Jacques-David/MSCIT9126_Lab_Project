@echo off
setlocal
cd /d "%~dp0"
where git >nul 2>&1 || (echo Git is missing.& exit /b 1)
where java >nul 2>&1 || (echo Java JDK 17 is missing.& exit /b 1)
where javac >nul 2>&1 || (echo Java compiler is missing.& exit /b 1)
where python >nul 2>&1 || (echo Python is missing.& exit /b 1)
set "PYTHON="
if exist ".venv\Scripts\python.exe" (
  ".venv\Scripts\python.exe" -c "import grpc, grpc_tools" >nul 2>&1 && set "PYTHON=.venv\Scripts\python.exe"
)
if not defined PYTHON if exist "..\.venv\Scripts\python.exe" (
  "..\.venv\Scripts\python.exe" -c "import grpc, grpc_tools" >nul 2>&1 && set "PYTHON=..\.venv\Scripts\python.exe"
)
if not defined PYTHON (
  python -m venv .venv || exit /b 1
  set "PYTHON=.venv\Scripts\python.exe"
)
"%PYTHON%" -c "import grpc, grpc_tools" >nul 2>&1 || "%PYTHON%" -m pip install -r requirements.txt || exit /b 1
endlocal
