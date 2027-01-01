#!/usr/bin/env python3
###############################################################################
# generate_sdxl.py — Generación de imágenes de personajes con SDXL 1.0 + diffusers
#
# Uso:
#   python3 scripts/generate_sdxl.py <ID_PERSONAJE> [--views <vistas>] [--steps <n>]
#
# Ejemplos:
#   python3 scripts/generate_sdxl.py P001
#   python3 scripts/generate_sdxl.py P001 --views frontal,perfil,cuerpo_entero
#   python3 scripts/generate_sdxl.py P006 --views frontal,perfil,cuerpo_entero --steps 25
#
# Qué hace:
#   1. Lee el JSON del personaje en poc/poc-1-carbajones/personajes_json/<ID>.json
#   2. Construye el prompt maestro con las variables del personaje (estilo cómic europeo)
#   3. Genera las vistas solicitadas con SDXL 1.0 vía diffusers
#   4. Guarda las imágenes en images/output/<ID>/
#   5. Guarda un archivo meta.json con metadatos de la generación
###############################################################################

import argparse
import json
import os
import sys
from datetime import datetime
from pathlib import Path

import torch
from diffusers import DiffusionPipeline
from diffusers.utils import load_image

PROJECT_DIR = Path(__file__).resolve().parent.parent
JSON_DIR = PROJECT_DIR / "poc" / "poc-1-carbajones" / "personajes_json"
OUTPUT_DIR = PROJECT_DIR / "images" / "output"

# Prompt maestro STYLE_LOCK (estilo cómic europeo / bande dessinée / Pachetoons)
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
    "character_sheet": "character sheet, model sheet, multiple views of the same character, "
    "front view, side view, back view, expressions, grid layout, organized reference sheet",
}

DEFAULT_STEPS = 30
DEFAULT_WIDTH = 1024
DEFAULT_HEIGHT = 1024
DEFAULT_GUIDANCE_SCALE = 7.5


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


def load_pipeline(model_path: str, device: str, dtype: torch.dtype):
    """Carga el pipeline de SDXL una sola vez."""
    log(f"Cargando modelo SDXL desde {model_path}...")
    pipe = DiffusionPipeline.from_pretrained(
        model_path,
        torch_dtype=dtype,
        use_safetensors=True,
        variant="fp16" if dtype == torch.float16 else None,
    )
    pipe = pipe.to(device)
    log("Modelo SDXL cargado.")
    return pipe


def generate_image(
    pipe,
    prompt: str,
    negative: str,
    output_file: Path,
    steps: int,
    guidance_scale: float,
    width: int,
    height: int,
    seed: int | None = None,
):
    """Genera una imagen y la guarda."""
    generator = None
    if seed is not None:
        generator = torch.Generator(device=pipe.device).manual_seed(seed)

    image = pipe(
        prompt=prompt,
        negative_prompt=negative,
        num_inference_steps=steps,
        guidance_scale=guidance_scale,
        width=width,
        height=height,
        generator=generator,
    ).images[0]

    output_file.parent.mkdir(parents=True, exist_ok=True)
    image.save(str(output_file))
    log(f"  Guardado: {output_file}")


