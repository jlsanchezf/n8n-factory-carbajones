#!/usr/bin/env bash
###############################################################################
# setup_vultr_diffusers.sh — Configuración mínima en Vultr para SDXL 1.0 + diffusers + IP-Adapter
#
# Uso:
#   bash scripts/setup_vultr_diffusers.sh
#
# Requisitos previos:
#   - Ubuntu 22.04/24.04 LTS con NVIDIA y CUDA
#   - Acceso sudo
#   - Variable de entorno HF_TOKEN con tu token de Hugging Face
###############################################################################
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$PROJECT_DIR"

echo "============================================================"
echo "  CONFIGURACIÓN VULTR — CARBAJONES (SDXL 1.0 + diffusers + IP-Adapter)"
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

if [ -z "${HF_TOKEN:-}" ] && [ ! -f "$HOME/.huggingface/token" ]; then
    echo "ERROR: No se encontró HF_TOKEN ni $HOME/.huggingface/token"
    echo ""
    echo "Configura tu token antes de ejecutar este script:"
    echo "  export HF_TOKEN=tu_token_de_huggingface"
    exit 1
fi

echo ""

# -----------------------------------------------------------------------------
# 1. Instalar dependencias del sistema (esperando locks de apt/dpkg)
# -----------------------------------------------------------------------------
echo "[1/6] Instalando dependencias del sistema..."

for i in $(seq 1 60); do
    if ! fuser /var/lib/dpkg/lock-frontend >/dev/null 2>&1 && \
       ! fuser /var/lib/apt/lists/lock >/dev/null 2>&1; then
        break
    fi
    echo "  Esperando a que se libere el lock de apt/dpkg (intento $i/60)..."
    sleep 10
done

if fuser /var/lib/dpkg/lock-frontend >/dev/null 2>&1 || \
   fuser /var/lib/apt/lists/lock >/dev/null 2>&1; then
    echo "ERROR: No se pudieron liberar los locks de apt/dpkg después de 10 minutos."
    exit 1
fi

sudo apt-get update -y

# Dependencias críticas (siempre necesarias)
sudo apt-get install -y \
    python3 python3-pip python3-venv python3-dev \
    git curl wget build-essential \
    libglib2.0-0 \
    ffmpeg imagemagick

# Dependencias de gráficos/OpenGL (opcionales: pueden variar por versión de Ubuntu)
# Ubuntu 24.04 ya no tiene libgl1-mesa-glx; intentar libgl1 como alternativa
sudo apt-get install -y libgl1 2>/dev/null || \
    sudo apt-get install -y libgl1-mesa-glx 2>/dev/null || \
    echo "  Advertencia: no se pudo instalar libgl1/libgl1-mesa-glx (opcional)."

echo ""

# -----------------------------------------------------------------------------
# 2. Crear entorno virtual e instalar dependencias Python
# -----------------------------------------------------------------------------
echo "[2/6] Creando entorno virtual e instalando dependencias Python..."

if [ ! -d "venv" ]; then
    python3 -m venv venv
fi

# shellcheck disable=SC1091
source venv/bin/activate

pip install --upgrade pip

# PyTorch con soporte CUDA (desde el índice oficial de PyTorch)
pip install --no-cache-dir \
    torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu124

# Resto de dependencias Python (desde PyPI normal)
pip install --no-cache-dir \
    diffusers \
    transformers \
    accelerate \
    pillow \
    safetensors \
    "huggingface_hub[cli]" \
    requests \
    tqdm \
    pyarrow \
    pandas \
    numpy

echo ""

# -----------------------------------------------------------------------------
# 3. Descargar modelo SDXL 1.0 desde Hugging Face
# -----------------------------------------------------------------------------
echo "[3/6] Descargando modelo SDXL 1.0 desde Hugging Face..."

MODEL_DIR="$PROJECT_DIR/models/sdxl-base-1.0"
mkdir -p "$MODEL_DIR"

if [ ! -f "$MODEL_DIR/model_index.json" ]; then
    echo "  Descargando stabilityai/stable-diffusion-xl-base-1.0 (~7 GB)..."
    HF_TOKEN="${HF_TOKEN}" python3 -c "
from huggingface_hub import snapshot_download
snapshot_download(
    repo_id='stabilityai/stable-diffusion-xl-base-1.0',
    local_dir='$MODEL_DIR',
    local_dir_use_symlinks=False,
    token='$HF_TOKEN',
)
print('Descarga completada')
"
else
    echo "  Modelo SDXL 1.0 ya existe, saltando descarga."
fi

echo ""

# -----------------------------------------------------------------------------
# 3.5. Descargar IP-Adapter para SDXL (consistencia de personajes)
# -----------------------------------------------------------------------------
echo "[3.5/6] Descargando IP-Adapter para SDXL..."

IP_ADAPTER_DIR="$PROJECT_DIR/models/ip-adapter"
mkdir -p "$IP_ADAPTER_DIR"

