# VolleyIQ v2 — Automatic Volleyball Analytics
## Windows Setup (No Docker Required)

**Device:** AMD EPYC 9554 64-Core / 64 GB RAM / Windows 64-bit x64
**Database:** SQLite (zero config — file created automatically)
**Runtime:** Python 3.11 + Node.js 20 — runs directly on Windows

---

## Prerequisites — Install These First

### 1. Python 3.11+
Download from: https://www.python.org/downloads/windows/
- Choose **Windows installer (64-bit)**
- During install: check **"Add Python to PATH"** ← critical
- Verify: open CMD and type `python --version`

### 2. Node.js 20+
Download from: https://nodejs.org/en/download
- Choose **Windows Installer (.msi) — LTS**
- Verify: `node --version` and `npm --version`

### 3. FFmpeg
Option A — winget (easiest):
```
winget install Gyan.FFmpeg
```
Option B — manual:
1. Download from https://www.gyan.dev/ffmpeg/builds/ (ffmpeg-release-essentials.zip)
2. Extract to `C:\ffmpeg`
3. Add `C:\ffmpeg\bin` to Windows PATH:
   - Search "Environment Variables" → Edit system env → PATH → New → `C:\ffmpeg\bin`
4. Verify: `ffmpeg -version`

### 4. Visual C++ Redistributable (needed for OpenCV)
Download: https://aka.ms/vs/17/release/vc_redist.x64.exe

---

## Quick Setup

### Option A — Automatic (recommended)
```
Double-click setup.bat (right-click → Run as Administrator)
```
or PowerShell:
```powershell
powershell -ExecutionPolicy Bypass -File setup.ps1
```

### Option B — Manual step by step

Open Command Prompt in the `volleyiq_v2` folder:

**Backend:**
```cmd
cd backend
python -m venv venv
venv\Scripts\activate

rem Install PyTorch CPU (do this BEFORE requirements.txt)
pip install torch torchvision --index-url https://download.pytorch.org/whl/cpu

rem Install everything else
pip install -r requirements.txt
```

**Frontend:**
```cmd
cd frontend
npm install
```

---

## Running the Application

### Easiest — double-click:
```
start_all.bat
```
This opens two Command Prompt windows (backend + frontend) and launches the browser.

### Manual — two separate terminals:

**Terminal 1 — Backend:**
```cmd
cd backend
venv\Scripts\activate
set OMP_NUM_THREADS=4
uvicorn app.main:app --reload --port 8000 --ws websockets
```

**Terminal 2 — Frontend:**
```cmd
cd frontend
npm run dev
```

**Open browser:** http://localhost:5173

---

## Opening in VS Code

```
code volleyiq_v2.code-workspace
```

This opens a multi-root workspace with:
- Python interpreter pre-configured to `backend/venv`
- F5 launch config for FastAPI debugger
- Ctrl+Shift+B tasks for Start Backend / Start Frontend
- Recommended extensions listed (install when prompted)

---

## How It Works (No Manual Input)

1. Open http://localhost:5173
2. Drag & drop any volleyball match video (MP4, MKV, MOV, AVI)
3. Video uploads → pipeline starts **automatically**
4. On screen you'll see:
   - **Annotated video stream** — bounding boxes, jersey numbers, ball tracking
   - **Tracking table** — all detected players with positions
   - **Event timeline** — auto-detected serves/spikes/blocks/sets/receives
   - **Player panel** — click any player for full analytics
5. No manual tagging, no manual player entry

---

## File Structure