def main():
    parser = argparse.ArgumentParser(description="Generación de personajes con SDXL 1.0 + diffusers")
    parser.add_argument("char_id", help="ID del personaje (ej: P001)")
    parser.add_argument("--views", default="frontal,perfil,cuerpo_entero", help="Vistas separadas por coma")
    parser.add_argument("--steps", type=int, default=DEFAULT_STEPS, help="Pasos de inferencia")
    parser.add_argument("--guidance-scale", type=float, default=DEFAULT_GUIDANCE_SCALE, help="Guidance scale")
    parser.add_argument("--width", type=int, default=DEFAULT_WIDTH, help="Ancho de la imagen")
    parser.add_argument("--height", type=int, default=DEFAULT_HEIGHT, help="Alto de la imagen")
    parser.add_argument("--seed", type=int, default=None, help="Semilla para reproducibilidad")
    args = parser.parse_args()

    char = load_character(args.char_id)
    if not char:
        sys.exit(1)

    char_id = char.get("id", args.char_id)
    nombre = char.get("nombre", char_id)

    log(f"============================================================")
    log(f"  PERSONAJE: {nombre} ({char_id})")
    log(f"============================================================")
    log(f"  Género:        {char.get('genero', '-')}")
    log(f"  Edad:          {char.get('edad', '-')}")
    log(f"  Estilo pelo:   {char.get('estilo_pelo', '-')}")
    log(f"  Ropa:          {char.get('ropa', '-')}")
    log(f"  Expresión:     {char.get('expresion_default', '-')}")
    log(f"============================================================")

    views = [v.strip() for v in args.views.split(",")]

    # Cargar modelo SDXL una sola vez
    model_path = os.environ.get("MODEL_PATH", str(PROJECT_DIR / "models" / "sdxl-base-1.0"))
    device = os.environ.get("DEVICE", "cuda")
    dtype_str = os.environ.get("DTYPE", "float16")
    dtype = torch.float16 if dtype_str == "float16" else torch.float32

    pipe = load_pipeline(model_path, device, dtype)

    # Directorio de salida para este personaje
    char_output_dir = OUTPUT_DIR / char_id
    char_output_dir.mkdir(parents=True, exist_ok=True)

    generated_files = {}

    for view in views:
        log(f"Generando vista: {view}")
        prompt = build_prompt(char, view)
        output_file = char_output_dir / f"{char_id}_{view}.png"

        try:
            generate_image(
                pipe=pipe,
                prompt=prompt,
                negative=NEGATIVE_CONSTRAINTS,
                output_file=output_file,
                steps=args.steps,
                guidance_scale=args.guidance_scale,
                width=args.width,
                height=args.height,
                seed=args.seed,
            )
            generated_files[view] = str(output_file)
            log(f"  ✓ {view}")
        except Exception as e:
            log(f"  ✗ {view}: {e}")
            generated_files[view] = None

    # Generar meta.json
    meta = {
        "character_id": char_id,
        "nombre": nombre,
        "genero": char.get("genero"),
        "edad": char.get("edad"),
        "grupo_edad": char.get("grupo_edad"),
        "etnia_pelo": char.get("etnia_pelo"),
        "origen": char.get("origen"),
        "altura_m": char.get("altura_m"),
        "complexion": char.get("complexion"),
        "ojos": char.get("ojos"),
        "estilo_pelo": char.get("estilo_pelo"),
        "barba": char.get("barba"),
        "rasgos_distintivos": char.get("rasgos_distintivos"),
        "expresion_default": char.get("expresion_default"),
        "ropa": char.get("ropa"),
        "accesorios": char.get("accesorios"),
        "foto_referencia": char.get("foto_referencia"),
        "fotos_referencias": char.get("fotos_referencias"),
        "notas": char.get("notas"),
        "modelo_usado": "stabilityai/stable-diffusion-xl-base-1.0",
        "motor": "diffusers",
        "pasos": args.steps,
        "guidance_scale": args.guidance_scale,
        "width": args.width,
        "height": args.height,
        "seed": args.seed,
        "vistas_solicitadas": args.views,
        "archivos_generados": generated_files,
        "fecha_generacion": datetime.now().isoformat(),
    }

    meta_file = char_output_dir / "meta.json"
    with open(meta_file, "w", encoding="utf-8") as f:
        json.dump(meta, f, ensure_ascii=False, indent=2)

    log("")
    log(f"============================================================")
    log(f"  GENERACIÓN COMPLETADA PARA {nombre} ({char_id})")
    log(f"============================================================")
    log(f"  Directorio de salida: {char_output_dir}")
    for view, fpath in generated_files.items():
        status = "✓" if fpath else "✗"
        log(f"  {status} {view}: {fpath if fpath else 'falló'}")
    log(f"  Meta guardado: {meta_file}")
    log("")


if __name__ == "__main__":
    main()
