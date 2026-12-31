# CHARACTER SHEETS / MODEL SHEETS — Guía Técnica para Animación 2D Cartoon

**Proyecto:** carbajones — Cortos animados con IA generativa, ambientados en Oviedo, España  
**Estilo visual:** 2D comic cartoon, bold black ink outlines, flat vibrant colors, crisp cel-shading, expressive friendly facial features, isolated on pure transparent background  
**Motor de generación:** SDXL 1.0 local (Vultr L40S, 48 GB VRAM) + IP-Adapter para consistencia de personaje  
**Animación:** Video real (image-to-video / I2V), Wan 2.2 (TI2V-5B / I2V-A14B) como modelo objetivo  
**Estado:** Documento técnico de referencia, aplicable directamente al flujo de producción de carbajones  
**Versión:** 1.0  
**Fecha:** 31 de diciembre de 2026

---

## 1. Propósito y alcance de este documento

Este documento define cómo preparar los **character sheets** (también llamados *model sheets*) de los personajes del proyecto carbajones para que sirvan como:

1. **Referencia de producción** para mantener la identidad del personaje en todos los planos del corto.
2. **Input visual para IP-Adapter en SDXL**, generando las distintas vistas (frontal, perfil, trasero, expresiones) sin perder la identidad.
3. **Primer frame / referencia para generación de video** (image-to-video, Wan 2.2 I2V) con movimiento real.

**No se inventan capacidades de modelo.** Toda recomendación de flujo, pesos, resoluciones y nodos está respaldada por fuentes técnicas consultadas (SDXL + IP-Adapter, ControlNet Canny, Wan 2.2 I2V, LayerDiffuse/BiRefNet para fondo transparente, etc.).

---

## 2. Glosario: qué es cada cosa

| Término | Qué muestra | Para qué sirve en carbajones |
|---------|-------------|------------------------------|
| **Character sheet / Model sheet** | Documento completo de un personaje: turnaround, expresiones, poses, paleta, notas | Referencia maestra que todos los pasos de generación respetan |
| **Turnaround** | Mismo personaje, misma pose, mismo tamaño, visto desde varios ángulos (frente, 3/4, perfil, espalda) | Permite al modelo entender el volumen y girar el personaje sin inventar geometría |
| **Expression sheet** | Cabeza y hombros del personaje en distintas emociones | Animación facial y sincronización labial (lip-sync) |
| **Pose sheet** | Cuerpo completo en acciones clave (caminar, hablar, gesticular, sentarse) | Referencia para planos de movimiento en video |
| **Lineup sheet** | Varios personajes uno al lado del otro con líneas de altura compartidas | Comparar tamaños relativos entre el elenco de Oviedo; **no usarse como input de IP-Adapter** |
| **IP-Adapter** | Adaptador ligero (~22–100 MB) que inyecta una imagen de referencia en SDXL mediante cross-attention imagen-texto | Mantener la identidad del personaje entre vistas y entre generaciones de video |

> **Diferencia clave:** un *turnaround* es solo la fila de vistas rotadas. Un *model sheet* es el documento completo (turnaround + proporciones + expresiones + notas). En la práctica para carbajones, una sola imagen por personaje puede combinar ambos.

---

## 3. Elementos mínimos que debe incluir un character sheet

Según las convenciones de animación 2D (Toon Boom, Adobe Firefly, SCAD, Pixel Teriyaki) y lo que SDXL/IP-Adapter necesitan para no derivar, el mínimo viable para cada personaje de carbajones es:

### 3.1 Turnaround obligatorio (5 vistas)
- **Front** (frontal): vista de cara, la más usada; ancla de identidad.
- **3/4 izquierda** (tres cuartos girado a la izquierda): enseña cómo transitan los rasgos faciales.
- **Side / Profile izquierdo** (perfil): nariz, pelo, mochila y accesorios cambian de forma aquí; el modelo ya tiene bastante material de entrenamiento para perfiles, por lo que es más estable que el 3/4.
- **Back** (espalda): fácil de olvidar, es donde falla el pelo largo/corto y la postura característica.
- **3/4 derecha** (opcional): puede omitirse si el personaje es simétrico; el modelo puede espejar el 3/4 izquierdo. Si hay asimetrías (cicatriz, mochila al lado, mechón), generarla.

