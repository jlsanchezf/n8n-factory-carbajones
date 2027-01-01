#!/usr/bin/env bash
###############################################################################
# setup_vultr_flux.sh — Configuración de entorno en Vultr para FLUX.1 [dev]
#
# Uso:
#   bash scripts/setup_vultr_flux.sh
#
# Requisitos previos:
#   - Ubuntu 22.04/24.04 LTS con NVIDIA (L40S/A16) y CUDA
#   - Acceso sudo
#   - Variable de entorno HF_TOKEN con tu token de Hugging Face
#     (o ejecutar: export HF_TOKEN=tu_token_aquí)
###############################################################################
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$PROJECT_DIR"

echo "============================================================"
echo "  CONFIGURACIÓN DE ENTORNO VULTR — CARBAJONES (FLUX.1 dev)"
echo "============================================================"
echo ""

# -----------------------------------------------------------------------------
# 0. Verificar requisitos
# -----------------------------------------------------------------------------
echo "[0/7] Verificando requisitos del sistema..."

if ! command -v nvidia-smi &>/dev/null; then
    echo "ERROR: nvidia-smi no encontrado. ¿Está instalada la GPU NVIDIA y los drivers CUDA?"
    exit 1
fi

nvidia-smi --query-gpu=name,memory.total --format=csv,noheader | head -1

if ! command -v python3 &>/dev/null; then
    echo "ERROR: python3 no encontrado."
    exit 1
fi

python3 --version

# Verificar token de Hugging Face (necesario para descargar modelos privados/gated)
if [ -z "${HF_TOKEN:-}" ]; then
    if [ -f "$HOME/.huggingface/token" ]; then
        echo "  Token de Hugging Face encontrado en $HOME/.huggingface/token"
    else
        echo "ERROR: No se encontró HF_TOKEN ni $HOME/.huggingface/token"
        echo ""
        echo "Configura tu token antes de ejecutar este script:"
        echo "  export HF_TOKEN=tu_token_de_huggingface"
        echo "  o"
        echo "  huggingface-cli login"
        echo ""
        exit 1
    fi
else
    echo "  Usando HF_TOKEN desde variable de entorno"
fi

echo ""

# -----------------------------------------------------------------------------
# 1. Actualizar sistema e instalar dependencias básicas
# -----------------------------------------------------------------------------
echo "[1/7] Actualizando sistema e instalando dependencias básicas..."

sudo apt-get update -y
sudo apt-get install -y \
    python3 python3-pip python3-venv python3-dev \
    git curl wget build-essential \
    libgl1-mesa-glx libglib2.0-0 \
    ffmpeg imagemagick

echo ""

# -----------------------------------------------------------------------------
# 2. Crear entorno virtual e instalar dependencias Python
# -----------------------------------------------------------------------------
echo "[2/7] Creando entorno virtual e instalando dependencias Python..."

if [ ! -d "venv" ]; then
    python3 -m venv venv
fi

# shellcheck disable=SC1091
source venv/bin/activate

pip install --upgrade pip

pip install --no-cache-dir \
    diffusers \
    transformers \
    accelerate \
    pillow \
    safetensors \
    torch \
    torchvision \
    torchaudio \
    "huggingface_hub[cli]" \
    requests \
    tqdm \
    pyarrow \
    pandas \
    numpy \
    opencv-python \
    rembg

echo ""

# -----------------------------------------------------------------------------
# 3. Descargar ComfyUI
# -----------------------------------------------------------------------------
echo "[3/7] Descargando ComfyUI..."

COMFYUI_DIR="$PROJECT_DIR/comfyui"
if [ ! -d "$COMFYUI_DIR" ]; then
    git clone https://github.com/comfyanonymous/ComfyUI.git "$COMFYUI_DIR"
else
    echo "  ComfyUI ya existe, saltando descarga."
fi

cd "$COMFYUI_DIR"
pip install -r requirements.txt 2>/dev/null || echo "  Advertencia: algunos requirements de ComfyUI ya estaban instalados."

echo ""

# -----------------------------------------------------------------------------
# 4. Descargar modelo FLUX.1 [dev] desde Hugging Face
# -----------------------------------------------------------------------------
echo "[4/7] Descargando modelo FLUX.1 [dev] desde Hugging Face..."

MODEL_DIR="$PROJECT_DIR/models/flux1-dev"
mkdir -p "$MODEL_DIR"

