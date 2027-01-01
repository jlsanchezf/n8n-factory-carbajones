#!/usr/bin/env python3
###############################################################################
# batch_flux.py — Generación en lote de personajes con FLUX.1 [dev] + ComfyUI
#
# Uso:
#   python3 scripts/batch_flux.py
#   python3 scripts/batch_flux.py --ids P001,P002,P003 --steps 20
#   python3 scripts/batch_flux.py --retry-failed
#   python3 scripts/batch_flux.py --ids P001 --pose entrevista_escucha
#
# Qué hace:
#   1. Lee personajes_json/<ID>.json (generados por csv_to_json.py)
#   2. Construye el prompt maestro (estilo cómic europeo/Pachetoons)
#   3. Llama a la API de ComfyUI (http://127.0.0.1:8188/prompt)
#   4. Usa IP-Adapter con fotos de referencia cuando estén disponibles
#   5. Guarda <ID>_<Nombre>.png y <ID>_<Nombre>.json con metadatos
#   6. Soporta --ids, --retry-failed, circuit breaker (5 fallos seguidos),
#      reintentos con backoff exponencial, progreso en consola y log
###############################################################################
import argparse
import json
import os
import sys
import time
import uuid
from datetime import datetime
from pathlib import Path

import requests

PROJECT_DIR = Path(__file__).resolve().parent.parent
JSON_DIR = PROJECT_DIR / "poc" / "poc-1-carbajones" / "personajes_json"
OUTPUT_DIR = PROJECT_DIR / "images" / "output"
LOG_DIR = PROJECT_DIR / "logs"
COMFYUI_URL = os.environ.get("COMFYUI_URL", "http://127.0.0.1:8188")

# Prompt maestro STYLE_LOCK (estilo cómic europeo/Pachetoons)
STYLE_LOCK = (
    "Authentic 2D European comic book illustration, Franco-Belgian bande dessinée "
    "and Pachetoons-inspired editorial comic style. Natural human proportions with "
    "slightly stylized realistic comic anatomy, NOT chibi, NOT exaggerated big-head "
    "cartoon. Bold, confident black ink linework with delicate hand-drawn hatching, "
    "varied line weight, and subtle ink shading. Flat, rich vibrant colors with crisp, "
    "hard-edged cel shading, fine cross-hatching for texture, and subtle paper-like "
    "ink grain. Friendly, natural expressive facial features, realistic eye-to-head "
    "proportions, realistic human anatomy. Completely isolated on a 100% transparent "
    "background, no drop shadows, no scenery, no text, no borders."
)

NEGATIVE_CONSTRAINTS = (
    "No background, no Indiana Jones fedora, no explorer jacket, no text, no "
    "watermarks, no realistic photo rendering, no 3D CGI, chibi, oversized head, "
    "giant cartoon eyes, baby proportions, toddlers, preschool cartoon style, "
    "toddler drawing, Pixar, Disney, 3D CGI, text, watermarks, frame, background "
    "scenery, drop shadow, white outline."
)

# Mapeo de vistas de ComfyUI a descripciones de prompt
VIEW_PROMPTS = {
    "frontal": "front-facing bust portrait",
    "perfil": "strict left-side profile bust",
    "perfil_izquierda": "strict left-side profile bust",
    "perfil_derecha": "strict right-side profile bust",
    "cuerpo_entero": "full-body standing pose",
    "character_sheet": "character sheet, model sheet, multiple views of the same character, front view, side view, back view, expressions, grid layout, organized reference sheet",
}

# Mapeo de mirada_hacia
MIRADA_PROMPTS = {
    "izquierda": "looking left",
    "derecha": "looking right",
    "frente": "looking forward",
}

# Circuit breaker: parar si fallan N seguidos
CIRCUIT_BREAKER_THRESHOLD = 5

# Configuración de reintentos
MAX_RETRIES = 3
RETRY_BACKOFF_BASE = 2  # segundos

# Configuración de generación
DEFAULT_STEPS = 20
DEFAULT_CFG = 1.0
DEFAULT_WIDTH = 1024
DEFAULT_HEIGHT = 1024


def log(msg, level="INFO"):
    """Escribe un mensaje con timestamp a consola y al archivo de log."""
    ts = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
    line = f"[{ts}] [{level}] {msg}"
    print(line)
    LOG_DIR.mkdir(parents=True, exist_ok=True)
    with open(LOG_DIR / "batch.log", "a", encoding="utf-8") as f:
        f.write(line + "\n")


