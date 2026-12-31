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
#   1. Lee el JSON del personaje en poc/poc-1-carbajones/personajes_json/<ID>.json
#   2. Construye el prompt maestro con las variables del personaje
#   3. Lee las rutas de fotos de referencia del campo fotos_referencias (separadas por |)
#   4. Genera las vistas solicitadas con SDXL 1.0 + IP-Adapter
#   5. Usa la referencia correspondiente para cada vista (frente→ref frente, perfil→ref perfil, etc.)
#   6. Guarda las imágenes en images/output/<ID>/
#   7. Guarda un archivo meta.json con metadatos de la generación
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
REFERENCIAS_DIR="${REFERENCIAS_DIR:-./images/input/referencias}"
DEVICE="${DEVICE:-cuda}"
DTYPE="${DTYPE:-float16}"

JSON_DIR="poc/poc-1-carbajones/personajes_json"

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
        --pose)      POSE="$2"; shift 2 ;;
        -*)          echo "Opción desconocida: $1"; exit 1 ;;
        *)           CHARACTER_ID="$1"; shift ;;
    esac
done

# Si no se especifica --pose, usar el pose_default del JSON
POSE="${POSE:-$POSE_DEFAULT}"

if [ -z "$CHARACTER_ID" ]; then
    echo "Uso: $0 <ID_PERSONAJE> [--views <vistas>] [--steps <n>]"
    echo ""
    echo "Vistas disponibles: frontal, perfil, cuerpo_entero, character_sheet"
    echo "Poses disponibles: frontal_neutral, perfil_izquierda, perfil_derecha, entrevista_escucha, entrevista_habla, entrevista_piensa, entrevista_asiente, entrevista_sonrisa, sentado_relax, de_pie_brazos_cruzados, caminando, manos_en_bolsillos"
    echo ""
    echo "Ejemplos:"
    echo "  $0 P001"
    echo "  $0 P001 --views frontal,perfil,cuerpo_entero"
    echo "  $0 P006 --views character_sheet --steps 25"
    echo "  $0 P002 --pose entrevista_escucha --views frontal"
    exit 1
fi

# -----------------------------------------------------------------------------
# Leer JSON del personaje
# -----------------------------------------------------------------------------
JSON_FILE="$JSON_DIR/${CHARACTER_ID}.json"

if [ ! -f "$JSON_FILE" ]; then
    echo "ERROR: No se encuentra el JSON del personaje: $JSON_FILE"
    echo "  Ejecuta primero: python3 scripts/csv_to_json.py"
    exit 1
fi

echo "Leyendo personaje: $JSON_FILE"

# Extraer campos del JSON usando python3 (más robusto que awk para JSON)
eval "$(python3 -c "
import json, sys

with open('$JSON_FILE', 'r', encoding='utf-8') as f:
    p = json.load(f)

