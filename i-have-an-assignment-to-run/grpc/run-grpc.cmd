@echo off
setlocal
cd /d "%~dp0"
set "PYTHON=%~dp0..\.venv\Scripts\python.exe"
if not exist "%PYTHON%" (
  echo Python virtual environment not found.
  exit /b 1
)
"%PYTHON%" -m grpc_tools.protoc -I. --python_out=. --grpc_python_out=. calc.proto || exit /b 1
"%PYTHON%" integration_test.py
endlocal
