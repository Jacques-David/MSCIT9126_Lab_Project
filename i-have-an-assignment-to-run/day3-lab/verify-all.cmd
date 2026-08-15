@echo off
setlocal
cd /d "%~dp0"
call setup.cmd || exit /b 1
echo.
echo === Java RMI ===
call java-rmi\run-rmi.cmd || exit /b 1
echo.
echo === gRPC Calculator ===
call grpc\run-grpc.cmd || exit /b 1
echo.
echo === Ride Matching Service ===
call matching-service\run-matching-demo.cmd || exit /b 1
echo.
echo === Git Workflow ===
call git-workflow-demo\run-git-workflow-demo.cmd || exit /b 1
echo.
echo All executable labs passed.
endlocal
