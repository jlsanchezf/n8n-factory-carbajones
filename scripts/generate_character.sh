#!/usr/bin/env bash
###############################################################################
# generate_character.sh — Generación de imágenes de un personaje por ID
#
# Uso:
#   bash scripts/generate_character.sh <ID_PERSONAJE> [--views <vistas>] [--steps <n>]
#
# Ejemplos:
#   bash scripts/generate_character.sh P001
#   bash scripts/generate_character.sh P001 --views frontal,perfil,cuerpo_entero,character_sheet
#   bash scripts/generate_character.sh P006 --views frontal,perfil,cuerpo_entero --steps 25
#
# Qué hace:
#   1. Lee el CSV de personajes (poc/poc-1-carbajones/personajes_plantilla_unicos.csv)
#   2. Busca el personaje por ID
#   3. Lee las rutas de fotos de referencia (columna fotos_referencias, separadas por |)
#   4. Construye el prompt maestro con las variables del personaje
#   5. Genera las vistas solicitadas con SDXL 1.0 + IP-Adapter
#   6. Usa la referencia correspondiente para cada vista (frente→ref frente, perfil→ref perfil, etc.)
#   7. Guarda las imágenes en images/output/<ID>/
#   8. Guarda un archivo meta.json con metadatos de la generación
###############################################################################
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$PROJECT_DIR"

# -----------------------------------------------------------------------------
# Activar entorno virtual
# -----------------------------------------------------------------------------
if [ ! -d "venv" ]; then
    echo "ERROR: Entorno virtual no encontrado. Ejecuta primero scripts/setup_vultr.sh"
    exit 1
fi
# shellcheck disable=SC1090
source venv/bin/activate

# -----------------------------------------------------------------------------
# Cargar variables de entorno
# -----------------------------------------------------------------------------
if [ -f ".env" ]; then
    set -a
    . .env
    set +a
else
    echo "ERROR: Archivo .env no encontrado. Ejecuta primero scripts/setup_vultr.sh"
    exit 1
fi

MODEL_PATH="${MODEL_PATH:-./models/sdxl-base-1.0}"
IP_ADAPTER_PATH="${IP_ADAPTER_PATH:-./models/ip-adapter/ip-adapter-plus_sdxl_vit-h.safetensors}"
OUTPUT_DIR="${OUTPUT_DIR:-./images/output}"
INPUT_DIR="${INPUT_DIR:-./images/input}"
REFERENCIAS_DIR="${REFERENCIAS_DIR:-./images/input/referencias}"
LORA_DIR="${LORA_DIR:-./models/lora}"
DEVICE="${DEVICE:-cuda}"
DTYPE="${DTYPE:-float16}"

CSV_FILE="poc/poc-1-carbajones/personajes_plantilla_unicos.csv"

# -----------------------------------------------------------------------------
# Parsear argumentos
# -----------------------------------------------------------------------------
CHARACTER_ID=""
VIEWS="frontal,perfil,cuerpo_entero,character_sheet"
STEPS="30"
GUIDANCE_SCALE="7.5"
IP_ADAPTER_SCALE="0.8"

while [[ $# -gt 0 ]]; do
    case "$1" in
        --views)     VIEWS="$2"; shift 2 ;;
        --steps)     STEPS="$2"; shift 2 ;;
        --guidance-scale) GUIDANCE_SCALE="$2"; shift 2 ;;
        --ip-adapter-scale) IP_ADAPTER_SCALE="$2"; shift 2 ;;
        -*)          echo "Opción desconocida: $1"; exit 1 ;;
        *)           CHARACTER_ID="$1"; shift ;;
    esac
done

if [ -z "$CHARACTER_ID" ]; then
    echo "Uso: $0 <ID_PERSONAJE> [--views <vistas>] [--steps <n>]"
    echo ""
    echo "Vistas disponibles: frontal, perfil, cuerpo_entero, character_sheet"
    echo ""
    echo "Ejemplos:"
    echo "  $0 P001"
    echo "  $0 P001 --views frontal,perfil,cuerpo_entero"
    echo "  $0 P006 --views character_sheet --steps 25"
    exit 1
fi

# -----------------------------------------------------------------------------
# Verificar CSV
# -----------------------------------------------------------------------------
if [ ! -f "$CSV_FILE" ]; then
    echo "ERROR: No se encuentra el CSV de personajes: $CSV_FILE"
    exit 1
fi

# -----------------------------------------------------------------------------
# Buscar el personaje en el CSV (usando awk para manejar el ID en primera columna)
# -----------------------------------------------------------------------------
echo "Buscando personaje $CHARACTER_ID en $CSV_FILE..."

CHARACTER_LINE=$(grep -i "^${CHARACTER_ID}," "$CSV_FILE" || true)

