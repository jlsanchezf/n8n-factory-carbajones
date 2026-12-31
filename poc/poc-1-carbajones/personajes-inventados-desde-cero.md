# 🎭 Personajes inventados desde cero (sin referencia fotográfica)

Este documento describe cómo generar los 200 personajes del proyecto **carbajones** **sin usar fotos reales de referencia**, es decir, inventando los rasgos físicos directamente mediante el **prompt maestro de Pachetoons** y **SDXL 1.0 local en Vultr L40S**.

---

## 1. Ventaja de no usar referencia fotográfica

Cuando no hay una foto real que respetar, la generación es **más fácil de automatizar en lote**:

| Con referencia foto | Sin referencia foto (inventado) |
|---------------------|----------------------------------|
| Requiere IP-Adapter, foto de referencia, ajuste de peso | Solo texto, llamada directa a SDXL |
| Más pasos por personaje (frontal → perfil → cuerpo) | Mismo flujo, pero sin gestionar imágenes de referencia |
| Riesgo de que el estilo se "contamine" con la foto real | Estilo Pachetoons 100% homogéneo garantizado |
| Más lento (carga de imágenes de referencia) | Más rápido (solo texto → imagen) |

---

## 2. Plantilla de prompt para personajes inventados

> **[STYLE_LOCK - NO MODIFICAR]**
> 2D comic cartoon illustration, Pachetoons-inspired style. Bold black ink outlines with clean, confident linework and subtle hatching for texture. Flat vibrant colors with crisp cel-shading (hard shadows, minimal soft gradients). Expressive, friendly facial features, slightly exaggerated natural proportions, warm skin tones. Isolated on a pure transparent background, no scenery, no text, no drop shadow.
>
> **[CHARACTER_VARIABLES - REEMPLAZAR EN CADA LLAMADA]**
> * **View:** `{VIEW}` *(ej: front-facing bust portrait / strict left-side profile bust / full-body standing pose)*
> * **Subject:** `{GENDER_AGE}`, `{HEIGHT_BUILD}`, `{ETHNICITY_SKIN}`
> * **Face & Hair:** `{HAIR}`, `{FACIAL_HAIR}`, `{EYES}`, `{DISTINCTIVE_FEATURES}`, `{EXPRESSION}`
> * **Outfit:** `{CLOTHING_AND_ACCESSORIES}`
>
> **[NEGATIVE_CONSTRAINTS]**
> No background, no Indiana Jones fedora, no explorer jacket, no text, no watermarks, no realistic photo rendering, no 3D CGI.

**Regla clave:** Omitir cualquier bloque de referencia de imagen (image_reference, IP-Adapter, etc.). Solo se envía el texto del prompt.

---

## 3. Ejemplo: Chica asiática de 30 años

| Variable | Valor |
|----------|-------|
| **View** | `front-facing bust portrait` |
| **Subject** | `30-year-old East Asian woman, average build` |
| **Face & Hair** | `striking bright blue eyes, small flat button nose, cheerful wide smile, shoulder-length straight dark hair` |
| **Outfit** | `casual mustard-yellow knit sweater` |

Resultado esperado: una ilustración 2D comic al estilo Pachetoons, fondo transparente, sin texto, con esos rasgos faciales y esa ropa.

---

## 4. Flujo recomendado para 200 personajes inventados

### Llamada 1 — Vista frontal (sin referencia)

Se envía solo el prompt de texto con las variables del personaje. El modelo inventa la cara desde cero respetando el estilo fijo.

```
Prompt: [STYLE_LOCK] + [CHARACTER_VARIABLES con VIEW=front-facing bust portrait] + [NEGATIVE_CONSTRAINTS]
Salida: personaje_XX_frontal.png
```

### Llamadas 2 y 3 — Perfil y cuerpo entero (con la frontal como referencia)

A diferencia del flujo con foto real, aquí la **imagen de referencia es la propia frontal generada en la llamada 1** (no una foto externa). Se pasa como `image_reference` / IP-Adapter para que el perfil y el cuerpo entero respeten exactamente esa misma cara recién inventada.