**Regla de oro (fuente: Apatero, 2026):** cinco vistas es el mínimo que permite interpolar cualquier ángulo de 0 a 360 grados sin que el modelo alucine geometría nueva. Dos vistas (frente + perfil) no son una sheet, son dos fotos.

### 3.2 Expresiones faciales
Mínimo 5–6 expresiones, dibujadas a la **misma altura y ángulo de cabeza** que el turnaround para que sean comparables:
- Neutral (obligatoria, usada en casi todos los planos)
- Feliz / sonriente
- Triste
- Enojada / enfadada
- Sorprendida
- Asustada / nerviosa
- Una expresión de firma del personaje (opcional, según personalidad)

Si hay lip-sync, añadir formas de boca (fonemas) para los diálogos del corto.

### 3.3 Líneas de guía (proporciones)
Líneas horizontales compartidas por todas las vistas que marquen:
- Parte superior de la cabeza
- Línea de los ojos
- Hombros
- Cintura
- Rodillas
- Pies

Todas las vistas deben tener la **misma altura total** y tocar las mismas líneas. Si los ojos cambian de altura entre el frente y el perfil, algo está mal.

### 3.4 Paleta de colores y detalles fijos
- Muestras de color plano (hex) para piel, pelo, ojos, ropa principal, accesorios y color de sombra (cel-shading).
- Notas cortas junto a los dibujos: "orejas siempre puntiagudas", "mochila azul oscuro", "cuatro dedos por mano" (estilo cartoon), etc.

### 3.5 Fondo
**Fondo transparente puro (alpha canal).** Nada de gradientes, sombras proyectadas ni escenarios de Oviedo en la sheet. El personaje debe estar aislado para poder componerlo después sobre cualquier fondo.

---

## 4. Mejor disposición / plantilla de vistas en una sola imagen

### 4.1 ¿Una imagen por personaje o varios personajes en la misma sheet?

**Decisión para carbajones: UNA character sheet por personaje. Nunca mezclar varios personajes en la misma imagen de entrada a IP-Adapter.**

Justificación técnica:
- IP-Adapter codifica la imagen de referencia con CLIP Vision, que **recorta al centro en 224×224** (fuente: tencent-ailab/IP-Adapter README). Si pones dos personajes uno al lado del otro, el recorte central captura a ambos o a la mitad de cada uno, y la identidad se diluye.
- Para video I2V (Wan 2.2), el primer frame de referencia debe ser un solo personaje, bien encuadrado, para que el modelo ancle la identidad.
- El *lineup sheet* (varios personajes con líneas de altura compartidas) es útil como **documento de producción humano**, pero no como input generativo.

**Excepción:** un lineup puede generarse una sola vez como referencia visual interna del equipo, pero no se usa en el pipeline de IP-Adapter ni de video.

### 4.2 Plantilla recomendada para una sheet de un personaje

Dado que SDXL trabaja nativo a **1024×1024** y que IP-Adapter prefiere imágenes cuadradas (centro-crop 224×224), la disposición más eficiente es:

#### Opción A — Tiras horizontales (recomendada para IP-Adapter y para recorte automático)
```
Fila 1 (turnaround):   [Front] [3/4 Izq] [Perfil Izq] [Espalda] [3/4 Der]
Fila 2 (expresiones):  [Neutral] [Feliz] [Triste] [Enojo] [Sorpresa]
```
Cada celda es un cuadrado del mismo tamaño (ej. 512×512 si la sheet es 2560×1024, o 768×768 si es 3840×1536). Todas las vistas en la misma fila comparten las líneas de guía horizontales.

#### Opción B — Columna vertical (útil si se genera vista por vista y se ensambla después)
```
[Front]
[3/4 Izq]
[Perfil Izq]
[Espalda]
[3/4 Der]
[Expresiones...]
```

**Recomendación práctica:** generar cada vista como **imagen individual cuadrada** (1024×1024 o 832×1216 para cuerpo completo) y ensamblar la sheet en post-producción con Pillow. Así cada vista puede usarse de forma independiente como referencia para IP-Adapter o como primer frame de Wan 2.2, sin tener que recortar celdas de una imagen grande que pierda resolución por celda.

### 4.3 ¿Cuánta resolución por celda?

SDXL es nativo 1024×1024. Si haces una sheet de 5 vistas en fila a 1024×1024 cada una, la sheet mide 5120×1024, lo que excede lo cómodo para un solo paso de difusión y diluye los latents por celda. Por eso:

