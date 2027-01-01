#!/usr/bin/env python3
"""Genera personajes en lote con la API local de ComfyUI.

    batch_comfyui.py                 # solo el primer personaje
    batch_comfyui.py --ids P001      # personajes concretos
    batch_comfyui.py --all           # lote completo (salta los ya generados)
"""

import argparse
import hashlib
import json
import subprocess
import sys
import threading
import time
import urllib.error
import urllib.parse
import urllib.request
from datetime import datetime
from pathlib import Path

PROJECT_DIR = Path(__file__).resolve().parent.parent

STYLE = (
    "2D Franco-Belgian comic book illustration, Pachetoons editorial cartoon style, "
    "bold black ink outlines, hard-edged cel shading, flat vibrant colors, "
    "natural human proportions, expressive face. "
    "Single character isolated on a plain solid white background, no scenery, "
    "no drop shadow, no text, no borders."
)


def build_prompt(char):
    if char.get("prompt"):
        return f"{STYLE} {char['prompt']}"
    fields = [
        ("gender", "genero"),
        ("age", "edad"),
        ("build", "complexion"),
        ("hair color", "etnia_pelo"),
        ("hairstyle", "estilo_pelo"),
        ("eyes", "ojos"),
        ("facial hair", "barba"),
        ("distinctive features", "rasgos_distintivos"),
        ("expression", "expresion_default"),
        ("clothing", "ropa"),
        ("accessories", "accesorios"),
    ]
    details = "; ".join(f"{label}: {char[key]}" for label, key in fields if char.get(key))
    return f"{STYLE} Full-body front view. Character ({details})."


def seed_for(char_id, base_seed):
    digest = hashlib.sha256(f"{base_seed}:{char_id}".encode()).hexdigest()
    return int(digest[:12], 16)


def api(server, path, payload=None):
    data = json.dumps(payload).encode() if payload is not None else None
    request = urllib.request.Request(
        server + path, data=data, headers={"Content-Type": "application/json"}
    )
    try:
        with urllib.request.urlopen(request, timeout=60) as response:
            return response.read()
    except urllib.error.HTTPError as error:
        raise RuntimeError(f"HTTP {error.code}: {error.read().decode()[-2000:]}") from None


class MemoryMonitor(threading.Thread):
    """Registra el pico de VRAM de la GPU y de RAM usada en el sistema."""

    def __init__(self, gpu):
        super().__init__(daemon=True)
        self.gpu = gpu
        self.peak_vram_mib = 0
        self.peak_ram_gib = 0.0
        self.stop_event = threading.Event()

    def sample(self):
        try:
            out = subprocess.check_output(
                ["nvidia-smi", f"--id={self.gpu}", "--query-gpu=memory.used",
                 "--format=csv,noheader,nounits"],
                text=True,
            )
            self.peak_vram_mib = max(self.peak_vram_mib, int(out.strip()))
        except (OSError, ValueError, subprocess.CalledProcessError):
            pass
        try:
            info = {
                line.split(":")[0]: int(line.split()[1])
                for line in Path("/proc/meminfo").read_text().splitlines()
            }
            used = (info["MemTotal"] - info["MemAvailable"]) / 1024**2
            self.peak_ram_gib = max(self.peak_ram_gib, used)
        except (OSError, KeyError):
            pass

    def run(self):
        while not self.stop_event.is_set():
            self.sample()
            self.stop_event.wait(0.5)

    def stop(self):
        self.stop_event.set()
        self.join()