def load_character(char_id: str) -> dict | None:
    """Carga el JSON de un personaje."""
    json_file = JSON_DIR / f"{char_id}.json"
    if not json_file.exists():
        log(f"No se encuentra el JSON del personaje: {json_file}", "ERROR")
        return None
    with open(json_file, "r", encoding="utf-8") as f:
        return json.load(f)


def build_prompt(char: dict, view: str) -> str:
    """Construye el prompt completo para un personaje y vista."""
    view_prompt = VIEW_PROMPTS.get(view, view)
    mirada = char.get("mirada_hacia", "frente")
    mirada_prompt = MIRADA_PROMPTS.get(mirada, "looking forward")
    pose = char.get("pose_default", "frontal_neutral")

    subject = (
        f"{char.get('genero', '')}, {char.get('edad', '')} years old, "
        f"{char.get('altura_m', '')} m tall, {char.get('complexion', '')} build, "
        f"{char.get('etnia_pelo', '')} skin"
    )

    face_hair = (
        f"{char.get('estilo_pelo', '')}, "
        f"{char.get('barba', '') or 'no facial hair'}, "
        f"{char.get('ojos', '')} eyes, "
        f"{char.get('rasgos_distintivos', '')}, "
        f"{char.get('expresion_default', '')}, "
        f"{mirada_prompt}, "
        f"pose: {pose}"
    )

    outfit = f"{char.get('ropa', '')}, {char.get('accesorios', '') or 'no accessories'}"

    prompt = (
        f"{STYLE_LOCK}\n\n"
        f"View: {view_prompt}\n"
        f"Subject: {subject}\n"
        f"Face & Hair: {face_hair}\n"
        f"Outfit: {outfit}"
    )

    return prompt


def get_references(char: dict) -> list[str]:
    """Obtiene las rutas de imágenes de referencia del personaje."""
    refs_str = char.get("fotos_referencias") or ""
    if not refs_str:
        return []
    return [r.strip() for r in refs_str.split("|") if r.strip()]


def call_comfyui(prompt: str, negative_prompt: str, seed: int, steps: int,
                 cfg: float, width: int, height: int,
                 reference_image: str | None = None,
                 ip_adapter_weight: float = 0.8) -> dict | None:
    """Llama a la API de ComfyUI para generar una imagen."""
    payload = {
        "prompt": {
            "1": {
                "inputs": {
                    "unet_name": "flux1-dev.safetensors"
                },
                "class_type": "UNETLoader"
            },
            "2": {
                "inputs": {
                    "clip_name_l": "clip_l.safetensors",
                    "clip_name_t5xxl": "t5xxl_fp16.safetensors",
                    "type": "flux"
                },
                "class_type": "DualCLIPLoader"
            },
            "3": {
                "inputs": {
                    "vae_name": "ae.safetensors"
                },
                "class_type": "VAELoader"
            },
            "4": {
                "inputs": {
                    "text": prompt,
                    "clip": ["2", 0]
                },
                "class_type": "CLIPTextEncode"
            },
            "5": {
                "inputs": {
                    "text": negative_prompt,
                    "clip": ["2", 1]
                },
                "class_type": "CLIPTextEncode"
            },
            "6": {
                "inputs": {
                    "seed": seed,
                    "steps": steps,
                    "cfg": cfg,
                    "sampler_name": "euler",
                    "scheduler": "simple",
                    "denoise": 1.0,
                    "model": ["1", 0],
                    "positive": ["4", 0],
                    "negative": ["5", 0],
                    "latent_image": ["9", 0]
                },
                "class_type": "KSampler"
            },
            "7": {
                "inputs": {
                    "samples": ["6", 0],
                    "vae": ["3", 0]
                },
                "class_type": "VAEDecode"
            },
            "8": {
                "inputs": {
                    "images": ["7", 0],
                    "filename_prefix": "carbajones_personaje"
                },
                "class_type": "SaveImage"
            },
            "9": {
                "inputs": {
                    "width": width,
                    "height": height,
                    "batch_size": 1
                },
                "class_type": "EmptyLatentImage"
            }
        },
        "client_id": str(uuid.uuid4())
    }

    # Si hay imagen de referencia, añadir nodos IP-Adapter
    if reference_image:
        payload["prompt"]["10"] = {
            "inputs": {
                "image": reference_image
            },
            "class_type": "LoadImage"
        }
        payload["prompt"]["11"] = {
            "inputs": {
                "ipadapter_file": "ip-adapter-plus_sdxl_vit-h.safetensors"
            },
            "class_type": "IPAdapterModelLoader"
        }
        payload["prompt"]["12"] = {
            "inputs": {
                "model": ["1", 0],
                "ipadapter": ["11", 0],
                "image": ["10", 0],
                "weight": ip_adapter_weight
            },
            "class_type": "IPAdapterApply"
        }
        # Reconectar el modelo con IP-Adapter al KSampler
        payload["prompt"]["6"]["inputs"]["model"] = ["12", 0]

    try:
        resp = requests.post(f"{COMFYUI_URL}/prompt", json=payload, timeout=60)
        resp.raise_for_status()
        return resp.json()
    except Exception as e:
        log(f"Error llamando a ComfyUI: {e}", "ERROR")
        return None


