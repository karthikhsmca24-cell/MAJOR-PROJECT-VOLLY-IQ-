@echo off
REM VolleyIQ v2 — Start Backend
REM Run from project root folder

echo  Starting VolleyIQ v2 Backend...
echo  API will be available at: http://localhost:8000
echo  API docs at:              http://localhost:8000/docs
echo.

cd backend

REM Activate virtual environment
call venv\Scripts\activate.bat

REM Set thread count for AMD EPYC (8 cores available)
set OMP_NUM_THREADS=4
set OPENBLAS_NUM_THREADS=4
set MKL_NUM_THREADS=4

REM Start FastAPI with WebSocket support
python -m uvicorn app.main:app ^
    --host 0.0.0.0 ^
    --port 8000 ^
    --reload ^
    --ws websockets ^
    --log-level info

pause