def generate(server, workflow, prompt, seed, timeout):
    workflow["2"]["inputs"]["text"] = prompt
    workflow["6"]["inputs"]["seed"] = seed
    prompt_id = json.loads(api(server, "/prompt", {"prompt": workflow}))["prompt_id"]

    deadline = time.time() + timeout
    while time.time() < deadline:
        history = json.loads(api(server, f"/history/{prompt_id}"))
        if prompt_id in history:
            entry = history[prompt_id]
            if entry.get("status", {}).get("status_str") == "error":
                errors = [m for m in entry["status"].get("messages", []) if m[0] == "execution_error"]
                raise RuntimeError(json.dumps(errors, indent=2)[-3000:])
            images = entry.get("outputs", {}).get("8", {}).get("images")
            if not images:
                raise RuntimeError("ComfyUI terminó sin devolver imagen")
            return api(server, "/view?" + urllib.parse.urlencode(images[0]))
        time.sleep(1)
    raise RuntimeError(f"Sin respuesta en {timeout} s")


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--characters", type=Path, default=PROJECT_DIR / "personajes.json")
    parser.add_argument("--workflow", type=Path, default=PROJECT_DIR / "workflow_api.json")
    parser.add_argument("--output", type=Path, default=PROJECT_DIR / "output_pachetoons")
    parser.add_argument("--server", default="http://127.0.0.1:8188")
    parser.add_argument("--ids", help="IDs separados por coma")
    parser.add_argument("--all", action="store_true", help="Procesar todos los personajes")
    parser.add_argument("--seed", type=int, default=1, help="Semilla base")
    parser.add_argument("--force", action="store_true", help="Regenerar aunque exista")
    parser.add_argument("--no-rembg", action="store_true", help="No quitar el fondo")
    parser.add_argument("--gpu", type=int, default=0, help="GPU que se monitoriza")
    parser.add_argument("--timeout", type=int, default=900, help="Segundos máximos por imagen")
    args = parser.parse_args()

    characters = json.loads(args.characters.read_text(encoding="utf-8"))
    if args.ids:
        wanted = [i.strip() for i in args.ids.split(",")]
        characters = [c for c in characters if c["id"] in wanted]
    elif not args.all:
        characters = characters[:1]
    if not characters:
        sys.exit("No hay personajes que coincidan")

    workflow = json.loads(args.workflow.read_text(encoding="utf-8"))
    args.output.mkdir(parents=True, exist_ok=True)

    remove_background = None
    if not args.no_rembg:
        try:
            from rembg import new_session, remove

            session = new_session("isnet-anime")
            remove_background = lambda data: remove(data, session=session)
        except Exception as error:
            print(f"AVISO: no se quitará el fondo ({error})")

    failed = 0
    for char in characters:
        char_id = char["id"]
        image_file = args.output / f"{char_id}.png"
        if image_file.exists() and not args.force:
            print(f"{char_id}: ya existe (usa --force para regenerar)")
            continue

        prompt = build_prompt(char)
        seed = seed_for(char_id, args.seed)
        print(f"{char_id} {char.get('nombre', '')}: generando...", flush=True)
        monitor = MemoryMonitor(args.gpu)
        monitor.start()
        start = time.time()
        try:
            image = generate(args.server, workflow, prompt, seed, args.timeout)
        except (RuntimeError, OSError) as error:
            failed += 1
            print(f"{char_id}: ERROR\n{error}")
            continue
        finally:
            monitor.stop()
        seconds = round(time.time() - start, 1)
        image_file.write_bytes(image)

        alpha_name = None
        if remove_background:
            try:
                alpha_name = f"{char_id}_alpha.png"
                (args.output / alpha_name).write_bytes(remove_background(image))
            except Exception as error:
                alpha_name = None
                print(f"{char_id}: AVISO, no se pudo quitar el fondo ({error})")

        metadata = {
            "id": char_id,
            "nombre": char.get("nombre"),
            "prompt": prompt,
            "seed": seed,
            "steps": workflow["6"]["inputs"]["steps"],
            "modelo": workflow["1"]["inputs"]["ckpt_name"],
            "segundos": seconds,
            "pico_vram_mib": monitor.peak_vram_mib,
            "pico_ram_sistema_gib": round(monitor.peak_ram_gib, 1),
            "imagen": image_file.name,
            "imagen_sin_fondo": alpha_name,
            "fecha": datetime.now().isoformat(timespec="seconds"),
        }
        (args.output / f"{char_id}.json").write_text(
            json.dumps(metadata, ensure_ascii=False, indent=2), encoding="utf-8"
        )
        print(
            f"{char_id}: OK en {seconds} s | VRAM pico {monitor.peak_vram_mib} MiB "
            f"| RAM pico {metadata['pico_ram_sistema_gib']} GiB | {image_file}"
        )

    sys.exit(1 if failed else 0)


if __name__ == "__main__":
    main()
