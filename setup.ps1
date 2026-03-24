# VolleyIQ v2 — PowerShell Setup Script
# Run: powershell -ExecutionPolicy Bypass -File setup.ps1
# Device: AMD EPYC 9554 / 64 GB RAM / Windows 64-bit

$ErrorActionPreference = "Stop"
$PSDefaultParameterValues['Out-File:Encoding'] = 'utf8'

Write-Host ""
Write-Host "  VolleyIQ v2 — Windows Setup (PowerShell)" -ForegroundColor Cyan
Write-Host "  ==========================================" -ForegroundColor Cyan
Write-Host ""

# ── Check Python ───────────────────────────────────────────────
try {
    $pyver = python --version 2>&1
    Write-Host "[OK] $pyver" -ForegroundColor Green
} catch {
    Write-Host "[ERROR] Python not found. Install from https://python.org/downloads/" -ForegroundColor Red
    exit 1
}

# ── Check Node.js ──────────────────────────────────────────────
try {
    $nodever = node --version 2>&1
    Write-Host "[OK] Node.js $nodever" -ForegroundColor Green
} catch {
    Write-Host "[ERROR] Node.js not found. Install from https://nodejs.org/" -ForegroundColor Red
    exit 1
}

# ── Check / Install FFmpeg ─────────────────────────────────────
try {
    ffmpeg -version 2>&1 | Out-Null
    Write-Host "[OK] FFmpeg found" -ForegroundColor Green
} catch {
    Write-Host "[INFO] Installing FFmpeg via winget..." -ForegroundColor Yellow
    try {
        winget install Gyan.FFmpeg --silent --accept-package-agreements --accept-source-agreements
        Write-Host "[OK] FFmpeg installed" -ForegroundColor Green
    } catch {
        Write-Host "[WARN] Could not auto-install FFmpeg." -ForegroundColor Yellow
        Write-Host "       Download from: https://www.gyan.dev/ffmpeg/builds/" -ForegroundColor Yellow
        Write-Host "       Add ffmpeg\bin to your PATH." -ForegroundColor Yellow
    }
}

# ── Backend setup ──────────────────────────────────────────────
Write-Host ""
Write-Host "[STEP] Setting up backend..." -ForegroundColor Cyan
Set-Location backend

python -m venv venv
Write-Host "[OK] Virtual environment created" -ForegroundColor Green

& .\venv\Scripts\Activate.ps1

# PyTorch CPU
Write-Host "[STEP] Installing PyTorch CPU (this may take a few minutes)..." -ForegroundColor Cyan
pip install torch torchvision --index-url https://download.pytorch.org/whl/cpu --quiet
Write-Host "[OK] PyTorch installed" -ForegroundColor Green

# All other requirements
Write-Host "[STEP] Installing Python packages..." -ForegroundColor Cyan
pip install -r requirements.txt --quiet
Write-Host "[OK] Python packages installed" -ForegroundColor Green

# Media dirs
@("media\uploads","media\processed","media\frames","media\hls","models\ocr") | ForEach-Object {
    New-Item -ItemType Directory -Force -Path $_ | Out-Null
}
Write-Host "[OK] Media directories created" -ForegroundColor Green

Set-Location ..

# ── Frontend setup ─────────────────────────────────────────────
Write-Host ""
Write-Host "[STEP] Setting up frontend..." -ForegroundColor Cyan
Set-Location frontend
npm install --silent
Write-Host "[OK] npm packages installed" -ForegroundColor Green
Set-Location ..

# ── Done ───────────────────────────────────────────────────────
Write-Host ""
Write-Host "  ==========================================" -ForegroundColor Green
Write-Host "  Setup complete!" -ForegroundColor Green
Write-Host "  ==========================================" -ForegroundColor Green
Write-Host ""
Write-Host "  Start with:  .\start_all.bat" -ForegroundColor White
Write-Host "  Then open:   http://localhost:5173" -ForegroundColor White
Write-Host ""
