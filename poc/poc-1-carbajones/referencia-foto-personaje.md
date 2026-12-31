# 📸 Referencia fotográfica real — Generación de personajes consistentes

Este documento explica, a nivel teórico y funcional, cómo combinar el **prompt maestro de Pachetoons** con **fotos reales de referencia** (una o varias: frente, perfil, cuerpo entero) para generar personajes consistentes en el POC carbajones, usando **SDXL 1.0 local en Vultr L40S**.

---

## 1. Problema que resuelve

El prompt maestro de Pachetoons es un **prompt de texto a imagen (text-to-image)**. Por sí solo no sabe cómo es la cara real de una persona específica. Si necesitas que los 200 personajes se parezcan a personas reales (o a un modelo de referencia), debes inyectar información visual además del texto.

El objetivo es que, para cada personaje, se generen varias vistas (frontal, perfil, cuerpo entero) manteniendo:
- La misma fisionomía (nariz, ojos, mandíbula, cejas)
- El mismo peinado y barba
- La misma ropa y accesorios
- El mismo estilo visual Pachetoons (líneas negras, colores planos, cel-shading)

---

## 2. Técnicas disponibles con SDXL 1.0

| Técnica | Qué hace | Requisitos | Ideal para |
|---------|----------|------------|------------|
| **IP-Adapter** | Inyecta una imagen de referencia visual como condicionamiento adicional al prompt de texto | Foto de referencia + modelo SDXL + IP-Adapter (carga ~1-2 GB extra VRAM) | Personajes a partir de 1-3 fotos reales sin entrenamiento |
| **InstantID / FaceID** | Preserva la identidad facial específica de una foto | Foto de referencia + modelos InstantID/ControlNet | Cuando el parecido facial es crítico |
| **LoRA de personaje** | Entrena al modelo con 15-30 fotos de la misma persona | 15-30 fotos + tiempo de entrenamiento (~1-2h en L40S) | Máxima consistencia, muchos personajes o reutilización |
| **ControlNet** | Copia pose, estructura o contorno de una foto | Foto de referencia + ControlNet Canny/OpenPose/Depth | Controlar la pose exacta del cuerpo |

**Recomendación para el POC:** Empezar con **IP-Adapter + foto de referencia frontal** para la vista principal, y usar esa imagen generada como referencia para las vistas de perfil y cuerpo entero. Si el resultado no es lo suficientemente consistente, escalar a **LoRA por personaje** o **InstantID**.

---

## 3. Flujo funcional con múltiples fotos de referencia

Supón que tienes para un personaje estas fotos reales:
- `ref_frente.jpg` — foto de frente del rostro
- `ref_perfil.jpg` — foto de perfil
- `ref_cuerpo.jpg` — foto de cuerpo entero

### Paso A: Generar la vista frontal (referencia maestra)

Se usa el **prompt maestro** + la foto de frente como referencia visual IP-Adapter.

```
Prompt de texto (prompt maestro):
[STYLE_LOCK - NO MODIFICAR]
2D comic cartoon illustration, Pachetoons-inspired style. Bold black ink outlines...
[CHARACTER_VARIABLES]
View: front-facing bust portrait
Subject: middle-aged man, 1.86m tall, slim build, light warm skin
Face & Hair: short graying hair, trimmed gray-and-white beard and mustache, dark expressive eyebrows, brown eyes, warm open smile
Outfit: brown fedora hat, worn brown leather explorer jacket...
[NEGATIVE_CONSTRAINTS]
No background, no text, no watermarks, no realistic photo rendering, no 3D CGI.

Referencia visual (IP-Adapter): ref_frente.jpg
Peso IP-Adapter: 0.7 - 0.9 (ajustar según parecido deseado)
```

Resultado: `personaje_01_frontal.png` — esta es la **imagen maestra** del personaje.

### Paso B: Generar la vista de perfil

Se usa el **prompt maestro** + la imagen maestra generada en el paso A como referencia visual (image_reference / IP-Adapter).

