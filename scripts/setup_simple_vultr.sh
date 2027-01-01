#!/usr/bin/env bash
###############################################################################
# setup_simple_vultr.sh — Configuración simplificada en Vultr A16 para FLUX.1 [dev]
#
# Uso:
#   bash scripts/setup_simple_vultr.sh
#
# Qué hace:
#   1. Instala dependencias básicas del sistema
#   2. Clona ComfyUI oficial (si no existe o está incompleto)
#   3. Crea entorno virtual Python e instala PyTorch CUDA + requirements
#   4. Instala huggingface_hub y verifica autenticación HF
#   5. Descarga modelo FLUX.1 [dev] desde Hugging Face
#   6. Crea directorios de trabajo y archivo .env
#
# Requisitos previos:
#   - Ubuntu 22.04/24.04 LTS con NVIDIA A16 (32 GB VRAM) y CUDA
#   - Acceso sudo
#   - Token de Hugging Face con acceso a FLUX.1-dev
###############################################################################
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$PROJECT_DIR"

echo "[1/7] Verificando requisitos mínimos..."
command -v nvidia-smi >/dev/null || { echo "ERROR: nvidia-smi no encontrado"; exit 1; }
command -v python3 >/dev/null || { echo "ERROR: python3 no encontrado"; exit 1; }

echo "[2/7] Instalando dependencias del sistema..."

# Esperar a que se liberen los locks de apt/dpkg (unattended-upgrades o otro apt-get pueden estar ejecutándose)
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
    echo "ERROR: No se pudieron liberar los locks de apt/dpkg después de 10 minutos. Intenta de nuevo más tarde."
    exit 1
fi

sudo apt-get update -y
sudo apt-get install -y python3 python3-pip python3-venv git curl

echo "[3/7] Verificando/descargando ComfyUI oficial..."
COMFYUI_DIR="$PROJECT_DIR/comfyui"
if [ ! -f "$COMFYUI_DIR/main.py" ]; then
    echo "  ComfyUI no encontrado o incompleto. Clonando..."
    rm -rf "$COMFYUI_DIR"
    git clone https://github.com/comfyanonymous/ComfyUI.git "$COMFYUI_DIR"
else
    echo "  ComfyUI ya existe, saltando descarga."
fi

echo "[4/7] Creando entorno virtual e instalando dependencias Python..."
cd "$COMFYUI_DIR"
if [ ! -d "venv" ]; then
    python3 -m venv venv
fi
# shellcheck disable=SC1091
source venv/bin/activate
pip install --upgrade pip
pip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu124
pip install -r requirements.txt

# Actualizar comfy_kitchen (dependencia crítica de ComfyUI para evitar errores de torch.library con PyTorch reciente)
pip install --upgrade comfy_kitchen 2>/dev/null || echo "  Advertencia: no se pudo actualizar comfy_kitchen."

echo "[5/7] Instalando huggingface_hub (con CLI)..."
pip install --upgrade "huggingface_hub[cli]"

# Configurar autenticación de Hugging Face (no interactivo para ejecución remota)
if [ -n "${HF_TOKEN:-}" ]; then
    mkdir -p "$HOME/.huggingface"
    echo "$HF_TOKEN" > "$HOME/.huggingface/token"
    chmod 600 "$HOME/.huggingface/token"
    echo "  Token de Hugging Face configurado desde variable HF_TOKEN"
elif [ -f "$HOME/.huggingface/token" ]; then
    echo "  Token de Hugging Face encontrado en $HOME/.huggingface/token"
else
    echo ""
    echo "================================================================"
    echo "  NECESITAS CONFIGURAR TU TOKEN DE HUGGING FACE"
    echo "================================================================"
    echo ""
    echo "Opción 1 (recomendado en máquina remata): export HF_TOKEN=tu_token"
    echo "Opción 2: huggingface-cli login"
    echo ""
    echo "Luego vuelve a ejecutar este script: bash scripts/setup_simple_vultr.sh"
    echo ""
    exit 1
fi

echo "[6/7] Descargando modelo FLUX.1 [dev]..."
MODEL_DIR="$PROJECT_DIR/models/flux1-dev"
mkdir -p "$MODEL_DIR"
if [ ! -f "$MODEL_DIR/flux1-dev.safetensors" ]; then
    python3 -c "
from huggingface_hub import snapshot_download
snapshot_download(
    repo_id='black-forest-labs/FLUX.1-dev',
    local_dir='$MODEL_DIR',
    local_dir_use_symlinks=False
)
print('Descarga completada')
"
else
    echo "  Modelo FLUX.1 dev ya existe, saltando descarga."
fi

echo "[7/7] Creando directorios de trabajo y .env..."
mkdir -p "$PROJECT_DIR/images/output"

cat > "$PROJECT_DIR/.env" << ENVEOF
COMFYUI_PATH=$COMFYUI_DIR
MODEL_PATH=$MODEL_DIR
OUTPUT_DIR=$PROJECT_DIR/images/output
COMFYUI_URL=http://127.0.0.1:8188
ENVEOF

echo ""
echo "================================================================"
echo "  CONFIGURACIÓN COMPLETADA — VULTR A16 + FLUX.1 dev"
echo "================================================================"
echo "  (v2: huggingface_hub con CLI verificado)"
echo ""
echo "Inicia ComfyUI:"
echo "  cd comfyui && source venv/bin/activate && python3 main.py --listen 127.0.0.1 --port 8188"
echo ""
echo "Luego abre http://localhost:8188 (vía túnel SSH)"