if [ -z "$CHARACTER_LINE" ]; then
    echo "ERROR: Personaje '$CHARACTER_ID' no encontrado en $CSV_FILE"
    exit 1
fi

echo "Personaje encontrado."

# -----------------------------------------------------------------------------
# Extraer campos del CSV (20 columnas, separados por coma)
# Columnas: id,nombre,genero,edad,grupo_edad,etnia_pelo,origen,altura_m,complexion,
#           ojos,estilo_pelo,barba,rasgos_distintivos,expresion_default,ropa,
#           accesorios,vistas_sugeridas,foto_referencia,notas,fotos_referencias
# -----------------------------------------------------------------------------
ID=$(echo "$CHARACTER_LINE" | awk -F',' '{print $1}')
NOMBRE=$(echo "$CHARACTER_LINE" | awk -F',' '{print $2}')
GENERO=$(echo "$CHARACTER_LINE" | awk -F',' '{print $3}')
EDAD=$(echo "$CHARACTER_LINE" | awk -F',' '{print $4}')
GRUPO_EDAD=$(echo "$CHARACTER_LINE" | awk -F',' '{print $5}')
ETNIA_PELO=$(echo "$CHARACTER_LINE" | awk -F',' '{print $6}')
ORIGEN=$(echo "$CHARACTER_LINE" | awk -F',' '{print $7}')
ALTURA=$(echo "$CHARACTER_LINE" | awk -F',' '{print $8}')
COMPLEXION=$(echo "$CHARACTER_LINE" | awk -F',' '{print $9}')
OJOS=$(echo "$CHARACTER_LINE" | awk -F',' '{print $10}')
ESTILO_PELO=$(echo "$CHARACTER_LINE" | awk -F',' '{print $11}')
BARBA=$(echo "$CHARACTER_LINE" | awk -F',' '{print $12}')
RASGOS=$(echo "$CHARACTER_LINE" | awk -F',' '{print $13}')
EXPRESION=$(echo "$CHARACTER_LINE" | awk -F',' '{print $14}')
ROPA=$(echo "$CHARACTER_LINE" | awk -F',' '{print $15}')
ACCESORIOS=$(echo "$CHARACTER_LINE" | awk -F',' '{print $16}')
VISTAS_SUGERIDAS=$(echo "$CHARACTER_LINE" | awk -F',' '{print $17}')
FOTO_REFERENCIA=$(echo "$CHARACTER_LINE" | awk -F',' '{print $18}')
NOTAS=$(echo "$CHARACTER_LINE" | awk -F',' '{print $19}')
FOTOS_REFERENCIAS=$(echo "$CHARACTER_LINE" | awk -F',' '{print $20}')

# Procesar fotos de referencia (separadas por |)
REF_FRONTAL=""
REF_PERFIL=""
REF_CUERPO=""
if [ -n "$FOTOS_REFERENCIAS" ]; then
    IFS='|' read -ra REF_ARRAY <<< "$FOTOS_REFERENCIAS"
    for i in "${!REF_ARRAY[@]}"; do
        ref_path="${REF_ARRAY[$i]}"
        case $i in
            0) REF_FRONTAL="$ref_path" ;;
            1) REF_PERFIL="$ref_path" ;;
            2) REF_CUERPO="$ref_path" ;;
        esac
    done
fi

echo "============================================================"
echo "  PERSONAJE: $NOMBRE ($ID)"
echo "============================================================"
echo "  Género:        $GENERO"
echo "  Edad:          $EDAD ($GRUPO_EDAD)"
echo "  Etnia/pelo:    $ETNIA_PELO"
echo "  Origen:        $ORIGEN"
echo "  Altura:        $ALTURA m"
echo "  Complexión:    $COMPLEXION"
echo "  Ojos:          $OJOS"
echo "  Pelo:          $ESTILO_PELO"
echo "  Barba:         ${BARBA:-ninguna}"
echo "  Rasgos:        $RASGOS"
echo "  Expresión:     $EXPRESION"
echo "  Ropa:          $ROPA"
echo "  Accesorios:    ${ACCESORIOS:-ninguno}"
echo "  Foto ref CSV:  $FOTO_REFERENCIA"
echo "  Ref frontal:   ${REF_FRONTAL:-ninguna}"
echo "  Ref perfil:    ${REF_PERFIL:-ninguna}"
echo "  Ref cuerpo:    ${REF_CUERPO:-ninguna}"
echo "  Notas:         $NOTAS"
echo "============================================================"
echo ""

# -----------------------------------------------------------------------------
# Crear directorio de salida para este personaje
# -----------------------------------------------------------------------------
CHAR_OUTPUT_DIR="$OUTPUT_DIR/$ID"
mkdir -p "$CHAR_OUTPUT_DIR"