```
Prompt de texto (prompt maestro):
[STYLE_LOCK - NO MODIFICAR]
... (idéntico al paso A)
[CHARACTER_VARIABLES]
View: strict left-side profile bust
Subject: middle-aged man, 1.86m tall, slim build, light warm skin
Face & Hair: short graying hair, trimmed gray-and-white beard and mustache, dark expressive eyebrows, brown eyes, neutral expression looking left
Outfit: brown fedora hat, worn brown leather explorer jacket...

Referencia visual (IP-Adapter): personaje_01_frontal.png
```

Resultado: `personaje_01_perfil.png` — mismo rostro y ropa que la frontal, vista de perfil.

### Paso C: Generar la vista de cuerpo entero

Se usa el **prompt maestro** + la imagen maestra frontal (o la de perfil) como referencia visual.

```
Prompt de texto (prompt maestro):
[STYLE_LOCK - NO MODIFICAR]
... (idéntico)
[CHARACTER_VARIABLES]
View: full-body standing pose
Subject: middle-aged man, 1.86m tall, slim build, light warm skin
Face & Hair: short graying hair, trimmed gray-and-white beard and mustache, dark expressive eyebrows, brown eyes, warm open smile
Outfit: brown fedora hat, worn brown leather explorer jacket, beige shirt, patterned tie, press badge lanyard, khaki cargo pants, brown leather boots, holding a microphone and notebook

Referencia visual (IP-Adapter): personaje_01_frontal.png
```

Resultado: `personaje_01_cuerpo.png` — mismo personaje, cuerpo completo.

---

## 4. Combinación con el prompt maestro

El prompt maestro se mantiene **idéntico carácter por carácter** en las 200 llamadas. Solo cambian:

1. El bloque `[CHARACTER_VARIABLES]` (datos del personaje: edad, género, pelo, ropa, etc.)
2. La **imagen de referencia visual** (IP-Adapter) que varía por personaje
3. El bloque `{VIEW}` (frontal / perfil / cuerpo entero)

### Estructura de la llamada por personaje

```
Para cada personaje (1 a 200):

Llamada 1 — Vista frontal:
  - Texto: prompt maestro con {VIEW}=front-facing bust portrait + variables del personaje
  - Imagen referencia: foto_real_frente.jpg (IP-Adapter)
  - Salida: personaje_XX_frontal.png

Llamada 2 — Vista perfil:
  - Texto: prompt maestro con {VIEW}=strict left-side profile bust + mismas variables
  - Imagen referencia: personaje_XX_frontal.png (IP-Adapter)
  - Salida: personaje_XX_perfil.png

Llamada 3 — Vista cuerpo entero:
  - Texto: prompt maestro con {VIEW}=full-body standing pose + mismas variables
  - Imagen referencia: personaje_XX_frontal.png (IP-Adapter)
  - Salida: personaje_XX_cuerpo.png
```

---

## 5. Consideraciones técnicas en Vultr L40S (SDXL 1.0)

| Recurso | Recomendación |
|---------|---------------|
| **VRAM** | SDXL base + IP-Adapter usan ~14-18 GB en L40S (48 GB disponibles). Sobrado. |
| **Modelo base** | `stabilityai/stable-diffusion-xl-base-1.0` (~7 GB) |
| **IP-Adapter** | `h94/IP-Adapter` o `IP-Adapter-SDXL` (carga adicional en VRAM) |
| **InstantID** | Opcional, si se requiere máximo parecido facial |
| **Resolución salida** | 1024x1024 (SDXL nativo) o 768x768 para bust portraits |
| **Pasos de inferencia** | 30-40 pasos, guidance_scale 7.5 |
| **Formato salida** | PNG con fondo transparente (el prompt pide "isolated on pure transparent background") |

### Ejemplo de código Python (conceptual)

