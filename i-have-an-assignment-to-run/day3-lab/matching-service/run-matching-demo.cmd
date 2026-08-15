@echo off
setlocal
cd /d "%~dp0"
set "PYTHON="
if exist "%~dp0..\.venv\Scripts\python.exe" (
  "%~dp0..\.venv\Scripts\python.exe" -c "import grpc, grpc_tools" >nul 2>&1 && set "PYTHON=%~dp0..\.venv\Scripts\python.exe"
)
if not defined PYTHON if exist "%~dp0..\..\.venv\Scripts\python.exe" (
  "%~dp0..\..\.venv\Scripts\python.exe" -c "import grpc, grpc_tools" >nul 2>&1 && set "PYTHON=%~dp0..\..\.venv\Scripts\python.exe"
)
if not defined PYTHON (
  echo Python virtual environment not found. Run setup.cmd from the repository root.
  exit /b 1
)
"%PYTHON%" -m grpc_tools.protoc -I. --python_out=. --grpc_python_out=. matching.proto || exit /b 1
"%PYTHON%" integration_test.py
endlocal
