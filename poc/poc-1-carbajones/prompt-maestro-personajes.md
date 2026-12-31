# 🎨 Prompt Maestro — Generación de 200 Personajes (Estilo Pachetoons Editorial)

Este documento contiene el prompt maestro estructurado por bloques variables diseñado para generar los 200 personajes del proyecto **carbajones** con un **estilo visual 100% homogéneo**, inspirado en el cómic europeo/editorial (Franco-Belga, línea clara, novela gráfica).

---

## Prompt maestro (plantilla para API)

> **[STYLE_LOCK - NO MODIFICAR]**
> Authentic 2D European comic book illustration, Franco-Belgian bande dessinée and Pachetoons-inspired editorial comic style. Natural human proportions with slightly stylized realistic comic anatomy, NOT chibi, NOT exaggerated big-head cartoon. Bold, confident black ink linework with delicate hand-drawn hatching, varied line weight, and subtle ink shading. Flat, rich vibrant colors with crisp, hard-edged cel shading, fine cross-hatching for texture, and subtle paper-like ink grain. Friendly, natural expressive facial features, realistic eye-to-head proportions, realistic human anatomy. Completely isolated on a 100% transparent background, no drop shadows, no scenery, no text, no borders.
>
> **[CHARACTER_VARIABLES - REEMPLAZAR EN CADA LLAMADA]**
> * **View:** `{VIEW}` *(ej: front-facing bust portrait / strict left-side profile bust / full-body standing pose)*
> * **Subject:** `{GENDER_AGE}`, `{HEIGHT_BUILD}` *(ej: 1.86m tall, slim build)*, `{ETHNICITY_SKIN}`
> * **Face & Hair:** `{HAIR}`, `{FACIAL_HAIR}`, `{EYES}`, `{DISTINCTIVE_FEATURES}`, `{EXPRESSION}` *(ej: warm open smile looking forward)*
> * **Outfit:** `{CLOTHING_AND_ACCESSORIES}`
>
> **[NEGATIVE_CONSTRAINTS]**
> No background, no Indiana Jones fedora, no explorer jacket, no text, no watermarks, no realistic photo rendering, no 3D CGI, chibi, oversized head, giant cartoon eyes, baby proportions, toddlers, preschool cartoon style, toddler drawing, Pixar, Disney, 3D CGI, text, watermarks, frame, background scenery, drop shadow, white outline.

---

## Ejemplo 1: Reportero aventurero

Solo sustituye el bloque de variables por esto:

* **View:** `full-body standing pose` *(o cambia a `front-facing bust` / `left-side profile bust`)*
* **Subject:** `middle-aged man, 1.86m tall, slim build, light warm skin`
* **Face & Hair:** `short graying hair, trimmed gray-and-white beard and mustache, dark expressive eyebrows, brown eyes, warm open smile`
* **Outfit:** `brown fedora hat, worn brown leather explorer jacket, beige shirt, patterned tie, press badge lanyard, khaki cargo pants, brown leather boots, holding a microphone and notebook` *(en este caso específico, omite "no fedora, no explorer jacket" del negative)*

---

## Ejemplo 2: Personaje genérico (ej. Abogada / Deportista)

* **View:** `front-facing bust portrait`
* **Subject:** `35-year-old woman, 1.70m tall, athletic build`
* **Face & Hair:** `dark hair in a neat ponytail, light freckles, brown eyes, confident friendly smile`
* **Outfit:** `navy blue tailored blazer over a white shirt` *(para deportista: `breathable athletic t-shirt and sports watch`)*

---

## Consejo para automatizar en masa por la API

1. **Bloquea el estilo:** Mantén el texto de `[STYLE_LOCK]` idéntico carácter por carácter en las 200 llamadas.
2. **Consistencia por personaje (frontal → perfil → cuerpo):** Genera primero la vista **frontal**, guárdala y pásala como `image_reference` en las llamadas de **perfil** y **cuerpo entero** de ese mismo personaje. Así el rostro y la ropa no variarán entre vistas.

---

## Integración con el POC carbajones

Este prompt maestro se utiliza en el **Paso 3: Generar imágenes de Lucas y otros personajes** del POC-1, ahora adaptado al flujo local con **SDXL 1.0 en Vultr L40S**:

| Paso | Archivo Wiki.js | Contenido |
|------|----------------|-----------|
| Paso 1 | `paso-1-configuracion-vps` | Configurar VPS Vultr L40S + SDXL 1.0 |
| Paso 2 | `paso-2-instalar-dependencias` | Instalar dependencias (diffusers, transformers, accelerate, etc.) |
| Paso 3 | `paso-3-generar-imagenes` | Generar imágenes con prompt maestro + SDXL local |
| Paso 4 | `paso-4-generar-videos` | Generar imágenes y vídeos de los personajes |
| Paso 5 | `paso-5-montaje-final` | Montaje final y conclusiones |
| **Prompt Maestro** | `prompt-maestro-personajes` | **Este documento** — plantilla para las 200 llamadas API |

---

**URL en Wiki.js:** `http://localhost:3000/proyectos/carbajones/poc/poc-1-carbajones/prompt-maestro-personajes` (vía túnel SSH puerto 3000)

**Fecha:** 31 de diciembre de 2026

**Responsable:** Usuario (cliente) — información proporcionada externamente e integrada en la documentación del POC.