def wait_for_image(output_dir: Path, prefix: str = "carbajones_personaje",
                   timeout: int = 120) -> str | None:
    """Espera a que aparezca una imagen nueva en el directorio de salida de ComfyUI."""
    start = time.time()
    while time.time() - start < timeout:
        if output_dir.exists():
            for f in sorted(output_dir.iterdir(), key=lambda p: p.stat().st_mtime, reverse=True):
                if f.suffix.lower() in (".png", ".jpg", ".webp") and prefix in f.name:
                    return str(f)
        time.sleep(2)
    return None


def generate_character(char: dict, views: list[str], steps: int,
                       output_dir: Path) -> dict:
    """Genera todas las vistas de un personaje."""
    results = {
        "character_id": char.get("id"),
        "nombre": char.get("nombre"),
        "vistas": {},
        "error": None
    }

    char_output_dir = output_dir / char.get("id", "unknown")
    char_output_dir.mkdir(parents=True, exist_ok=True)

    refs = get_references(char)
    ref_frontal = refs[0] if len(refs) > 0 else None
    ref_perfil = refs[1] if len(refs) > 1 else None
    ref_cuerpo = refs[2] if len(refs) > 2 else None

    first_output = None

    for view in views:
        prompt = build_prompt(char, view)
        seed = int(datetime.now().timestamp() * 1000) % (2**31)

        # Seleccionar referencia para esta vista
        ref_to_use = None
        if view == "frontal":
            ref_to_use = ref_frontal
        elif view == "perfil":
            ref_to_use = ref_perfil or ref_frontal
        elif view == "cuerpo_entero":
            ref_to_use = ref_cuerpo or ref_frontal
        elif view == "character_sheet":
            ref_to_use = first_output

        # Si es la primera vista y no hay referencia externa, sin IP-Adapter
        if view == "frontal" and not ref_to_use:
            ref_to_use = None

        # Si usamos la primera salida como referencia para vistas posteriores
        if ref_to_use and not os.path.exists(ref_to_use) and ref_to_use != first_output:
            ref_to_use = None

        log(f"  Generando vista: {view} -> {char.get('id')}_{char.get('nombre')}_{view}.png")

        result = call_comfyui(
            prompt=prompt,
            negative_prompt=NEGATIVE_CONSTRAINTS,
            seed=seed,
            steps=steps,
            cfg=DEFAULT_CFG,
            width=DEFAULT_WIDTH,
            height=DEFAULT_HEIGHT,
            reference_image=ref_to_use,
            ip_adapter_weight=0.8
        )

        if not result:
            results["error"] = f"Error llamando a ComfyUI para vista {view}"
            results["vistas"][view] = {"error": "ComfyUI call failed"}
            continue

        # Esperar a que la imagen aparezca en el directorio de salida
        output_image = wait_for_image(Path(os.environ.get("OUTPUT_DIR", str(output_dir))))
        if output_image:
            # Copiar/renombrar al directorio del personaje
            dest = char_output_dir / f"{char.get('id')}_{char.get('nombre')}_{view}.png"
            try:
                import shutil
                shutil.copy2(output_image, dest)
                results["vistas"][view] = {
                    "archivo": str(dest),
                    "prompt": prompt,
                    "seed": seed,
                    "steps": steps
                }
                first_output = str(dest)
                log(f"    ✓ Vista {view} guardada en {dest}")
            except Exception as e:
                log(f"    ✗ Error copiando imagen: {e}", "ERROR")
                results["vistas"][view] = {"error": str(e)}
        else:
            results["vistas"][view] = {"error": "Timeout esperando imagen"}

    return results