# -----------------------------------------------------------------------------
# Función para generar una imagen con SDXL + IP-Adapter opcional
# -----------------------------------------------------------------------------
generate_image() {
    local view="$1"
    local ref_image="$2"
    local output_file="$3"
    local ip_scale="${4:-0.0}"

    echo "  Generando vista: $view -> $output_file"

    python3 -c "
import sys
import torch
from diffusers import DiffusionPipeline, StableDiffusionXLIPAdapterPipeline
from diffusers.utils import load_image

model_path = '$MODEL_PATH'
ip_adapter_path = '$IP_ADAPTER_PATH'
device = '$DEVICE'
dtype = torch.float16 if '$DTYPE' == 'float16' else torch.float32

prompt = '''2D comic cartoon illustration, Pachetoons-inspired style. Bold black ink outlines with clean, confident linework and subtle hatching for texture. Flat vibrant colors with crisp cel-shading (hard shadows, minimal soft gradients). Expressive, friendly facial features, slightly exaggerated natural proportions, warm skin tones. Isolated on a pure transparent background, no scenery, no text, no drop shadow.

View: $view
Subject: $GENERO, $EDAD years old, $ALTURA m tall, $COMPLEXION build, $ETNIA_PELO skin
Face & Hair: $ESTILO_PELO, ${BARBA:-no facial hair}, $OJOS eyes, $RASGOS, $EXPRESION
Outfit: $ROPA, ${ACCESORIOS:-no accessories}'''

negative = '''No background, no Indiana Jones fedora, no explorer jacket, no text, no watermarks, no realistic photo rendering, no 3D CGI.'''

# Usar IP-Adapter si hay imagen de referencia
if '$ref_image' != 'none':
    import os
    if os.path.exists('$ref_image'):
        print('  Usando IP-Adapter con referencia: $ref_image')
        pipe = StableDiffusionXLIPAdapterPipeline.from_pretrained(
            model_path,
            torch_dtype=dtype,
            use_safetensors=True,
            variant='fp16' if '$DTYPE' == 'float16' else None
        ).to(device)
        pipe.load_ip_adapter(ip_adapter_path)
        ref_img = load_image('$ref_image')
        image = pipe(
            prompt=prompt,
            negative_prompt=negative,
            ip_adapter_image=ref_img,
            ip_adapter_scale=$ip_scale,
            num_inference_steps=$STEPS,
            guidance_scale=$GUIDANCE_SCALE,
            width=1024,
            height=1024
        ).images[0]
    else:
        print('  Referencia no encontrada: $ref_image (generando sin IP-Adapter)')
        pipe = DiffusionPipeline.from_pretrained(
            model_path,
            torch_dtype=dtype,
            use_safetensors=True,
            variant='fp16' if '$DTYPE' == 'float16' else None
        ).to(device)
        image = pipe(
            prompt=prompt,
            negative_prompt=negative,
            num_inference_steps=$STEPS,
            guidance_scale=$GUIDANCE_SCALE,
            width=1024,
            height=1024
        ).images[0]
else:
    print('  Generación sin referencia (texto únicamente)')
    pipe = DiffusionPipeline.from_pretrained(
        model_path,
        torch_dtype=dtype,
        use_safetensors=True,
        variant='fp16' if '$DTYPE' == 'float16' else None
    ).to(device)
    image = pipe(
        prompt=prompt,
        negative_prompt=negative,
        num_inference_steps=$STEPS,
        guidance_scale=$GUIDANCE_SCALE,
        width=1024,
        height=1024
    ).images[0]

image.save('$output_file')
print('  Guardado: $output_file')
"

    if [ $? -eq 0 ]; then
        echo "  ✓ Vista $view completada"
    else
        echo "  ✗ Error generando vista $view"
        return 1
    fi
}

# -----------------------------------------------------------------------------
# Generar las vistas solicitadas
# -----------------------------------------------------------------------------
IFS=',' read -ra VIEW_ARRAY <<< "$VIEWS"

# Primera imagen generada se usará como referencia para las vistas posteriores
# si no hay referencia específica para esa vista
FIRST_OUTPUT=""

