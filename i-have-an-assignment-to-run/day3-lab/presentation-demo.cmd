@echo off
setlocal
cd /d "%~dp0"

if "%~1"=="" goto usage
if /i "%~1"=="check" goto check
if /i "%~1"=="setup" goto setup
if /i "%~1"=="git" goto git
if /i "%~1"=="rmi" goto rmi
if /i "%~1"=="grpc" goto grpc
if /i "%~1"=="matching" goto matching
if /i "%~1"=="all" goto all

echo Unknown presentation demo: %~1
goto usage

:check
echo === Git ===
git --version || exit /b 1
echo === Java ===
java -version || exit /b 1
javac -version || exit /b 1
echo === Python ===
python --version || exit /b 1
python -m pip --version || exit /b 1
echo === PowerShell ===
pwsh -NoLogo -NoProfile -Command "$PSVersionTable.PSVersion.ToString()" || exit /b 1
exit /b 0

:setup
call setup.cmd
exit /b %ERRORLEVEL%

:git
call git-workflow-demo\run-git-workflow-demo.cmd
exit /b %ERRORLEVEL%

:rmi
call java-rmi\run-rmi.cmd
exit /b %ERRORLEVEL%

:grpc
call grpc\run-grpc.cmd
exit /b %ERRORLEVEL%

:matching
call matching-service\run-matching-demo.cmd
exit /b %ERRORLEVEL%

:all
call verify-all.cmd
exit /b %ERRORLEVEL%

:usage
echo Usage: presentation-demo.cmd ^<check^|setup^|git^|rmi^|grpc^|matching^|all^>
exit /b 2