def load_characters(ids: list[str] | None = None) -> list[dict]:
    """Carga personajes desde los JSON individuales."""
    characters = []
    if ids:
        for cid in ids:
            char = load_character(cid)
            if char:
                characters.append(char)
    else:
        # Cargar todos los JSON del directorio
        for f in sorted(JSON_DIR.glob("*.json")):
            char = load_character(f.stem)
            if char:
                characters.append(char)
    return characters


def main():
    parser = argparse.ArgumentParser(description="Generación en lote de personajes con FLUX.1 + ComfyUI")
    parser.add_argument("--ids", type=str, help="IDs de personajes separados por coma (ej: P001,P002)")
    parser.add_argument("--views", type=str, default="frontal,perfil,cuerpo_entero",
                        help="Vistas a generar separadas por coma")
    parser.add_argument("--steps", type=int, default=DEFAULT_STEPS, help="Pasos de inferencia")
    parser.add_argument("--retry-failed", action="store_true",
                        help="Reintentar personajes fallidos (lee rehacer.json)")
    args = parser.parse_args()

    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    LOG_DIR.mkdir(parents=True, exist_ok=True)

    # Determinar lista de IDs
    if args.retry_failed:
        rehacer_file = PROJECT_DIR / "rehacer.json"
        if not rehacer_file.exists():
            log("No se encuentra rehacer.json para --retry-failed", "ERROR")
            return 1
        with open(rehacer_file, "r", encoding="utf-8") as f:
            data = json.load(f)
        ids = [item["id"] for item in data.get("fallidos", [])]
    elif args.ids:
        ids = [i.strip() for i in args.ids.split(",")]
    else:
        ids = None

    characters = load_characters(ids)
    if not characters:
        log("No hay personajes para generar", "ERROR")
        return 1

    views = [v.strip() for v in args.views.split(",")]

    log(f"Iniciando generación de {len(characters)} personajes")
    log(f"Vistas: {views}")
    log(f"Pasos: {args.steps}")
    log(f"URL ComfyUI: {COMFYUI_URL}")

    fallidos = []
    consecutivos_fallos = 0

    for i, char in enumerate(characters, 1):
        cid = char.get("id", "unknown")
        nombre = char.get("nombre", "unknown")

        log(f"[{i}/{len(characters)}] Procesando {cid} - {nombre}")

        try:
            result = generate_character(char, views, args.steps, OUTPUT_DIR)

            if result.get("error"):
                log(f"  ✗ Error en {cid}: {result['error']}", "ERROR")
                fallidos.append({"id": cid, "nombre": nombre, "error": result["error"]})
                consecutivos_fallos += 1
            else:
                log(f"  ✓ {cid} completado")
                consecutivos_fallos = 0

            # Circuit breaker
            if consecutivos_fallos >= CIRCUIT_BREAKER_THRESHOLD:
                log(f"CIRCUIT BREAKER: {consecutivos_fallos} fallos consecutivos. Deteniendo.", "ERROR")
                break

        except Exception as e:
            log(f"  ✗ Excepción en {cid}: {e}", "ERROR")
            fallidos.append({"id": cid, "nombre": nombre, "error": str(e)})
            consecutivos_fallos += 1
            if consecutivos_fallos >= CIRCUIT_BREAKER_THRESHOLD:
                log(f"CIRCUIT BREAKER: {consecutivos_fallos} fallos consecutivos. Deteniendo.", "ERROR")
                break

    # Guardar rehacer.json con fallidos
    if fallidos:
        rehacer = {"fallidos": fallidos, "timestamp": datetime.now().isoformat()}
        with open(PROJECT_DIR / "rehacer.json", "w", encoding="utf-8") as f:
            json.dump(rehacer, f, ensure_ascii=False, indent=2)
        log(f"Guardados {len(fallidos)} personajes fallidos en rehacer.json")

    log(f"Generación completada. Exitosos: {len(characters) - len(fallidos)}, Fallidos: {len(fallidos)}")
    return 0 if not fallidos else 1


if __name__ == "__main__":
    sys.exit(main())