IP_ADAPTER_FILE="$IP_ADAPTER_DIR/ip-adapter-plus_sdxl_vit-h.safetensors"
IMAGE_ENCODER_DIR="$IP_ADAPTER_DIR/image_encoder"

if [ ! -f "$IP_ADAPTER_FILE" ] || [ ! -f "$IMAGE_ENCODER_DIR/model.safetensors" ]; then
    echo "  Descargando IP-Adapter + image encoder (~1.5 GB)..."
    HF_TOKEN="${HF_TOKEN}" python3 -c "
from huggingface_hub import snapshot_download
snapshot_download(
    repo_id='h94/IP-Adapter',
    local_dir='$IP_ADAPTER_DIR',
    local_dir_use_symlinks=False,
    token='$HF_TOKEN',
    allow_patterns=[
        'sdxl_models/ip-adapter-plus_sdxl_vit-h.safetensors',
        'sdxl_models/image_encoder/*',
    ],
)
print('Descarga completada')
"

    # Mover el weight del IP-Adapter al directorio raíz
    if [ -f "$IP_ADAPTER_DIR/sdxl_models/ip-adapter-plus_sdxl_vit-h.safetensors" ]; then
        mv "$IP_ADAPTER_DIR/sdxl_models/ip-adapter-plus_sdxl_vit-h.safetensors" "$IP_ADAPTER_FILE"
    fi

    # Mover el image encoder a la subcarpeta image_encoder/
    if [ -d "$IP_ADAPTER_DIR/sdxl_models/image_encoder" ]; then
        mkdir -p "$IMAGE_ENCODER_DIR"
        mv "$IP_ADAPTER_DIR/sdxl_models/image_encoder"/* "$IMAGE_ENCODER_DIR/"
        rmdir "$IP_ADAPTER_DIR/sdxl_models/image_encoder" 2>/dev/null || true
    fi

    # Limpiar directorio sdxl_models si quedó vacío
    rmdir "$IP_ADAPTER_DIR/sdxl_models" 2>/dev/null || true

    echo "  IP-Adapter y image encoder listos."
else
    echo "  IP-Adapter ya existe, saltando descarga."
fi

echo ""

# -----------------------------------------------------------------------------
# 4. Crear directorios de trabajo
# -----------------------------------------------------------------------------
echo "[4/6] Creando directorios de trabajo..."

mkdir -p "$PROJECT_DIR/images/output"
mkdir -p "$PROJECT_DIR/images/input"
mkdir -p "$PROJECT_DIR/images/input/referencias"
mkdir -p "$PROJECT_DIR/models/lora"
mkdir -p "$PROJECT_DIR/scripts"
mkdir -p "$PROJECT_DIR/logs"

echo ""

# -----------------------------------------------------------------------------
# 5. Crear archivo .env si no existe
# -----------------------------------------------------------------------------
echo "[5/6] Configurando archivo .env..."

if [ ! -f "$PROJECT_DIR/.env" ]; then
    cat > "$PROJECT_DIR/.env" << ENVEOF
MODEL_PATH=$MODEL_DIR
IP_ADAPTER_PATH=$IP_ADAPTER_FILE
OUTPUT_DIR=$PROJECT_DIR/images/output
INPUT_DIR=$PROJECT_DIR/images/input
REFERENCIAS_DIR=$PROJECT_DIR/images/input/referencias
LORA_DIR=$PROJECT_DIR/models/lora
DEVICE=cuda
DTYPE=float16
HF_TOKEN=$HF_TOKEN
ENVEOF
    echo "  .env creado con rutas del proyecto"
else
    echo "  .env ya existe, sin cambios."
fi

echo ""

# -----------------------------------------------------------------------------
# 6. Resumen
# -----------------------------------------------------------------------------
echo "[6/6] Resumen de rutas..."

echo "  Modelo SDXL:    $MODEL_DIR"
echo "  IP-Adapter:     $IP_ADAPTER_FILE"
echo "  Salida:         $PROJECT_DIR/images/output"
echo "  Referencias:    $PROJECT_DIR/images/input/referencias"

echo ""
echo "============================================================"
echo "  CONFIGURACIÓN COMPLETADA — VULTR + SDXL 1.0 + IP-Adapter"
echo "============================================================"
echo ""
echo "Para generar imágenes de un personaje (sin referencia):"
echo "  python3 scripts/generate_sdxl.py P001 --views frontal,perfil,cuerpo_entero"
echo ""
echo "Para generar imágenes de un personaje (CON referencia visual vía IP-Adapter):"
echo "  python3 scripts/generate_sdxl.py P001 --views frontal,perfil,cuerpo_entero --reference images/input/referencias/lucas.jpg"
echo ""
echo "Primero sube tu imagen de referencia al VPS:"
echo "  scp -i tu_clave lucas.jpg ubuntu@139.84.216.23:/home/ubuntu/carbajones/images/input/referencias/"
echo ""
echo "Nota: Para acceder a la máquina, usa túnel SSH si es necesario."
echo ""