- **Mejor:** generar cada vista por separado a 1024×1024 (frontal y expresiones) o 832×1216 (cuerpo completo en vertical), y ensamblar después.
- **Si se genera una sheet de una sola vez:** usar un modelo que responda bien a la palabra clave `character sheet` en el prompt (no todos los checkpoints SDXL lo hacen igual; probar en el checkpoint elegido del L40S), ControlNet Canny para respetar el contorno del layout, y IP-Adapter FaceID para copiar el rostro.

---

## 5. Preparación para generación de video (image-to-video / Wan 2.2)

### 5.1 Principio: el character sheet no se mete entero al generador de video

Wan 2.2 I2V toma **una imagen de referencia como primer frame** y la anima según el prompt de movimiento. Si le pasas una sheet con 5 vistas, el modelo intentará animar todas a la vez y el resultado se romperá (miembros extra, superposición de vistas).

**Flujo correcto:**
1. Del character sheet, extraer la **vista frontal** como imagen de referencia principal para Wan 2.2 I2V.
2. Para planos de perfil o espalda, usar la vista correspondiente como referencia de ese plano específico.
3. Las expresiones se usan como referencia para primer plano (close-up) de cara.

### 5.2 Características de la referencia para Wan 2.2 I2V
- Personaje de **frente o semi-frente**, bien encuadrado, rostro visible y sin oclusiones.
- **Iluminación plana frontal**, sombras débiles. Evitar contraluz o rim lighting dramático: el modelo lo leería como estructura ósea.
- Especificar en el prompt: color de pelo, color de ojos, textura de ropa.
- Usar **IP-Adapter** como refuerzo de consistencia (peso 0.60–0.80; ajustar en incrementos de 0.05 si el rostro se deforma). Fuente: presets prácticos para Wan2.2 I2V (RTX 5070 Ti, 2025) y ComfyUI Wan2.2 Animate.

### 5.3 Ajustes recomendados para Wan 2.2 I2V (personajes de pie / corta duración)
| Parámetro | Valor recomendado | Nota |
|-----------|-------------------|------|
| Resolución | 1280×720 (720p) | 1536×864 posible para versión final |
| Duración por plano | 6–8 segundos | Máximo 8 s según `MAX_VIDEO_DURATION_SECONDS` del proyecto |
| FPS | 12–16 | Suficiente para personajes de pie; reduce tiempo de render |
| Motion / Strength | 0.15–0.30 | Valores >0.3 rompen el atuendo y la forma del rostro |
| CFG / Guidance | 4.5–6.0 | |
| Steps | 18–26 | ~20 con KSampler / DPM++ 2M o Euler a |
| Seed | Fijo | Solo variar intencionalmente para tomas alternativas |
| Movimiento permitido | Flequillo, mechones, puños, parpadeo, respiración sutil | Evitar desplazamientos grandes de cámara |

> Fuente: notas de presets para Wan2.x en RTX 5070 Ti (2025) y documentación de Wan2.2 I2V-A14B (GitHub Wan-Video/Wan2.2). El modelo 14B necesita ~80 GB VRAM para generación directa; en el L40S de 48 GB se usará offloading de modelo o la variante 5B según lo que el servidor GPU de Vultr permita.

### 5.4 Fondo en video
- El personaje se genera sobre **fondo transparente** (PNG RGBA) y se compón sobre el fondo de Oviedo después con FFmpeg / Capas.
- Si se genera directamente con fondo, usar un **color sólido uniforme** (no gradiente) para evitar parpadeo y que el personaje no se vea borroso cuando el fondo se mueva.

---

## 6. Resolución y formato óptimos

### 6.1 Para generación en SDXL (imágenes de referencia y vistas)
| Uso | Resolución | Formato | Nota |
|-----|-----------|---------|------|
| Vista individual (frontal, expresiones) | 1024×1024 | PNG | Nativo de SDXL; mejor para IP-Adapter |
| Cuerpo completo (turnaround de cuerpo entero) | 832×1216 o 1024×1536 | PNG | Proporción 2:3 portrait; evita rostros demasiado pequeños |
| Sheet ensamblada (archivo de archivo) | Según disposición | PNG | Máximo calidad, sin pérdida |
| Referencia para video I2V | 1280×720 o 1024×1024 | PNG | Seguir relación de aspecto del input en Wan 2.2 |

