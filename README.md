# Tator Install

Installation and management scripts for [Tator](https://github.com/cvisionai/tator), a video annotation platform.

## Overview

This repository provides streamlined installation and management scripts for running Tator locally. It includes scripts to set up the environment, start/stop the backend service, run the full stack (backend + frontend), and monitor the system.

## Quick Start

### Prerequisites

- Python 3.11+ (Python 3.12 not recommended due to sentencepiece compatibility)
- `uv` package manager ([install from GitHub](https://github.com/astral-sh/uv))
- CUDA-capable GPU (optional, for GPU acceleration)
- Git with submodule support

### Installation

Run the installation script to set up everything:

```bash
./install.sh
```

This script will:
1. Initialize git submodules (Tator repository)
2. Create a virtual environment in `Tator/.venv` using Python 3.11
3. Install all dependencies from `Tator/requirements.txt`
4. Copy `Tator/.env.example` to `Tator/.env` if it doesn't exist

**Note:** The installation uses `uv` for dependency management and handles compatibility issues with certain packages (setuptools, fastapi, pydantic, rfdetr).

## Running Tator

### Start Backend (Background)

Start the Tator backend server in the background:

```bash
./start.sh
```

This will:
- Start uvicorn backend on port 8000
- Run in background with PID stored in `var/tator.pid`
- Log output to `var/tator.log`
- Accessible at `http://localhost:8000`

### Stop Backend

Stop the running Tator backend:

```bash
./stop.sh
```

This gracefully stops the backend (SIGTERM), with a 10-second timeout before force-killing if needed.

### Restart Backend

Restart the Tator backend:

```bash
./restart.sh
```

This stops the current instance (if running) and starts a new one.

### Run Full Stack (Foreground)

Run both backend and frontend together in the foreground:

```bash
./run.sh
```

This will:
- Start the ybat-master frontend server on port 8080
- Start the uvicorn backend on port 8000
- Run both in foreground (press Ctrl+C to stop)
- Frontend UI: `http://localhost:8080/ybat.html`
- Backend API: `http://localhost:8000`

### Monitor Status

Check Tator status and optionally tail logs:

```bash
# Show status only
./monitor.sh

# Tail logs
./monitor.sh --follow

# Show GPU status (if nvidia-smi available)
./monitor.sh --gpu

# Combine options
./monitor.sh --follow --gpu
```

## Configuration

Configuration is managed via `Tator/.env`. On first installation, `install.sh` copies `Tator/.env.example` to `Tator/.env`.

### Environment Variables

Key configuration options in `.env`:

- **CLIP_MODEL_NAME**: CLIP backbone model (e.g., `ViT-B/32`, `RN50`)
- **LOGREG_PATH**: Path to trained logistic regression model
- **SAM_MODEL_TYPE**: Segment Anything Model type (`vit_h`, `vit_l`, `vit_b`)
- **SAM_CHECKPOINT_PATH**: Path to SAM checkpoint file
- **SAM_VARIANT**: SAM variant (`sam1`, `sam2`)
- **FORCE_DEVICE**: Force device selection (`cpu` or `cuda`), leave unset for auto-detect
- **CORS_ALLOW_ORIGINS**: CORS allowed origins (comma-separated or `*`)
- **ENABLE_METRICS**: Enable Prometheus metrics endpoint (`true`/`false`)

See `Tator/.env.example` for all available options.

## Project Structure

```
tator-install/
├── install.sh              # Installation script
├── start.sh                # Start backend (background)
├── stop.sh                 # Stop backend
├── restart.sh              # Restart backend
├── run.sh                  # Run full stack (foreground)
├── monitor.sh              # Monitor status/logs
├── var/                    # Runtime files (created automatically)
│   ├── tator.pid          # Backend process ID
│   └── tator.log          # Backend log file
├── Tator/                  # Tator submodule
│   ├── .venv/             # Virtual environment (created by install.sh)
│   ├── .env               # Configuration (created from .env.example)
│   ├── .env.example       # Configuration template
│   ├── requirements.txt   # Python dependencies
│   ├── ybat-master/       # Frontend UI
│   └── app.py             # Backend application
└── README.md               # This file
```

## Dependencies

Dependencies are managed via `Tator/requirements.txt` and installed using `uv` during `install.sh`.

Key dependencies include:
- **FastAPI & Uvicorn**: Web framework and ASGI server
- **PyTorch & Torchvision**: Deep learning framework
- **CLIP**: OpenAI CLIP for vision-language models
- **Segment Anything (SAM)**: Facebook Research SAM for segmentation
- **Ultralytics**: YOLO models
- **Transformers**: Hugging Face transformers (for Qwen models)
- **Qwen Agent**: Qwen visual-language models
- **SAHI**: Windowed detection helper
- **Prometheus Client**: Metrics (optional)

See `Tator/requirements.txt` for the complete list.

## Troubleshooting

### Port Already in Use

If port 8000 is already in use:
- Stop the conflicting process: `lsof -i :8000` then `kill <PID>`
- Or modify `start.sh` to use a different port

### Installation Issues

If installation fails:
- Ensure `uv` is installed: `curl -LsSf https://astral.sh/uv/install.sh | sh`
- Check Python version: `python3 --version` (should be 3.11+)
- Remove `Tator/.venv` and re-run `install.sh`

### Virtual Environment Issues

If you need to recreate the virtual environment:
```bash
rm -rf Tator/.venv
./install.sh
```

### Logs

Check backend logs:
```bash
tail -f var/tator.log
# Or use monitor script
./monitor.sh --follow
```

## Git Submodules

This repository uses git submodules. **Do not modify files inside `Tator/`** - it's an external repository. See `AGENTS.md` for more information.

To update the Tator submodule:
```bash
git submodule update --remote Tator
```

## License

See the Tator repository for license information.
