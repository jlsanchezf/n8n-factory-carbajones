#!/usr/bin/env python3
###############################################################################
# csv_to_json.py — Convierte el CSV de personajes a archivos JSON individuales
#
# Uso:
#   python3 scripts/csv_to_json.py
#
# Qué hace:
#   1. Lee poc/poc-1-carbajones/personajes_plantilla_unicos.csv
#   2. Genera un archivo JSON por personaje en poc/poc-1-carbajones/personajes_json/
#   3. El nombre del fichero es el ID del personaje (ej: P001.json)
#   4. Cada JSON contiene todos los campos del personaje listos para usar
#
# Estructura de salida:
#   poc/poc-1-carbajones/personajes_json/P001.json
#   poc/poc-1-carbajones/personajes_json/P002.json
#   ...
###############################################################################
import csv
import json
import os
from pathlib import Path

PROJECT_DIR = Path(__file__).resolve().parent.parent
CSV_FILE = PROJECT_DIR / "poc" / "poc-1-carbajones" / "personajes_plantilla_unicos.csv"
OUTPUT_DIR = PROJECT_DIR / "poc" / "poc-1-carbajones" / "personajes_json"

# Mapeo de columnas del CSV a claves del JSON (documentado en docs/campos_json_personajes.md)
COLUMN_MAP = {
    "id": "id",
    "nombre": "nombre",
    "genero": "genero",
    "edad": "edad",
    "grupo_edad": "grupo_edad",
    "etnia_pelo": "etnia_pelo",
    "origen": "origen",
    "altura_m": "altura_m",
    "complexion": "complexion",
    "ojos": "ojos",
    "estilo_pelo": "estilo_pelo",
    "barba": "barba",
    "rasgos_distintivos": "rasgos_distintivos",
    "expresion_default": "expresion_default",
    "ropa": "ropa",
    "accesorios": "accesorios",
    "vistas_sugeridas": "vistas_sugeridas",
    "foto_referencia": "foto_referencia",
    "notas": "notas",
    "fotos_referencias": "fotos_referencias",
    "mirada_hacia": "mirada_hacia",
    "pose_default": "pose_default",
}

# Campos numéricos que deben convertirse a int/float
NUMERIC_FIELDS = {"edad", "altura_m"}


def csv_to_json():
    if not CSV_FILE.exists():
        print(f"ERROR: No se encuentra el CSV: {CSV_FILE}")
        return 1

    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)

    with open(CSV_FILE, "r", encoding="utf-8", newline="") as f:
        reader = csv.DictReader(f)
        rows = list(reader)

    print(f"Leyendo {CSV_FILE} ({len(rows)} personajes)...")

    count = 0
    for row in rows:
        char_id = row.get("id", "").strip()
        if not char_id:
            print(f"  Saltando fila sin ID: {row}")
            continue

        # Construir el JSON con solo los campos mapeados
        personaje = {}
        for csv_col, json_key in COLUMN_MAP.items():
            valor_raw = row.get(csv_col)
            if valor_raw is None:
                valor = None
            else:
                valor = valor_raw.strip()
            if valor == "":
                valor = None
            elif csv_col in NUMERIC_FIELDS:
                try:
                    if "." in valor:
                        valor = float(valor)
                    else:
                        valor = int(valor)
                except ValueError:
                    pass  # dejar como string si no se puede convertir
            personaje[json_key] = valor

        # Añadir metadatos de generación
        personaje["metadata"] = {
            "fuente": "personajes_plantilla_unicos.csv",
            "version": "1.0",
            "campos_requeridos_para_generacion": [
                "id", "nombre", "genero", "edad", "grupo_edad",
                "etnia_pelo", "origen", "altura_m", "complexion",
                "ojos", "estilo_pelo", "rasgos_distintivos",
                "expresion_default", "ropa", "accesorios"
            ],
        }

        # Escribir JSON individual
        output_file = OUTPUT_DIR / f"{char_id}.json"
        with open(output_file, "w", encoding="utf-8") as jf:
            json.dump(personaje, jf, ensure_ascii=False, indent=2)

        count += 1

    print(f"✓ Generados {count} archivos JSON en: {OUTPUT_DIR}")
    print(f"  Ejemplo: {OUTPUT_DIR / 'P001.json'}")
    return 0


if __name__ == "__main__":
    exit(csv_to_json())