### 6.2 Fondo transparente
- **PNG con canal alfa (RGBA)** es el formato óptimo para personajes aislados.
- SDXL no genera nativamente transparencia; usar uno de estos enfoques:
  1. **LayerDiffuse** (para sprites con fondo transparente directamente en SDXL) — fuente: vn-comfyui-gen SKILL.md.
  2. Generar sobre fondo blanco/gris plano y remover fondo con **BiRefNet** o **RMBG** en un paso posterior (una sola pasada para todas las celdas de la sheet).
  3. En ComfyUI: nodos de remove background tras la generación.

### 6.3 ¿Por qué no 512×512 ni JPG?
- 512×512 obliga a IP-Adapter a adivinar detalles de ojos e iris; al escalar después, los ojos se ven borrosos.
- **JPG no soporta transparencia** y tiene pérdidas; descartar para character sheets. Usar PNG (o WEBP si se necesita compresión, pero PNG es el estándar de producción).

---

## 7. Organización de múltiples personajes

### 7.1 Regla: una sheet por personaje
Cada personaje de carbajones (ej. el protagonista, el secundario, el personaje de Oviedo) tiene su propio directorio y su propia sheet:

```
storage/characters/
├── ana/
│   ├── sheet_front_1024.png
│   ├── sheet_3q_left_1024.png
│   ├── sheet_profile_left_1024.png
│   ├── sheet_back_1024.png
│   ├── sheet_expressions_1024.png
│   ├── sheet_assembled.png          (opcional, archivo de archivo)
│   └── meta.json                    (metadatos, ver sección 8)
├── luis/
│   └── ...
└── abuelo/
    └── ...
```

### 7.2 ¿Cuándo sí tiene sentido mezclar personajes?
Solo en un **lineup sheet** para referencia humana de escalas relativas (quién es más alto, complexión distinta). Este lineup no se usa como input de IP-Adapter ni de video. Cada personaje sigue teniendo su sheet individual para generación.

---

## 8. Metadatos que acompañan a cada character sheet

Cada carácter debe incluir un archivo `meta.json` (sidecar) con toda la información necesaria para reproducir y mantener la consistencia. Ejemplo de esquema:

```json
{
  "character_id": "ana",
  "nombre": "Ana",
  "proyecto": "carbajones",
  "version": "1.0",
  "fecha_creacion": "2026-12-31",
  "estilo": "2D comic cartoon, bold black ink outlines, flat vibrant colors, crisp cel-shading",
  
  "proporciones": {
    "altura_en_cabezas": 6,
    "complexion": "delgada",
    "complexion_notas": "Hombros estrechos, postura erguida"
  },
  
  "colores_exactos": {
    "piel": "#F5D7A8",
    "pelo": "#C41E3A",
    "ojos": "#2E5C8A",
    "ropa_principal": "#FFFFFF",
    "accesorio_principal": "#2E5C8A",
    "sombra_cel": "#B08D68",
    "contorno_ink": "#000000"
  },
  
  "accesorios": [
    {"nombre": "mochila", "color": "#2E5C8A", "posicion": "espalda"},
    {"nombre": "lazo_pelo", "color": "#C41E3A", "posicion": "lateral_izquierdo"}
  ],
  
  "detalles_fijos": [
    "cuatro dedos por mano",
    "orejas puntiagudas",
    "flequillo siempre cubre ceja izquierda"
  ],
  
  "vistas": {
    "front": {"archivo": "sheet_front_1024.png", "ip_adapter_weight": 1.0, "nota": "anchor de identidad"},
    "3q_left": {"archivo": "sheet_3q_left_1024.png", "ip_adapter_weight": 0.85},
    "profile_left": {"archivo": "sheet_profile_left_1024.png", "ip_adapter_weight": 0.75},
    "back": {"archivo": "sheet_back_1024.png", "ip_adapter_weight": 0.60},
    "3q_right": {"archivo": null, "nota": "espejado de 3q_left (personaje simétrico)"}
  },
  
  "expresiones": [
    "neutral", "feliz", "triste", "enojado", "sorprendido", "asustado"
  ],
  
  "prompt_positivo_base": "2D comic cartoon, bold black ink outlines, flat vibrant colors, crisp cel-shading, expressive friendly facial features, isolated on pure transparent background, [vista], [descripcion]",
  "prompt_negativo_base": "deformed, ugly, bad anatomy, blurry, low quality, worst quality, text, watermark, logo, gradient background, shadow, extra limbs, three legs",
  
  "video_i2v": {
    "modelo": "Wan 2.2 I2V-A14B",
    "referencia_principal": "sheet_front_1024.png",
    "ip_adapter_weight_video": 0.70,
    "motion_strength": 0.20,
    "fps": 12,
    "duracion_maxima_segundos": 8,
    "resolucion": "1280x720"
  },
  
  "seeds": {
    "front": 42,
    "3q_left": null,
    "profile_left": null,
    "back": null
  },
  
  "notas_produccion": "Generar frente primero; todas las otras vistas usan el frente como IP-Adapter anchor."
}
```