```
volleyiq_v2\
├── backend\
│   ├── app\
│   │   ├── core\            config.py, database.py
│   │   ├── cv\
│   │   │   ├── detection\   detector.py      (YOLOv8)
│   │   │   ├── tracking\    tracker.py       (Kalman + Hungarian)
│   │   │   ├── ocr\         jersey_ocr.py    (EasyOCR)
│   │   │   ├── ball\        ball_tracker.py  (Kalman + event detection)
│   │   │   └── court\       court_mapper.py  (homography)
│   │   ├── models\          db_models.py     (SQLAlchemy SQLite)
│   │   ├── services\
│   │   │   ├── video_pipeline.py   (master orchestrator)
│   │   │   └── analytics_store.py  (per-player stats)
│   │   ├── routers\         video.py, analytics.py
│   │   ├── websocket\       manager.py
│   │   └── main.py
│   ├── media\               (created automatically)
│   ├── models\              (YOLOv8 + EasyOCR weights, auto-downloaded)
│   ├── volleyiq_v2.db       (SQLite database, created on first run)
│   ├── requirements.txt
│   └── .env
├── frontend\
│   └── src\
│       ├── components\
│       │   ├── VideoAnalytics\  VideoUploader, LiveVideoView, TrackingTable
│       │   ├── EventTimeline\   EventTimeline
│       │   ├── PlayerPanel\     PlayerPanel (clickable analytics)
│       │   └── Dashboard\       PlayersOverview
│       ├── hooks\           usePipelineWS.ts (WebSocket)
│       ├── pages\           AnalysisWorkspace.tsx
│       ├── store\           pipelineStore.ts (Zustand)
│       └── types\           index.ts
├── database\
│   └── schema.sql           (SQLite reference schema)
├── setup.bat                One-click Windows setup
├── setup.ps1                PowerShell setup alternative
├── start_all.bat            Launch both services + browser
├── start_backend.bat        Backend only
├── start_frontend.bat       Frontend only
└── volleyiq_v2.code-workspace
```

---

## First-Run Downloads (automatic, one-time)

| Model | Size | What for |
|-------|------|----------|
| YOLOv8n.pt | ~6 MB | Player + ball detection |
| EasyOCR English | ~100 MB | Jersey number reading |

These download automatically to `backend/models/` on first video processing.

---

## API Reference

| Method | URL | Description |
|--------|-----|-------------|
| GET    | /health | Server health check |
| POST   | /video/upload | Upload video file |
| POST   | /video/start/{id} | Start CV pipeline |
| POST   | /video/pause/{id} | Pause processing |
| POST   | /video/resume/{id} | Resume processing |
| POST   | /video/stop/{id} | Stop pipeline |
| GET    | /video/stats/{id} | All stats + events |
| GET    | /video/player/{jersey} | Single player detail |
| GET    | /analytics/players | All detected players |
| WS     | /ws/pipeline/{id} | Real-time stream |
| GET    | /docs | Interactive API docs (Swagger) |

---

## Troubleshooting

**"Python not found"**
→ Reinstall Python, make sure "Add to PATH" is checked.

**"DLL load failed" (OpenCV)**
→ Install Visual C++ Redistributable: https://aka.ms/vs/17/release/vc_redist.x64.exe

**"CUDA / GPU errors"**
→ This system uses CPU-only mode. Ignore GPU-related warnings.

**EasyOCR download slow**
→ Models download once to `backend/models/ocr/`. Subsequent runs are instant.

**"Address already in use :8000"**
→ Another process is using port 8000. Kill it:
```cmd
netstat -ano | findstr :8000
taskkill /PID <pid> /F
```

**"Port 5173 in use"**
→ Change in `frontend/vite.config.ts`: `port: 5174`

**Performance — if processing is slow**
→ Edit `backend/.env`:
```
STREAM_EVERY_N_FRAMES=4    (less frequent streaming)
OCR_EVERY_N_FRAMES=15      (less frequent OCR)
YOLO_WORKERS=6             (use more EPYC cores)
```

---

## Inspect the Database

The SQLite database file is at `backend/volleyiq_v2.db`.

Free GUI tool: **DB Browser for SQLite**
Download: https://sqlitebrowser.org/dl/
- Open the .db file to browse all tables, run SQL queries, export CSV.
