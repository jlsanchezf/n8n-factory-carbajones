#!/usr/bin/env bash
###############################################################################
# setup_simple_vultr.sh — Configuración simplificada en Vultr A16 para FLUX.1 [dev]
#
# Uso:
#   bash scripts/setup_simple_vultr.sh
#
# Qué hace:
#   1. Instala dependencias básicas del sistema
#   2. Crea entorno virtual Python con ComfyUI y PyTorch CUDA
#   3. Descarga ComfyUI desde GitHub oficial
#   4. Descarga modelo FLUX.1 [dev] desde Hugging Face
#   5. Crea directorios de trabajo y archivo .env
#
# Requisitos previos:
#   - Ubuntu 22.04/24.04 LTS con NVIDIA A16 (32 GB VRAM) y CUDA
#   - Acceso sudo
#   - Hugging Face CLI autenticado (huggingface-cli login)
###############################################################################
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$PROJECT_DIR"

echo "[1/4] Verificando requisitos mínimos..."
command -v nvidia-smi >/dev/null || { echo "ERROR: nvidia-smi no encontrado"; exit 1; }
command -v python3 >/dev/null || { echo "ERROR: python3 no encontrado"; exit 1; }

echo "[2/4] Instalando dependencias del sistema..."
sudo apt-get update -y
sudo apt-get install -y python3 python3-pip python3-venv git curl

echo "[3/4] Descargando ComfyUI e instalando dependencias Python..."
COMFYUI_DIR="$PROJECT_DIR/comfyui"
if [ ! -d "$COMFYUI_DIR" ]; then
    git clone https://github.com/comfyanonymous/ComfyUI.git "$COMFYUI_DIR"
fi
cd "$COMFYUI_DIR"
python3 -m venv venv
# shellcheck disable=SC1091
source venv/bin/activate
pip install --upgrade pip
pip install -r requirements.txt

echo "[4/4] Descargando modelo FLUX.1 [dev]..."
MODEL_DIR="$PROJECT_DIR/models/flux1-dev"
mkdir -p "$MODEL_DIR"
if [ ! -f "$MODEL_DIR/flux1-dev.safetensors" ]; then
    pip install huggingface_hub 2>/dev/null || true
    huggingface-cli download black-forest-labs/FLUX.1-dev \
        --local-dir "$MODEL_DIR" \
        --local-dir-use-symlinks False
fi

mkdir -p "$PROJECT_DIR/images/output"

cat > "$PROJECT_DIR/.env" << ENVEOF
COMFYUI_PATH=$COMFYUI_DIR
MODEL_PATH=$MODEL_DIR
OUTPUT_DIR=$PROJECT_DIR/images/output
COMFYUI_URL=http://127.0.0.1:8188
ENVEOF

echo ""
echo "Listo. Inicia ComfyUI:"
echo "  cd comfyui && source venv/bin/activate && python3 main.py --listen 127.0.0.1 --port 8188"