**Campos obligatorios mínimos:** `character_id`, `colores_exactos` (hex), `vistas` con archivos y pesos de IP-Adapter, `prompt_positivo_base`, `prompt_negativo_base`, `video_i2v.referencia_principal`.

---

## 9. Técnicas de consistencia entre vistas y expresiones

### 9.1 El frente es el ancla (load-bearing reference)
- Generar primero la **vista frontal**, expresión neutral, iluminación frontal plana, mirada directa a cámara.
- Toda vista posterior se genera con el frente como **IP-Adapter anchor**, no como descripción de texto solamente.
- Si el frente tiene un defecto, toda la sheet lo hereda. Revisar y aprobar el frente antes de continuar.

### 9.2 Pesos de IP-Adapter por vista (rangos prácticos, fuente: Apatero 2026 + Yukigf 2026)
| Vista | Peso IP-Adapter recomendado | Comportamiento si es demasiado alto |
|-------|----------------------------|-------------------------------------|
| Front (anchor) | 1.0 (es la referencia) | — |
| 3/4 izquierda | 0.85 | >0.9 aplana el rostro y quita expresión |
| Perfil lado | 0.75 | — |
| Espalda | 0.60 | >0.75 fuerza rasgos del frente que no se ven desde atrás |
| Expresiones | 0.45–0.65 | >0.7 transfiere pose congelada y expresiones rígidas |

Ajustar en incrementos de 0.05. Si el rostro se deforma, bajar peso o reducir Motion en video.

### 9.3 Iluminación idéntica en todas las vistas
- Misma iluminación frontal plana (estilo softbox), sin sombras laterales dramáticas.
- Las sombras laterales se leen como estructura ósea y hacen que el modelo "invente" huesos en otras vistas.

### 9.4 Mismo tamaño y líneas de guía
- Todas las vistas del turnaround a la misma altura, tocando las mismas líneas horizontales (cabeza, ojos, hombros, cintura, pies).
- Las expresiones se dibujan al mismo tamaño de cabeza y ángulo que el turnaround.

### 9.5 Rescate de vistas que derivan (3/4 especialmente)
El 3/4 es la vista más propensa a drift (el modelo rota el rostro ~45° y pierde identidad). Si se desvía:
- No regenerar desde cero.
- Hacer **img2img** sobre el resultado derivado con denoise ~0.35 y el frente reaplicado como IP-Adapter anchor. Esto devuelve los rasgos al sitio sin perder la pose conseguida.

### 9.6 Espalda: pelo y postura
Desde atrás, SDXL tiende a poner pelo medio-largo ondulado genérico independientemente del peinado del frente.
- Sobredescrivir el pelo en el prompt de la espalda (largo, textura, parted, capas).
- Especificar explícitamente la postura característica (hombros caídos, inclinación, peso en una pierna).

### 9.7 Paleta bloqueada
- Usar los hex exactos definidos en `meta.json` en todos los prompts y revisar que no aparezcan colores extra.
- El contorno de tinta negra (`#000000`) debe mantenerse en todas las vistas para el estilo comic.

### 9.8 Semillas y reproducción
- Fijar seed para la vista frontal.
- Para vistas posteriores, dejar que la semilla varíe libremente con el frente como IP-Adapter anchor: los poses se ven más naturales que forzando la misma seed con distintas etiquetas de ropa (la trayectoria de difusión diverge temprano).

### 9.9 ControlNet Canny opcional
Si se genera la sheet completa de una vez, usar **ControlNet Canny SDXL** (modelo `diffusers_xl_canny_mid`) con peso 0.4, inicio en step 0 y fin en 0.5, para copiar el contorno del layout sin que el modelo invente geometría extra. Verificar siempre la preimagen Canny antes de generar.

---

## 10. Flujo de trabajo paso a paso con SDXL + IP-Adapter

