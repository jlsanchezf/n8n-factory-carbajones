#!/usr/bin/env python3
###############################################################################
# batch_flux.py — Generación en lote de personajes con FLUX.1 [dev] + ComfyUI
#
# Uso:
#   python3 scripts/batch_flux.py
#   python3 scripts/batch_flux.py --ids P001,P002,P003 --steps 20
#
# Qué hace:
#   1. Lee personajes_json/<ID>.json
#   2. Construye el prompt maestro (estilo cómic europeo/Pachetoons)
#   3. Llama a la API de ComfyUI (http://127.0.0.1:8188/prompt)
#   4. Guarda resultados en images/output/<ID>.json
###############################################################################
import argparse
import json
import os
import time
import uuid
from datetime import datetime
from pathlib import Path

import requests

PROJECT_DIR = Path(__file__).resolve().parent.parent
JSON_DIR = PROJECT_DIR / "poc" / "poc-1-carbajones" / "personajes_json"
OUTPUT_DIR = PROJECT_DIR / "images" / "output"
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
    "No background, no text, no watermarks, no realistic photo rendering, no 3D CGI, "
    "chibi, oversized head, giant cartoon eyes, baby proportions, Pixar, Disney, "
    "frame, background scenery, drop shadow, white outline."
)

VIEW_PROMPTS = {
    "frontal": "front-facing bust portrait",
    "perfil": "strict left-side profile bust",
    "cuerpo_entero": "full-body standing pose",
}

DEFAULT_STEPS = 20
DEFAULT_WIDTH = 1024
DEFAULT_HEIGHT = 1024


def log(msg):
    print(f"[{datetime.now():%H:%M:%S}] {msg}")


def load_character(char_id: str) -> dict | None:
    """Carga el JSON de un personaje."""
    json_file = JSON_DIR / f"{char_id}.json"
    if not json_file.exists():
        log(f"No se encuentra {json_file}")
        return None
    with open(json_file, "r", encoding="utf-8") as f:
        return json.load(f)


def build_prompt(char: dict, view: str) -> str:
    """Construye el prompt completo para un personaje y vista."""
    view_prompt = VIEW_PROMPTS.get(view, view)
    subject = (
        f"{char.get('genero', '')}, {char.get('edad', '')} años, "
        f"{char.get('estilo_pelo', '')}, {char.get('ropa', '')}"
    )
    prompt = (
        f"{STYLE_LOCK}\n\n"
        f"View: {view_prompt}\n"
        f"Subject: {subject}\n"
        f"Expression: {char.get('expresion_default', '')}"
    )
    return prompt


def call_comfyui(prompt: str, negative: str, seed: int, steps: int,
                 width: int, height: int) -> str | None:
    """Llama a ComfyUI y devuelve el prompt_id."""
    payload = {
        "prompt": {
            "1": {"inputs": {"unet_name": "flux1-dev.safetensors"}, "class_type": "UNETLoader"},
            "2": {"inputs": {"clip_name_l": "clip_l.safetensors", "clip_name_t5xxl": "t5xxl_fp16.safetensors", "type": "flux"}, "class_type": "DualCLIPLoader"},
            "3": {"inputs": {"vae_name": "ae.safetensors"}, "class_type": "VAELoader"},
            "4": {"inputs": {"text": prompt, "clip": ["2", 0]}, "class_type": "CLIPTextEncode"},
            "5": {"inputs": {"text": negative, "clip": ["2", 1]}, "class_type": "CLIPTextEncode"},
            "6": {"inputs": {"seed": seed, "steps": steps, "cfg": 1.0, "sampler_name": "euler", "scheduler": "simple", "denoise": 1.0, "model": ["1", 0], "positive": ["4", 0], "negative": ["5", 0], "latent_image": ["9", 0]}, "class_type": "KSampler"},
            "7": {"inputs": {"samples": ["6", 0], "vae": ["3", 0]}, "class_type": "VAEDecode"},
            "8": {"inputs": {"images": ["7", 0], "filename_prefix": "carbajones_personaje"}, "class_type": "SaveImage"},
            "9": {"inputs": {"width": width, "height": height, "batch_size": 1}, "class_type": "EmptyLatentImage"},
        },
        "client_id": str(uuid.uuid4())
    }
    try:
        resp = requests.post(f"{COMFYUI_URL}/prompt", json=payload, timeout=60)
        resp.raise_for_status()
        return resp.json().get("prompt_id")
    except Exception as e:
        log(f"Error llamando a ComfyUI: {e}")
        return None


def wait_for_output(prompt_id: str, timeout: int = 180) -> dict | None:
    """Espera por el resultado vía API /history."""
    start = time.time()
    while time.time() - start < timeout:
        try:
            r = requests.get(f"{COMFYUI_URL}/history/{prompt_id}", timeout=10)
            if r.ok:
                data = r.json()
                if prompt_id in data and data[prompt_id].get("outputs"):
                    return data[prompt_id]["outputs"]
        except Exception:
            pass
        time.sleep(3)
    return None


def generate_character(char: dict, views: list[str], steps: int) -> dict:
    """Genera todas las vistas de un personaje."""
    results = {"id": char.get("id"), "nombre": char.get("nombre"), "vistas": {}}
    for view in views:
        prompt = build_prompt(char, view)
        seed = int(time.time() * 1000) % (2**31)
        log(f"  Vista {view} -> {char.get('id')}")
        try:
            prompt_id = call_comfyui(prompt, NEGATIVE_CONSTRAINTS, seed, steps, DEFAULT_WIDTH, DEFAULT_HEIGHT)
            if not prompt_id:
                results["vistas"][view] = {"error": "ComfyUI call failed"}
                continue
            outputs = wait_for_output(prompt_id)
            results["vistas"][view] = {"prompt_id": prompt_id, "outputs": outputs}
            log(f"    ✓ {view}")
        except Exception as e:
            results["vistas"][view] = {"error": str(e)}
            log(f"    ✗ {view}: {e}")
    return results


def main():
    parser = argparse.ArgumentParser(description="Generación en lote de personajes con FLUX.1 + ComfyUI")
    parser.add_argument("--ids", help="IDs separados por coma (ej: P001,P002)")
    parser.add_argument("--views", default="frontal,perfil,cuerpo_entero", help="Vistas separadas por coma")
    parser.add_argument("--steps", type=int, default=DEFAULT_STEPS, help="Pasos de inferencia")
    args = parser.parse_args()

    ids = [i.strip() for i in args.ids.split(",")] if args.ids else [f.stem for f in JSON_DIR.glob("*.json")]
    views = [v.strip() for v in args.views.split(",")]

    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    log(f"Generando {len(ids)} personajes | vistas: {views} | pasos: {args.steps}")

    for cid in ids:
        char = load_character(cid)
        if not char:
            continue
        log(f"[{cid}] {char.get('nombre')}")
        res = generate_character(char, views, args.steps)
        (OUTPUT_DIR / f"{cid}.json").write_text(json.dumps(res, ensure_ascii=False, indent=2), encoding="utf-8")

    log("Completado")


if __name__ == "__main__":
    import sys
    import os
    sys.exit(0)