for view in "${VIEW_ARRAY[@]}"; do
    case "$view" in
        frontal)
            OUTPUT_FILE="$CHAR_OUTPUT_DIR/${ID}_frontal.png"
            # Usar referencia de frente si existe, si no la primera referencia disponible
            REF_TO_USE="${REF_FRONTAL:-none}"
            if [ "$REF_TO_USE" = "none" ] && [ -n "$REF_PERFIL" ]; then
                REF_TO_USE="$REF_PERFIL"
            fi
            if [ "$REF_TO_USE" = "none" ] && [ -n "$REF_CUERPO" ]; then
                REF_TO_USE="$REF_CUERPO"
            fi

            if [ -z "$FIRST_OUTPUT" ]; then
                generate_image "front-facing bust portrait" "$REF_TO_USE" "$OUTPUT_FILE" "0.0"
                FIRST_OUTPUT="$OUTPUT_FILE"
            else
                generate_image "front-facing bust portrait" "$FIRST_OUTPUT" "$OUTPUT_FILE" "$IP_ADAPTER_SCALE"
            fi
            ;;
        perfil)
            OUTPUT_FILE="$CHAR_OUTPUT_DIR/${ID}_perfil.png"
            REF_TO_USE="${REF_PERFIL:-none}"
            if [ "$REF_TO_USE" = "none" ] && [ -n "$REF_FRONTAL" ]; then
                REF_TO_USE="$REF_FRONTAL"
            fi
            generate_image "strict left-side profile bust" "$REF_TO_USE" "$OUTPUT_FILE" "$IP_ADAPTER_SCALE"
            ;;
        cuerpo_entero)
            OUTPUT_FILE="$CHAR_OUTPUT_DIR/${ID}_cuerpo_entero.png"
            REF_TO_USE="${REF_CUERPO:-none}"
            if [ "$REF_TO_USE" = "none" ] && [ -n "$REF_FRONTAL" ]; then
                REF_TO_USE="$REF_FRONTAL"
            fi
            generate_image "full-body standing pose" "$REF_TO_USE" "$OUTPUT_FILE" "$IP_ADAPTER_SCALE"
            ;;
        character_sheet)
            OUTPUT_FILE="$CHAR_OUTPUT_DIR/${ID}_character_sheet.png"
            generate_image "character sheet, model sheet, multiple views of the same character, front view, side view, back view, expressions, grid layout, organized reference sheet" "$FIRST_OUTPUT" "$OUTPUT_FILE" "$IP_ADAPTER_SCALE"
            ;;
        *)
            echo "  Venta desconocida: $view, saltando..."
            ;;
    esac
done

# -----------------------------------------------------------------------------
# Generar meta.json con metadatos
# -----------------------------------------------------------------------------
META_FILE="$CHAR_OUTPUT_DIR/meta.json"
python3 -c "
import json, datetime, os

refs = {}
if '$REF_FRONTAL' != '': refs['frontal'] = '$REF_FRONTAL'
if '$REF_PERFIL' != '': refs['perfil'] = '$REF_PERFIL'
if '$REF_CUERPO' != '': refs['cuerpo_entero'] = '$REF_CUERPO'

meta = {
    'character_id': '$ID',
    'nombre': '$NOMBRE',
    'genero': '$GENERO',
    'edad': $EDAD,
    'grupo_edad': '$GRUPO_EDAD',
    'etnia_pelo': '$ETNIA_PELO',
    'origen': '$ORIGEN',
    'altura_m': $ALTURA,
    'complexion': '$COMPLEXION',
    'ojos': '$OJOS',
    'estilo_pelo': '$ESTILO_PELO',
    'barba': '${BARBA:-}',
    'rasgos_distintivos': '$RASGOS',
    'expresion_default': '$EXPRESION',
    'ropa': '$ROPA',
    'accesorios': '${ACCESORIOS:-}',
    'foto_referencia': '$FOTO_REFERENCIA',
    'fotos_referencias': '$FOTOS_REFERENCIAS',
    'referencias_usadas': refs,
    'notas': '$NOTAS',
    'modelo_usado': 'stabilityai/stable-diffusion-xl-base-1.0',
    'ip_adapter_usado': true,
    'pasos': $STEPS,
    'guidance_scale': $GUIDANCE_SCALE,
    'ip_adapter_scale': $IP_ADAPTER_SCALE,
    'vistas_generadas': '$VIEWS',
    'fecha_generacion': datetime.datetime.now().isoformat(),
    'archivos': {
        'frontal': '${ID}_frontal.png' if 'frontal' in '$VIEWS' else None,
        'perfil': '${ID}_perfil.png' if 'perfil' in '$VIEWS' else None,
        'cuerpo_entero': '${ID}_cuerpo_entero.png' if 'cuerpo_entero' in '$VIEWS' else None,
        'character_sheet': '${ID}_character_sheet.png' if 'character_sheet' in '$VIEWS' else None
    }
}

with open('$META_FILE', 'w', encoding='utf-8') as f:
    json.dump(meta, f, ensure_ascii=False, indent=2)

print('Meta guardado: $META_FILE')
"

echo ""
echo "============================================================"
echo "  GENERACIÓN COMPLETADA PARA $NOMBRE ($ID)"
echo "============================================================"
echo "  Directorio de salida: $CHAR_OUTPUT_DIR"
echo "  Archivos generados:"
ls -la "$CHAR_OUTPUT_DIR/" 2>/dev/null | grep -v '^total' | awk '{print "    " $NF}'
echo ""