### Paso 1 — Generar el frente (anchor)
- Checkpoint SDXL elegido en el L40S (probar cuál responde mejor a `character sheet` si se genera la sheet de una vez; si no, generar vistas sueltas).
- Prompt: `2D comic cartoon, bold black ink outlines, flat vibrant colors, crisp cel-shading, expressive friendly facial features, isolated on pure transparent background, front view, facing camera, symmetrical, neutral expression, [descripcion del personaje]`
- Negative: `deformed, ugly, bad anatomy, blurry, low quality, worst quality, text, watermark, logo, gradient background, shadow, extra limbs`
- Tamaño: 1024×1024 (rostro/expresión) o 832×1216 (cuerpo completo).
- Fijar seed. Aprobar antes de continuar.

### Paso 2 — Generar las otras vistas con IP-Adapter
- Usar el frente como `ip_adapter_image` con `ip-adapter-plus_sdxl` o `ip-adapter-faceid-plusv2_sdxl` (para rostros).
- Pesos según tabla de la sección 9.2.
- Prompt por vista: añadir `three quarter view`, `side profile`, `back view`, `facing away`, etc.
- ControlNet Canny opcional si se genera layout completo.

### Paso 3 — Expresiones
- Generar a partir del frente con IP-Adapter peso bajo (0.45–0.65) para que el cuerpo se mantenga y solo cambie la cara.
- O usar inpainting sobre la región de la cara (frente a barbilla, oreja a oreja) con denoise 0.6–0.75.
- Todas las expresiones al mismo tamaño de cabeza y ángulo.

### Paso 4 — Quitar fondo (transparente)
- Si se generó sobre fondo blanco/plano: pasar por **BiRefNet** o **RMBG** para remover fondo en lote (todas las celdas/vistas de una pasada).
- O generar directamente con **LayerDiffuse** para fondo transparente nativo.
- Exportar como **PNG RGBA**.

### Paso 5 — Ensamblar sheet (archivo de archivo)
- Con Pillow, disponer las vistas individuales en la plantilla elegida (tira horizontal de 5 vistas + tira de expresiones).
- Mantener cada celda cuadrada y del mismo tamaño.
- Guardar `sheet_assembled.png` como referencia de producción.

### Paso 6 — Preparar referencias para video (Wan 2.2 I2V)
- Extraer la vista frontal como imagen de referencia principal.
- Para planos de perfil/espalda, usar la vista correspondiente.
- Resolución 1280×720 o 1024×1024 según el plano.
- Fondo transparente o color sólido uniforme.

### Paso 7 — Guardar metadatos
- Escribir `meta.json` por personaje (esquema de la sección 8).
- Guardar prompts positivos/negativos usados, pesos de IP-Adapter, seeds y versiones de modelos.

---

## 11. Checklist de producción / criterios de aceptación

Antes de dar por válida una character sheet de un personaje de carbajones:

- [ ] Una sheet por personaje (no varios en la misma imagen de entrada a IP-Adapter).
- [ ] 5 vistas mínimas: frente, 3/4 izquierda, perfil izquierdo, espalda, (3/4 derecha si asimetría).
- [ ] 5–6 expresiones incluidas, mismo tamaño de cabeza y ángulo que el turnaround.
- [ ] Líneas de guía compartidas: cabeza, ojos, hombros, cintura, pies alineadas en todas las vistas.
- [ ] Todas las vistas a la misma altura total.
- [ ] Fondo transparente puro (PNG con alpha), sin sombras proyectadas ni gradientes.
- [ ] Colores exactos documentados en hex en `meta.json`.
- [ ] Contorno de tinta negra (`#000000`) consistente en todas las vistas.
- [ ] Vista frontal aprobada como ancla de identidad.
- [ ] Pesos de IP-Adapter registrados por vista en `meta.json`.
- [ ] Cada vista disponible como imagen individual independiente (no solo dentro de la sheet ensamblada).
- [ ] Vista frontal preparada como referencia para Wan 2.2 I2V.
- [ ] `meta.json` completo y versionado junto a las imágenes.

---

## 12. Fuentes y referencias consultadas

