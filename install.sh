#!/usr/bin/env bash
# Tator install script - sets up submodules, venv, and dependencies using uv

set -e

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$REPO_ROOT"

# Require uv
if ! command -v uv &>/dev/null; then
    echo "Error: uv is required but not installed."
    echo "Install from: https://github.com/astral-sh/uv"
    exit 1
fi

echo "Initializing git submodules..."
git submodule update --init --recursive

# Use Python 3.11: sentencepiece has no prebuilt wheels for 3.12 on Linux
if [[ -d Tator/.venv ]]; then
    PYVER=$(Tator/.venv/bin/python -c "import sys; print(f'{sys.version_info.major}.{sys.version_info.minor}')" 2>/dev/null || echo "?")
    if [[ "$PYVER" == "3.12" ]]; then
        echo "Removing Python 3.12 venv (sentencepiece has no 3.12 wheels on Linux)..."
        rm -rf Tator/.venv
    else
        echo "Using existing virtual environment in Tator (Python $PYVER)"
    fi
fi
if [[ ! -d Tator/.venv ]]; then
    echo "Creating virtual environment in Tator (Python 3.11)..."
    (cd Tator && uv venv --python 3.11)
fi

echo "Installing dependencies in Tator..."
# uv venv creates minimal env without pip; install pip + setuptools, then requirements.
# Pin setuptools<75: 82+ removed pkg_resources; CLIP/segment-anything need it for their setup.py.
# Use --no-build-isolation so builds run in venv with setuptools available.
# Relax rfdetr: upstream asks >=0.1,<1.0 but only 0.0.1 and 1.x exist on PyPI; allow 1.x.
# Pin fastapi<0.115: newer FastAPI requires pydantic 2.7+; use 0.110-0.114 for pydantic 2.x compat.
# Relax pydantic: qwen-agent requires pydantic>=2.3; allow 2.x.
(cd Tator && uv pip install pip "setuptools>=69,<75" && \
  sed -e 's/rfdetr>=0\.1,<1\.0/rfdetr>=0.1/' \
      -e 's/fastapi>=0\.110,<1\.0/fastapi>=0.110,<0.115/' \
      -e 's/pydantic>=1\.10,<2\.0/pydantic>=1.10/' \
      requirements.txt > /tmp/tator-requirements.txt && \
  .venv/bin/pip install --no-build-isolation --prefer-binary -r /tmp/tator-requirements.txt)

if [[ ! -f Tator/.env ]]; then
    echo "Copying .env.example to Tator/.env"
    cp Tator/.env.example Tator/.env
else
    echo "Tator/.env already exists, skipping"
fi

echo "Validating installation..."
# Use explicit Python path to ensure we use the venv with installed dependencies
(cd Tator && uv run --python .venv/bin/python python -c "import uvicorn")

echo ""
echo "Tator installation complete."
