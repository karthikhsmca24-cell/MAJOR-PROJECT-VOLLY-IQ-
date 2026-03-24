@echo off
REM ============================================================
REM  VolleyIQ v2 — Windows Setup Script
REM  Run as Administrator from the project root folder
REM  Device: AMD EPYC 9554 / 64 GB RAM / Windows 64-bit
REM ============================================================

echo.
echo  VolleyIQ v2 — Windows Setup
echo  ============================================================
echo.

REM ── 1. Check Python ──────────────────────────────────────────
python --version >nul 2>&1
IF ERRORLEVEL 1 (
    echo [ERROR] Python not found.
    echo Please install Python 3.11+ from https://www.python.org/downloads/
    echo Make sure to check "Add Python to PATH" during install.
    pause
    exit /b 1
)
echo [OK] Python found
python --version

REM ── 2. Check Node.js ─────────────────────────────────────────
node --version >nul 2>&1
IF ERRORLEVEL 1 (
    echo [ERROR] Node.js not found.
    echo Please install Node.js 20+ from https://nodejs.org/
    pause
    exit /b 1
)
echo [OK] Node.js found
node --version

REM ── 3. Check FFmpeg ──────────────────────────────────────────
ffmpeg -version >nul 2>&1
IF ERRORLEVEL 1 (
    echo [WARNING] FFmpeg not found in PATH.
    echo Installing FFmpeg via winget...
    winget install Gyan.FFmpeg --silent
    IF ERRORLEVEL 1 (
        echo [INFO] winget install failed. Download FFmpeg manually:
        echo   https://www.gyan.dev/ffmpeg/builds/
        echo   Extract and add to PATH: C:\ffmpeg\bin
        echo.
        echo Continuing without FFmpeg -- video HLS streaming will be limited.
    ) ELSE (
        echo [OK] FFmpeg installed
    )
) ELSE (
    echo [OK] FFmpeg found
)

REM ── 4. Backend setup ─────────────────────────────────────────
echo.
echo [STEP] Setting up backend...
cd backend

python -m venv venv
IF ERRORLEVEL 1 (
    echo [ERROR] Failed to create virtual environment
    pause
    exit /b 1
)
echo [OK] Virtual environment created

call venv\Scripts\activate.bat

REM Install PyTorch CPU first (required before ultralytics)
echo [STEP] Installing PyTorch CPU...
pip install torch torchvision --index-url https://download.pytorch.org/whl/cpu --quiet
IF ERRORLEVEL 1 (
    echo [WARNING] PyTorch install from whl failed, trying default...
    pip install torch torchvision --quiet
)
echo [OK] PyTorch installed

REM Install remaining requirements
echo [STEP] Installing Python packages...
pip install -r requirements.txt --quiet
IF ERRORLEVEL 1 (
    echo [ERROR] pip install failed. Check requirements.txt
    pause
    exit /b 1
)
echo [OK] Python packages installed

REM Create media directories
mkdir media\uploads   2>nul
mkdir media\processed 2>nul
mkdir media\frames    2>nul
mkdir media\hls       2>nul
mkdir models\ocr      2>nul
echo [OK] Media directories created

cd ..

REM ── 5. Frontend setup ────────────────────────────────────────
echo.
echo [STEP] Setting up frontend...
cd frontend
call npm install --silent
IF ERRORLEVEL 1 (
    echo [ERROR] npm install failed
    pause
    exit /b 1
)
echo [OK] npm packages installed
cd ..

REM ── 6. Done ──────────────────────────────────────────────────
echo.
echo  ============================================================
echo  Setup complete!
echo  ============================================================
echo.
echo  To start the application, run:
echo.
echo    start_backend.bat    (in one terminal)
echo    start_frontend.bat   (in another terminal)
echo.
echo  Or run both together:
echo    start_all.bat
echo.
echo  Then open: http://localhost:5173
echo.
pause