- Adobe Firefly — Character design sheets and templates (2026): turnaround, altura y proporciones, lineup.
- Toon Boom Help Centre — Character Design 03: Finalizing character sheets (lineup, turnaround, action poses, expression sheet).
- Charagacha — Character Design Sheet: Model Sheets and Turnarounds (2026): mínimo 3 vistas, estándar 5.
- Kizen — How to make a character sheet for animation (2026): turnaround 4 ángulos, 5–6 expresiones, lock list.
- Pixel Teriyaki — How to Build a Character Design Model Sheet in 7 Steps (2026): turnaround, expresión misma altura/ángulo, 6–10 expresiones.
- Nextorax Solutions — Character Reference Sheet (2026): front, 3/4, side, back; guías de altura.
- Aethel Animation Lab — The model sheet: your character from every side: líneas de guía, expresiones, notas.
- Creative Bloq — Character sheets for 3D modellers: 15 tips (2019).
- Island Class — How to Draw a Character Turnaround (2026): 5 vistas estándar.
- SCAD — Animation Design Challenge: Character Sheets (2018): 3–6 expresiones, poses secundarias.
- Stable Diffusion Art — Consistent character from different viewing angles (2024): ControlNet Canny SDXL peso 0.4, IP-Adapter FaceID Plus v2, ADetailer, 1024×1024.
- Apatero — AI Character Sheet Workflow (2026): 5 vistas, frente como ancla, pesos 0.85 (3/4) / 0.75 (perfil) / 0.60 (espalda), rescate img2img denoise 0.35, sheet 5×1 horizontal.
- Apatero (apatero.ai) — Character Sheet from One Reference Workflow (2026): iguales conceptos de 5 vistas y frente ancla.
- Yukigf — Consistent Anime Character Generation Guide: IP-Adapter (2026): pesos 0.45–0.65, 832×1216 / 1024×1024, no forzar misma seed.
- tencent-ailab / IP-Adapter (GitHub): center crop 224×224, square images preferidas, escala 0.5 equilibrada.
- Hugging Face diffusers docs — IP-Adapter: set_ip_adapter_scale, carga de adaptadores en SDXL.
- RunComfy — Consistent Character Creator in ComfyUI: multiview, emociones, hoja de personaje.
- ghost-logic / character-view-generator (Hugging Face Spaces): vista angles predefinidos, IP-Adapter FaceID con SDXL base, 1024×1024.
- sprite_forge / ai_combat (GitHub): sheets de frames, remover fondo con BiRefNet en lote, IP-Adapter sobre figura recortada.
- vn-comfyui-gen SKILL.md: LayerDiffuse para fondo transparente, expresiones por inpainting.
- GitHub — Wan-Video/Wan2.2: I2V-A14B, 1280×720, primer frame = referencia.
- ComfyUI — Wan2.2 Animate workflow: Mix/Move modos, referencia de imagen, múltiples referencias por sección.
- dgx-spark-notes — Wan 2.2 TI2V-5B I2V: start_image como primer frame, negativo contra terceras piernas.
- RunComfy — Wan2.2 Animate in ComfyUI: referencia de rostro clara, IP-Adapter para identidad.
- silicavision — Wan 2.2 en ComfyUI: modelos 5B / 14B I2V, tamaño y frame count.
- CivArchive — SVI 2.0 pro: múltiples referencias como workaround para consistencia entre secciones.
- note.com — Wan2.x presets para personaje de pie: resolución 1280×720, FPS 12–16, motion 0.15–0.30, CFG 4.5–6.0, steps 18–26, IP-Adapter 0.60–0.80.
- Runware — SDXL docs: PNG para transparencia, tamaño 128–2048 step 8.

---

## 13. Próximos pasos recomendados para el proyecto carbajones

1. Seleccionar y descargar el checkpoint SDXL base en el servidor GPU de Vultr (L40S, 48 GB VRAM) que mejor responda al estilo 2D comic cartoon y a la palabra clave `character sheet`.
2. Crear la carpeta `storage/characters/[personaje]/` y generar la vista frontal de cada personaje como ancla.
3. Generar las 4 vistas restantes y la hoja de expresiones con IP-Adapter usando los pesos de la sección 9.2.
4. Remover fondos (BiRefNet o LayerDiffuse) y exportar PNG RGBA.
5. Escribir `meta.json` por personaje y versionarlo en Git.
6. Probar la vista frontal como referencia en Wan 2.2 I2V con los ajustes de la sección 5.3.
7. Documentar en Wiki.js (`proyectos/carbajones/`) las sheets aprobadas y sus metadatos.

---

*Fin del documento. Este guía es aplicable directamente al flujo de producción de carbajones y debe revisarse cada vez que se incorpore un nuevo personaje o se cambie el modelo de generación de video.*