```python
from diffusers import DiffusionPipeline, StableDiffusionXLIPAdapterPipeline
from diffusers.utils import load_image
import torch

# Cargar pipeline SDXL + IP-Adapter
pipe = StableDiffusionXLIPAdapterPipeline.from_pretrained(
    "stabilityai/stable-diffusion-xl-base-1.0",
    torch_dtype=torch.float16,
    variant="fp16",
    use_safetensors=True
).to("cuda")

pipe.load_ip_adapter("h94/IP-Adapter", subfolder="sdxl_models", weight_name="ip-adapter-plus_sdxl_vit-h.safetensors")

# Imagen de referencia
ref_image = load_image("ref_frente.jpg")

# Prompt maestro con variables inyectadas
prompt = """2D comic cartoon illustration, Pachetoons-inspired style. Bold black ink outlines with clean, confident linework and subtle hatching for texture. Flat vibrant colors with crisp cel-shading (hard shadows, minimal soft gradients). Expressive, friendly facial features, slightly exaggerated natural proportions, warm skin tones. Isolated on a pure transparent background, no scenery, no text, no drop shadow.

View: front-facing bust portrait
Subject: middle-aged man, 1.86m tall, slim build, light warm skin
Face & Hair: short graying hair, trimmed gray-and-white beard and mustache, dark expressive eyebrows, brown eyes, warm open smile
Outfit: brown fedora hat, worn brown leather explorer jacket, beige shirt, patterned tie, press badge lanyard, khaki cargo pants, brown leather boots, holding a microphone and notebook"""

negative = "No background, no Indiana Jones fedora, no explorer jacket, no text, no watermarks, no realistic photo rendering, no 3D CGI."

image = pipe(
    prompt=prompt,
    negative_prompt=negative,
    ip_adapter_image=ref_image,
    ip_adapter_scale=0.8,
    num_inference_steps=35,
    guidance_scale=7.5,
    width=1024,
    height=1024
).images[0]

image.save("personaje_01_frontal.png")
```

---

## 6. Buenas prácticas para consistencia

| Buena práctica | Por qué |
|----------------|---------|
| **Usar siempre la misma imagen maestra (frontal)** como referencia para perfil y cuerpo | Evita que el rostro varíe entre vistas |
| **Mantener el STYLE_LOCK idéntico** en todas las 200 llamadas | Garantiza que el estilo visual sea homogéneo |
| **Ajustar ip_adapter_scale entre 0.6 y 0.9** | Demasiado bajo = no se parece; demasiado alto = pierde el estilo cartoon |
| **No usar "no fedora, no explorer jacket" si el personaje lleva esas prendas** | El negative constraint debe adaptarse al outfit real |
| **Generar en lotes pequeños (5-10 personajes)** y revisar antes de continuar | Permite corregir el peso del IP-Adapter antes de generar las 200 |

---

## 7. Estructura de archivos recomendada

```
/home/ubuntu/proyectos/carbajones/
├── images/
│   ├── input/referencias/          # Fotos reales de cada personaje (frente, perfil, cuerpo)
│   │   ├── personaje_01_frente.jpg
│   │   ├── personaje_01_perfil.jpg
│   │   └── personaje_01_cuerpo.jpg
│   ├── output/personajes/          # Imágenes generadas
│   │   ├── personaje_01_frontal.png
│   │   ├── personaje_01_perfil.png
│   │   └── personaje_01_cuerpo.png
│   └── output/lora/                # LoRAs entrenados (si se usa esa técnica)
├── models/
│   ├── sdxl-base-1.0/
│   └── ip-adapter/
├── scripts/
│   └── generar_personaje.py        # Script que une prompt maestro + IP-Adapter
└── .env                            # MODEL_PATH, OUTPUT_DIR, DEVICE=cuda, etc.
```

---

## 8. Integración con el POC carbajones

| Paso | Archivo Wiki.js | Relación con este documento |
|------|----------------|------------------------------|
| Paso 1 | `paso-1-configuracion-vps` | VPS Vultr L40S + SDXL 1.0 local |
| Paso 2 | `paso-2-instalar-dependencias` | diffusers, IP-Adapter, etc. |
| Paso 3 | `paso-3-generar-imagenes` | ← Aquí se aplica este flujo con fotos de referencia |
| Prompt Maestro | `prompt-maestro-personajes` | Plantilla de texto usada junto con la referencia visual |
| **Esta página** | `referencia-foto-personaje` | **Teoría y funcionalidad de referencia fotográfica** |

---

**URL en Wiki.js:** `http://localhost:3000/proyectos/carbajones/poc/poc-1-carbajones/referencia-foto-personaje` (vía túnel SSH puerto 3000)

**Fecha:** 30 de diciembre de 2026

**Responsable:** Usuario (cliente) — requerimiento de integrar fotos reales de referencia en el prompt maestro para los 200 personajes.