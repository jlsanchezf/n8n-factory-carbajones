#!/usr/bin/env bash
###############################################################################
# setup_comfyui.sh — ComfyUI + FLUX.1 [dev] FP8 en Vultr (NVIDIA A16)
#
# Uso:
#   bash scripts/setup_comfyui.sh          # audita, muestra el plan y pide confirmación
#   bash scripts/setup_comfyui.sh --yes    # sin preguntar
#
# Se puede ejecutar varias veces: salta lo que ya está hecho.
# Licencia del modelo: FLUX.1 [dev] Non-Commercial.
###############################################################################
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
COMFY_DIR="$PROJECT_DIR/ComfyUI-app"
LOG_DIR="$PROJECT_DIR/logs"
MODEL_URL="https://huggingface.co/Comfy-Org/flux1-dev/resolve/main/flux1-dev-fp8.safetensors"
MODEL_FILE="$COMFY_DIR/models/checkpoints/flux1-dev-fp8.safetensors"
MIN_FREE_GB=40

fail() { echo "ERROR: $*" >&2; exit 1; }

# --- Auditoría ---------------------------------------------------------------
echo "=== Auditoría ==="
command -v nvidia-smi >/dev/null || fail "nvidia-smi no encontrado"
nvidia-smi --query-gpu=index,name,memory.total,memory.used,driver_version --format=csv
CUDA_VERSION="$(nvidia-smi | grep -oP 'CUDA Version:\s*\K[0-9]+\.[0-9]+' | head -1 || true)"
FREE_GB="$(df -BG --output=avail "$PROJECT_DIR" | tail -1 | tr -dc '0-9')"
echo "CUDA (driver): ${CUDA_VERSION:-desconocida}"
echo "Disco libre:   ${FREE_GB} GB"
echo "RAM total:     $(free -h | awk '/^Mem:/ {print $2}')"
echo "Python:        $(python3 --version)"

[ -n "$CUDA_VERSION" ] || fail "no se pudo detectar la versión de CUDA; pégame la salida de nvidia-smi"
cuda_at_least() { [ "$(printf '%s\n' "$1" "$CUDA_VERSION" | sort -V | head -1)" = "$1" ]; }
if cuda_at_least 12.8; then
    TORCH_TAG="cu128"
elif cuda_at_least 12.6; then
    TORCH_TAG="cu126"
else
    fail "CUDA $CUDA_VERSION es anterior a 12.6; hay que actualizar el driver"
fi

if [ ! -f "$MODEL_FILE" ] && [ "$FREE_GB" -lt "$MIN_FREE_GB" ]; then
    fail "hacen falta al menos ${MIN_FREE_GB} GB libres"
fi

echo ""
echo "=== Plan ==="
echo "  ComfyUI:  $COMFY_DIR (venv propio, PyTorch $TORCH_TAG)"
echo "  Modelo:   flux1-dev-fp8.safetensors (~17 GB)"
echo "  Servidor: 127.0.0.1:8188 en la GPU 0, dentro de tmux"
if [ "${1:-}" != "--yes" ]; then
    read -rp "¿Continuar? [s/N] " answer
    [[ "$answer" =~ ^[sS]$ ]] || exit 0
fi

# --- Paquetes del sistema ----------------------------------------------------
echo "=== [1/4] Paquetes del sistema ==="
for _ in $(seq 1 60); do
    fuser /var/lib/dpkg/lock-frontend /var/lib/apt/lists/lock >/dev/null 2>&1 || break
    echo "  Esperando a que termine otro apt..."
    sleep 10
done
sudo apt-get update -qq
sudo apt-get install -y -qq git curl wget tmux python3-venv psmisc >/dev/null

# --- ComfyUI -----------------------------------------------------------------
echo "=== [2/4] ComfyUI y PyTorch ==="
if [ ! -f "$COMFY_DIR/main.py" ]; then
    git clone --depth 1 https://github.com/comfyanonymous/ComfyUI.git "$COMFY_DIR"
fi
[ -d "$COMFY_DIR/venv" ] || python3 -m venv "$COMFY_DIR/venv"
PIP="$COMFY_DIR/venv/bin/pip"
"$PIP" install -q --upgrade pip
"$PIP" install -q torch torchvision torchaudio --index-url "https://download.pytorch.org/whl/$TORCH_TAG"
"$PIP" install -q -r "$COMFY_DIR/requirements.txt"
"$PIP" install -q "rembg[cpu]"
"$COMFY_DIR/venv/bin/python" -c "import torch; assert torch.cuda.is_available(), 'PyTorch no ve la GPU'; print('  PyTorch', torch.__version__, '-', torch.cuda.get_device_name(0))"

# --- Modelo ------------------------------------------------------------------
echo "=== [3/4] Modelo ==="
if [ -f "$MODEL_FILE" ]; then
    echo "  Ya descargado."
else
    mkdir -p "$(dirname "$MODEL_FILE")"
    wget -c --progress=dot:giga -O "$MODEL_FILE.part" "$MODEL_URL"
    mv "$MODEL_FILE.part" "$MODEL_FILE"
fi

# --- Servidor ----------------------------------------------------------------
echo "=== [4/4] Arranque de ComfyUI ==="
mkdir -p "$LOG_DIR"
if curl -sf http://127.0.0.1:8188/system_stats >/dev/null; then
    echo "  Ya hay un servidor en 127.0.0.1:8188."
else
    tmux kill-session -t comfyui 2>/dev/null || true
    tmux new-session -d -s comfyui "cd '$COMFY_DIR' && CUDA_VISIBLE_DEVICES=0 venv/bin/python main.py --listen 127.0.0.1 --port 8188 --lowvram > '$LOG_DIR/comfyui.log' 2>&1"
    for _ in $(seq 1 60); do
        curl -sf http://127.0.0.1:8188/system_stats >/dev/null && break
        tmux has-session -t comfyui 2>/dev/null || break
        sleep 3
    done
    if ! curl -sf http://127.0.0.1:8188/system_stats >/dev/null; then
        tail -40 "$LOG_DIR/comfyui.log"
        fail "ComfyUI no ha arrancado"
    fi
fi

echo ""
echo "ComfyUI en marcha. Log: $LOG_DIR/comfyui.log"
echo "Prueba con un personaje:"
echo "  ComfyUI-app/venv/bin/python scripts/batch_comfyui.py --ids P001"
