@echo off
cd /d "%~dp0"
echo Closing old processes on ports 4000, 5174, 5175...
call :kill_port 4000
call :kill_port 5174
call :kill_port 5175
echo Starting CONFERENCE BOOKING...
npm start
pause
goto :eof

:kill_port
set "PORT=%~1"
for /f "tokens=5" %%a in ('netstat -ano ^| findstr /r /c:":%PORT% .*LISTENING"') do (
  echo Port %PORT% is busy. Stopping PID %%a...
  taskkill /PID %%a /T /F >nul 2>&1
)
exit /b
