#!/usr/bin/env python3
###############################################################################
# generate_sdxl.py — Generación de imágenes de personajes con SDXL 1.0 + diffusers + IP-Adapter
#
# Uso:
#   python3 scripts/generate_sdxl.py <ID_PERSONAJE> [--views <vistas>] [--steps <n>]
#   python3 scripts/generate_sdxl.py P001 --views frontal,perfil,cuerpo_entero --reference images/input/referencias/lucas.jpg --ip-adapter-scale 0.8
#
# Qué hace:
#   1. Lee el JSON del personaje en poc/poc-1-carbajones/personajes_json/<ID>.json
#   2. Construye el prompt maestro (estilo Pachtoons, optimizado para CLIP < 77 tokens)
#   3. Opcionalmente usa IP-Adapter con una imagen de referencia para mantener la cara/estilo
#   4. Genera las vistas solicitadas con SDXL 1.0 vía diffusers
#   5. Guarda las imágenes en images/output/<ID>/
#   6. Guarda un archivo meta.json con metadatos de la generación
###############################################################################

import argparse
import json
import os
import sys
from datetime import datetime
from pathlib import Path

import torch
from diffusers import DiffusionPipeline, StableDiffusionXLIPAdapterPipeline
from diffusers.utils import load_image

PROJECT_DIR = Path(__file__).resolve().parent.parent
JSON_DIR = PROJECT_DIR / "poc" / "poc-1-carbajones" / "personajes_json"
OUTPUT_DIR = PROJECT_DIR / "images" / "output"

# Prompt maestro STYLE_LOCK (estilo Pachtoons / cómic español expresivo)
# NOTA: CLIP (codificador de texto de SDXL) acepta máximo 77 tokens. Este prompt
# debe mantenerse corto para no ser truncado y perder el estilo.
STYLE_LOCK = (
    "Pachetoons style, Spanish comic, bold black outlines, flat colors, "
    "white background, expressive characters, no scenery, no text, no borders"
)

NEGATIVE_CONSTRAINTS = (
    "No realistic photo rendering, no 3D CGI, chibi, oversized head, giant cartoon eyes, "
    "baby proportions, Pixar, Disney, frame, background scenery, drop shadow, white outline, "
    "blurry, low quality, distorted face"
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
DEFAULT_IP_ADAPTER_SCALE = 0.8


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


def load_pipeline(model_path: str, device: str, dtype: torch.dtype,
                  use_ip_adapter: bool, ip_adapter_path: str | None = None):
    """Carga el pipeline de SDXL (con o sin IP-Adapter)."""
    if use_ip_adapter:
        log(f"Cargando SDXL + IP-Adapter desde {model_path}...")
        pipe = StableDiffusionXLIPAdapterPipeline.from_pretrained(
            model_path,
            torch_dtype=dtype,
            use_safetensors=True,
            variant="fp16" if dtype == torch.float16 else None,
        )
        pipe = pipe.to(device)
        if ip_adapter_path and os.path.exists(ip_adapter_path):
            log(f"Cargando IP-Adapter desde {ip_adapter_path}...")
            pipe.load_ip_adapter(ip_adapter_path)
            log("IP-Adapter cargado.")
        else:
            log(f"ADVERTENCIA: IP-Adapter no encontrado en {ip_adapter_path}. Generando sin referencia.")
        log("Modelo SDXL + IP-Adapter cargado.")
    else:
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
    use_ip_adapter: bool = False,
    reference_image: Path | None = None,
    ip_adapter_scale: float = DEFAULT_IP_ADAPTER_SCALE,
):
    """Genera una imagen y la guarda."""
    generator = None
    if seed is not None:
        generator = torch.Generator(device=pipe.device).manual_seed(seed)

    kwargs = dict(
        prompt=prompt,
        negative_prompt=negative,
        num_inference_steps=steps,
        guidance_scale=guidance_scale,
        width=width,
        height=height,
        generator=generator,
    )

    if use_ip_adapter and reference_image is not None and reference_image.exists():
        ref_img = load_image(str(reference_image))
        kwargs["ip_adapter_image"] = ref_img
        kwargs["ip_adapter_scale"] = ip_adapter_scale

    image = pipe(**kwargs).images[0]

    output_file.parent.mkdir(parents=True, exist_ok=True)
    image.save(str(output_file))
    log(f"  Guardado: {output_file}")


def main():
    parser = argparse.ArgumentParser(description="Generación de personajes con SDXL 1.0 + diffusers + IP-Adapter")
    parser.add_argument("char_id", help="ID del personaje (ej: P001)")
    parser.add_argument("--views", default="frontal,perfil,cuerpo_entero", help="Vistas separadas por coma")
    parser.add_argument("--steps", type=int, default=DEFAULT_STEPS, help="Pasos de inferencia")
    parser.add_argument("--guidance-scale", type=float, default=DEFAULT_GUIDANCE_SCALE, help="Guidance scale")
    parser.add_argument("--width", type=int, default=DEFAULT_WIDTH, help="Ancho de la imagen")
    parser.add_argument("--height", type=int, default=DEFAULT_HEIGHT, help="Alto de la imagen")
    parser.add_argument("--seed", type=int, default=None, help="Semilla para reproducibilidad")
    parser.add_argument("--reference", type=str, default=None, help="Ruta a imagen de referencia para IP-Adapter")
    parser.add_argument("--ip-adapter-scale", type=float, default=DEFAULT_IP_ADAPTER_SCALE,
                        help="Fuerza de IP-Adapter (0.0 a 1.0, default 0.8)")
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
    if args.reference:
        log(f"  Referencia IP-Adapter: {args.reference}")
        log(f"  IP-Adapter scale:      {args.ip_adapter_scale}")
    log(f"============================================================")

    views = [v.strip() for v in args.views.split(",")]

    # Cargar modelo SDXL una sola vez
    model_path = os.environ.get("MODEL_PATH", str(PROJECT_DIR / "models" / "sdxl-base-1.0"))
    device = os.environ.get("DEVICE", "cuda")
    dtype_str = os.environ.get("DTYPE", "float16")
    dtype = torch.float16 if dtype_str == "float16" else torch.float32

    ip_adapter_path = os.environ.get("IP_ADAPTER_PATH", str(PROJECT_DIR / "models" / "ip-adapter" / "ip-adapter-plus_sdxl_vit-h.safetensors"))
    use_ip_adapter = args.reference is not None

    pipe = load_pipeline(model_path, device, dtype, use_ip_adapter, ip_adapter_path if use_ip_adapter else None)

    # Directorio de salida para este personaje
    char_output_dir = OUTPUT_DIR / char_id
    char_output_dir.mkdir(parents=True, exist_ok=True)

    generated_files = {}

    for view in views:
        log(f"Generando vista: {view}")
        prompt = build_prompt(char, view)
        output_file = char_output_dir / f"{char_id}_{view}.png"

        reference_path = Path(args.reference) if args.reference else None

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
                use_ip_adapter=use_ip_adapter,
                reference_image=reference_path,
                ip_adapter_scale=args.ip_adapter_scale,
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
        "ip_adapter_usado": use_ip_adapter,
        "imagen_referencia": args.reference,
        "ip_adapter_scale": args.ip_adapter_scale if use_ip_adapter else None,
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