# Imprimir variables de shell con escape apropiado
def shell_val(v):
    if v is None:
        return ''
    return str(v).replace(\"'\", \"'\\''\")

print(f\"ID='{shell_val(p.get('id',''))}\"\")
print(f\"NOMBRE='{shell_val(p.get('nombre',''))}\"\")
print(f\"GENERO='{shell_val(p.get('genero',''))}\"\")
print(f\"EDAD={p.get('edad',0)}\"\")
print(f\"GRUPO_EDAD='{shell_val(p.get('grupo_edad',''))}\"\")
print(f\"ETNIA_PELO='{shell_val(p.get('etnia_pelo',''))}\"\")
print(f\"ORIGEN='{shell_val(p.get('origen',''))}\"\")
print(f\"ALTURA={p.get('altura_m',0)}\"\")
print(f\"COMPLEXION='{shell_val(p.get('complexion',''))}\"\")
print(f\"OJOS='{shell_val(p.get('ojos',''))}\"\")
print(f\"ESTILO_PELO='{shell_val(p.get('estilo_pelo',''))}\"\")
print(f\"BARBA='{shell_val(p.get('barba',''))}\"\")
print(f\"RASGOS='{shell_val(p.get('rasgos_distintivos',''))}\"\")
print(f\"EXPRESION='{shell_val(p.get('expresion_default',''))}\"\")
print(f\"ROPA='{shell_val(p.get('ropa',''))}\"\")
print(f\"ACCESORIOS='{shell_val(p.get('accesorios',''))}\"\")
print(f\"VISTAS_SUGERIDAS='{shell_val(p.get('vistas_sugeridas',''))}\"\")
print(f\"FOTO_REFERENCIA='{shell_val(p.get('foto_referencia',''))}\"\")
print(f\"NOTAS='{shell_val(p.get('notas',''))}\"\")

refs = p.get('fotos_referencias') or ''
ref_parts = refs.split('|') if refs else []
REF_FRONTAL = ref_parts[0] if len(ref_parts) > 0 else ''
REF_PERFIL = ref_parts[1] if len(ref_parts) > 1 else ''
REF_CUERPO = ref_parts[2] if len(ref_parts) > 2 else ''
print(f\"REF_FRONTAL='{shell_val(REF_FRONTAL)}\"\")
print(f\"REF_PERFIL='{shell_val(REF_PERFIL)}\"\")
print(f\"REF_CUERPO='{shell_val(REF_CUERPO)}\"\")
print(f\"FOTOS_REFERENCIAS='{shell_val(refs)}\"\")
\")"

# -----------------------------------------------------------------------------
# Mostrar información del personaje
# -----------------------------------------------------------------------------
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
echo "  Mirada hacia:  $MIRADA_HACIA"
echo "  Pose por defecto: $POSE_DEFAULT"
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

prompt = '''Authentic 2D European comic book illustration, Franco-Belgian bande dessinée and Pachetoons-inspired editorial comic style. Natural human proportions with slightly stylized realistic comic anatomy, NOT chibi, NOT exaggerated big-head cartoon. Bold, confident black ink linework with delicate hand-drawn hatching, varied line weight, and subtle ink shading. Flat, rich vibrant colors with crisp, hard-edged cel shading, fine cross-hatching for texture, and subtle paper-like ink grain. Friendly, natural expressive facial features, realistic eye-to-head proportions, realistic human anatomy. Completely isolated on a 100% transparent background, no drop shadows, no scenery, no text, no borders.

View: $view
Subject: $GENERO, $EDAD years old, $ALTURA m tall, $COMPLEXION build, $ETNIA_PELO skin
Face & Hair: $ESTILO_PELO, ${BARBA:-no facial hair}, $OJOS eyes, $RASGOS, $EXPRESION, looking $MIRADA_HACIA, pose: $POSE
Outfit: $ROPA, ${ACCESORIOS:-no accessories}'''

negative = '''No background, no Indiana Jones fedora, no explorer jacket, no text, no watermarks, no realistic photo rendering, no 3D CGI, chibi, oversized head, giant cartoon eyes, baby proportions, toddlers, preschool cartoon style, toddler drawing, Pixar, Disney, 3D CGI, text, watermarks, frame, background scenery, drop shadow, white outline.'''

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

FIRST_OUTPUT=""

for view in "${VIEW_ARRAY[@]}"; do
    case "$view" in
        frontal)
            OUTPUT_FILE="$CHAR_OUTPUT_DIR/${ID}_frontal.png"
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
            if [ "$MIRADA_HACIA" = "izquierda" ]; then
                PROFILE_VIEW="strict left-side profile bust"
            elif [ "$MIRADA_HACIA" = "derecha" ]; then
                PROFILE_VIEW="strict right-side profile bust"
            else
                PROFILE_VIEW="strict left-side profile bust"
            fi
            generate_image "$PROFILE_VIEW" "$REF_TO_USE" "$OUTPUT_FILE" "$IP_ADAPTER_SCALE"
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