```
Llamada 2 — Perfil:
  - Texto: prompt maestro con VIEW=strict left-side profile bust + mismas variables
  - Imagen referencia: personaje_XX_frontal.png (IP-Adapter)
  - Salida: personaje_XX_perfil.png

Llamada 3 — Cuerpo entero:
  - Texto: prompt maestro con VIEW=full-body standing pose + mismas variables
  - Imagen referencia: personaje_XX_frontal.png (IP-Adapter)
  - Salida: personaje_XX_cuerpo.png
```

---

## 5. Automatización en lote por API

Como el estilo está bloqueado (`STYLE_LOCK` idéntico en todas las llamadas), la automatización es directa:

| Paso | Acción |
|------|--------|
| 1 | Leer CSV/JSON con los 200 personajes (nombre, edad, género, pelo, ojos, ropa, etc.) |
| 2 | Para cada personaje, inyectar sus variables en `[CHARACTER_VARIABLES]` |
| 3 | Llamada 1: generar frontal sin referencia |
| 4 | Llamada 2: generar perfil con la frontal como IP-Adapter |
| 5 | Llamada 3: generar cuerpo entero con la frontal como IP-Adapter |
| 6 | Guardar las 3 imágenes por personaje en `output/personajes/<id>/` |

---

## 6. Consideraciones técnicas en Vultr L40S (SDXL 1.0)

| Recurso | Recomendación |
|---------|---------------|
| **VRAM** | SDXL base solo (sin IP-Adapter en llamada 1): ~8-10 GB. Con IP-Adapter (llamadas 2-3): ~14-18 GB. L40S tiene 48 GB, sobrado. |
| **Modelo base** | `stabilityai/stable-diffusion-xl-base-1.0` (~7 GB) |
| **IP-Adapter** | Solo para llamadas 2 y 3 (perfil y cuerpo) |
| **Resolución** | 1024x1024 (SDXL nativo) o 768x768 para bust portraits |
| **Pasos** | 30-40 pasos, guidance_scale 7.5 |
| **Salida** | PNG con fondo transparente |

---

## 7. Estructura de archivos recomendada

```
/home/ubuntu/proyectos/carbajones/
├── datos/
│   └── personajes_200.csv          # Lista de los 200 personajes con sus variables
├── images/
│   ├── input/referencias/          # No necesario para personajes inventados
│   ├── output/personajes/          # Imágenes generadas
│   │   ├── personaje_01/
│   │   │   ├── frontal.png
│   │   │   ├── perfil.png
│   │   │   └── cuerpo.png
│   │   └── ...
├── models/
│   └── sdxl-base-1.0/
├── scripts/
│   └── generar_lote_personajes.py  # Script que lee el CSV y genera las 3 vistas por personaje
└── .env                            # MODEL_PATH, OUTPUT_DIR, DEVICE=cuda, etc.
```

---

## 8. Integración con el POC carbajones

| Paso | Archivo Wiki.js | Relación con este documento |
|------|----------------|------------------------------|
| Paso 1 | `paso-1-configuracion-vps` | VPS Vultr L40S + SDXL 1.0 local |
| Paso 2 | `paso-2-instalar-dependencias` | diffusers, IP-Adapter, etc. |
| Paso 3 | `paso-3-generar-imagenes` | ← Aquí se aplica este flujo para personajes inventados |
| Prompt Maestro | `prompt-maestro-personajes` | Plantilla de texto base |
| Referencia Foto | `referencia-foto-personaje` | Flujo alternativo cuando SÍ hay foto real |
| **Esta página** | `personajes-inventados-desde-cero` | **Flujo cuando NO hay foto real (inventado desde cero)** |

---

**URL en Wiki.js:** `http://localhost:3000/proyectos/carbajones/poc/poc-1-carbajones/personajes-inventados-desde-cero` (vía túnel SSH puerto 3000)

**Fecha:** 30 de diciembre de 2026

**Responsable:** Usuario (cliente) — flujo de generación de personajes inventados sin referencia fotográfica.