if [ ! -f "$MODEL_DIR/flux1-dev.safetensors" ]; then
    echo "  Descargando flux1-dev.safetensors (~24 GB)..."
    HF_TOKEN="${HF_TOKEN}" huggingface-cli download black-forest-labs/FLUX.1-dev \
        --local-dir "$MODEL_DIR" \
        --local-dir-use-symlinks False \
        --token "$HF_TOKEN"
else
    echo "  Modelo FLUX.1 dev ya existe, saltando descarga."
fi

echo ""

# -----------------------------------------------------------------------------
# 5. Instalar nodos personalizados de ComfyUI
# -----------------------------------------------------------------------------
echo "[5/7] Instalando nodos personalizados de ComfyUI..."

CUSTOM_NODES_DIR="$COMFYUI_DIR/custom_nodes"
mkdir -p "$CUSTOM_NODES_DIR"

if [ ! -d "$CUSTOM_NODES_DIR/ComfyUI-FLUX" ]; then
    git clone https://github.com/ltdrdata/ComfyUI-FLUX.git "$CUSTOM_NODES_DIR/ComfyUI-FLUX"
else
    echo "  ComfyUI-FLUX ya existe, saltando."
fi

if [ ! -d "$CUSTOM_NODES_DIR/ComfyUI-IPAdapter-plus" ]; then
    git clone https://github.com/cubiq/ComfyUI-IPAdapter-plus.git "$CUSTOM_NODES_DIR/ComfyUI-IPAdapter-plus"
else
    echo "  ComfyUI-IPAdapter-plus ya existe, saltando."
fi

if [ ! -d "$CUSTOM_NODES_DIR/ComfyUI-Custom-Scripts" ]; then
    git clone https://github.com/pthos/comfyui_custom_scripts "$CUSTOM_NODES_DIR/ComfyUI-Custom-Scripts"
else
    echo "  ComfyUI-Custom-Scripts ya existe, saltando."
fi

cd "$COMFYUI_DIR"
pip install -r "$CUSTOM_NODES_DIR/ComfyUI-FLUX/requirements.txt" 2>/dev/null || true
pip install -r "$CUSTOM_NODES_DIR/ComfyUI-IPAdapter-plus/requirements.txt" 2>/dev/null || true

echo ""

# -----------------------------------------------------------------------------
# 6. Crear directorios de trabajo
# -----------------------------------------------------------------------------
echo "[6/7] Creando directorios de trabajo..."

mkdir -p "$PROJECT_DIR/images/output"
mkdir -p "$PROJECT_DIR/images/input"
mkdir -p "$PROJECT_DIR/images/input/referencias"
mkdir -p "$PROJECT_DIR/models/lora"
mkdir -p "$PROJECT_DIR/scripts"
mkdir -p "$PROJECT_DIR/logs"

echo ""

# -----------------------------------------------------------------------------
# 7. Crear archivo .env si no existe (paths relativos al proyecto)
# -----------------------------------------------------------------------------
echo "[7/7] Configurando archivo .env..."

if [ ! -f "$PROJECT_DIR/.env" ]; then
    cat > "$PROJECT_DIR/.env" << ENVEOF
MODEL_PATH=$MODEL_DIR
COMFYUI_PATH=$COMFYUI_DIR
OUTPUT_DIR=$PROJECT_DIR/images/output
INPUT_DIR=$PROJECT_DIR/images/input
REFERENCIAS_DIR=$PROJECT_DIR/images/input/referencias
LORA_DIR=$PROJECT_DIR/models/lora
DEVICE=cuda
DTYPE=bf16
COMFYUI_URL=http://127.0.0.1:8188
HF_TOKEN=$HF_TOKEN
ENVEOF
    echo "  .env creado con rutas del proyecto"
else
    echo "  .env ya existe, sin cambios."
fi

echo ""
echo "============================================================"
echo "  CONFIGURACIÓN COMPLETADA — VULTR + FLUX.1 dev"
echo "============================================================"
echo ""
echo "Pasos siguientes:"
echo "  1. Iniciar ComfyUI:"
echo "     cd comfyui && source venv/bin/activate && python3 main.py --listen 127.0.0.1 --port 8188"
echo ""
echo "  2. Cargar workflow_api_flux.json en ComfyUI"
echo ""
echo "  3. Ejecutar generación:"
echo "     python3 scripts/batch_flux.py --ids P001 --views frontal,perfil,cuerpo_entero"
echo ""
echo "Nota: Para acceder a ComfyUI desde tu máquina local, usa túnel SSH:"
echo "  ssh -L 8188:127.0.0.1:8188 ubuntu@<IP-de-tu-VPS>"
