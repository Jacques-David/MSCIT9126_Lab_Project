@echo off
setlocal
cd /d "%~dp0"
where javac >nul 2>&1 || (echo JDK not found. Install JDK 17, then reopen CMD.& exit /b 1)
javac Calc.java CalcImpl.java CalcServer.java CalcClient.java || exit /b 1
start "RMI Calculator Server" /b java CalcServer
timeout /t 2 /nobreak >nul
java CalcClient
taskkill /fi "WINDOWTITLE eq RMI Calculator Server" /f >nul 2>&1
endlocal
