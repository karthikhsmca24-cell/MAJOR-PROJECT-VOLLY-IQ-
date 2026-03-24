@echo off
REM VolleyIQ v2 — Start All Services
REM Opens backend and frontend in separate Command Prompt windows

echo  Launching VolleyIQ v2...
echo.

REM Start backend in new window
start "VolleyIQ Backend :8000" cmd /k "cd /d %~dp0 && call start_backend.bat"

REM Wait 3 seconds for backend to initialise
timeout /t 3 /nobreak >nul

REM Start frontend in new window
start "VolleyIQ Frontend :5173" cmd /k "cd /d %~dp0 && call start_frontend.bat"

REM Wait 4 seconds then open browser
timeout /t 4 /nobreak >nul
start http://localhost:5173

echo.
echo  Both services started in separate windows.
echo  Browser opening at http://localhost:5173
echo.
echo  Close the two command prompt windows to stop.
