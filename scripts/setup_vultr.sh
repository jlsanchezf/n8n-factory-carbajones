#!/usr/bin/env bash
###############################################################################
# setup_vultr.sh — Configuración inicial del entorno en Vultr L40S
#
# Uso:
#   bash scripts/setup_vultr.sh
#
# Qué hace:
#   1. Actualiza el sistema e instala dependencias básicas
#   2. Crea entorno virtual Python con diffusers, transformers, accelerate, etc.
#   3. Descarga SDXL 1.0 base desde Hugging Face
#   4. Descarga IP-Adapter para consistencia de personajes
#   5. Crea directorios de trabajo (output, input, models, lora, scripts)
#   6. Crea archivo .env a partir de .env.example si no existe
#
# Requisitos previos:
#   - Ubuntu 22.04/24.04 LTS con NVIDIA L40S (48 GB VRAM) y CUDA
#   - Acceso sudo
#   - Git configurado con SSH key para GitHub
#   - Hugging Face CLI autenticado (huggingface-cli login)
###############################################################################
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$PROJECT_DIR"

echo "============================================================"
echo "  CONFIGURACIÓN DE ENTORNO VULTR — CARBAJONES"
echo "============================================================"
echo ""

# -----------------------------------------------------------------------------
# 0. Verificar requisitos
# -----------------------------------------------------------------------------
echo "[0/6] Verificando requisitos del sistema..."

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

echo ""

# -----------------------------------------------------------------------------
# 1. Actualizar sistema e instalar dependencias básicas
# -----------------------------------------------------------------------------
echo "[1/6] Actualizando sistema e instalando dependencias básicas..."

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
echo "[2/6] Creando entorno virtual e instalando dependencias Python..."

if [ ! -d "venv" ]; then
    python3 -m venv venv
fi

# Activar entorno virtual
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
    huggingface_hub \
    requests \
    tqdm \
    pyarrow \
    pandas

echo ""

# -----------------------------------------------------------------------------
# 3. Descargar modelo SDXL 1.0 base
# -----------------------------------------------------------------------------
echo "[3/6] Descargando modelo SDXL 1.0 base desde Hugging Face..."

mkdir -p models/sdxl-base-1.0

if [ ! -f "models/sdxl-base-1.0/model_index.json" ]; then
    huggingface-cli download stabilityai/stable-diffusion-xl-base-1.0 \
        --local-dir models/sdxl-base-1.0 \
        --local-dir-use-symlinks False
else
    echo "  Modelo SDXL 1.0 ya existe, saltando descarga."
fi

echo ""

# -----------------------------------------------------------------------------
# 4. Descargar IP-Adapter para consistencia de personajes
# -----------------------------------------------------------------------------
echo "[4/6] Descargando IP-Adapter para SDXL..."

mkdir -p models/ip-adapter

if [ ! -f "models/ip-adapter/ip-adapter-plus_sdxl_vit-h.safetensors" ]; then
    huggingface-cli download h94/IP-Adapter \
        --subfolder sdxl_models \
        --local-dir models/ip-adapter \
        --local-dir-use-symlinks False \
        ip-adapter-plus_sdxl_vit-h.safetensors
else
    echo "  IP-Adapter ya existe, saltando descarga."
fi

echo ""

# -----------------------------------------------------------------------------
# 5. Crear directorios de trabajo
# -----------------------------------------------------------------------------
echo "[5/6] Creando directorios de trabajo..."

mkdir -p images/output
mkdir -p images/input
mkdir -p images/input/referencias
mkdir -p models/lora
mkdir -p scripts
mkdir -p logs

echo ""

# -----------------------------------------------------------------------------
# 6. Crear archivo .env si no existe
# -----------------------------------------------------------------------------
echo "[6/6] Configurando archivo .env..."

if [ ! -f ".env" ]; then
    if [ -f ".env.example" ]; then
        cp .env.example .env
        echo "  .env creado a partir de .env.example"
    else
        cat > .env << 'ENVEOF'
MODEL_PATH=/home/ubuntu/proyectos/carbajones/models/sdxl-base-1.0
IP_ADAPTER_PATH=/home/ubuntu/proyectos/carbajones/models/ip-adapter/ip-adapter-plus_sdxl_vit-h.safetensors
OUTPUT_DIR=/home/ubuntu/proyectos/carbajones/images/output
INPUT_DIR=/home/ubuntu/proyectos/carbajones/images/input
REFERENCIAS_DIR=/home/ubuntu/proyectos/carbajones/images/input/referencias
LORA_DIR=/home/ubuntu/proyectos/carbajones/models/lora
DEVICE=cuda
DTYPE=float16
ENVEOF
        echo "  .env creado con valores por defecto"
    fi
else
    echo "  .env ya existe, sin cambios."
fi

echo ""
echo "============================================================"
echo "  CONFIGURACIÓN COMPLETADA"
echo "============================================================"
echo ""
echo "Pasos siguientes:"
echo "  1. Revisar y editar .env si es necesario"
echo "  2. Colocar imágenes de referencia en images/input/referencias/"
echo "  3. Ejecutar: bash scripts/generate_character.sh <ID_PERSONAJE>"
echo ""
