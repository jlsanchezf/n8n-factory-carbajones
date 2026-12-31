# GAP G1 — Investigación: ¿Puede Wan 2.2 / Stable Diffusion XL generar movimiento real de personajes hablando y caminando?

**Proyecto:** carbajones (PoC, micro, prospectivo, sin Taiga)  
**Fecha:** 31 de diciembre de 2026  
**Autor:** Subagente experto en generación de vídeo con IA y Stable Diffusion  
**Estado:** Documentación de investigación. No se ha escrito código de producto.

---

## 1. Contexto del GAP

El gap G1 plantea la duda central del proyecto: ¿es posible generar **movimiento real** (personajes caminando, hablando, gesticulando) en clips de 4-8 segundos usando Stable Diffusion XL y/o Wan 2.2? El objetivo del proyecto es producir cortos animados de 90 segundos con movimiento real, no imágenes estáticas ni cómics animados.

---

## 2. Hallazgos

### 2.1 ¿Es Stable Diffusion XL capaz de generar movimiento real?

**NO — de forma nativa.** Stable Diffusion XL (SDXL) es un modelo de **texto-a-imagen** (imagen estática). Por sí solo no genera vídeo ni movimiento temporal.

Para obtener movimiento con SDXL es necesario capas adicionales no nativas del modelo base:

| Enfoque con SDXL | Qué hace | Movimiento real |
|------------------|----------|-----------------|
| **SDXL + AnimateDiff** | Añade módulos temporales a SDXL para generar secuencias cortas | Movimiento limitado, estilo "difusión estable"; menor fluidez que modelos nativos de vídeo |
| **Stable Video Diffusion (SVD / SVD-XT)** | Image-to-video derivado de SDXL. Genera 14 o 25 frames (~4-6 segundos) | Movimiento moderado, a menudo descrito como "tipo presentación de diapositivas"; menos fluido que Wan 2.2 |
| **SDXL + ControlNet + warp/frame interpolation** | Secuencia de imágenes estáticas con interpolación | No es movimiento generativo real; es postprocesamiento sobre imágenes estáticas |

**Conclusión sobre SDXL:** No cumple el requisito de "movimiento real" de forma nativa ni óptima. Puede ser parte de un pipeline (imagen de referencia → vídeo con SVD), pero no es el modelo candidato idóneo para el objetivo del proyecto.

---

### 2.2 ¿Es Wan 2.2 capaz de generar movimiento real en clips de 4-8 segundos?

**SÍ.** Wan 2.2 es un modelo de **vídeo nativo** (text-to-video e image-to-video) desarrollado por Alibaba. Está diseñado específicamente para generar movimiento temporal coherente.

**Variantes relevantes de Wan 2.2:**

| Modelo | Tipo | Duración nativa | Resolución | FPS | Movimiento |
|--------|------|-----------------|------------|-----|------------|
| Wan 2.2 T2V-A14B | Texto → Vídeo | ~5 segundos | 480p / 720p | 16-24 | Complejo: caminata, gestos, cámara |
| Wan 2.2 I2V | Imagen → Vídeo | ~5 segundos (ampliable) | 480p / 720p | 16-24 | Animación de imagen estática |
| Wan 2.2 Animate | Imagen + vídeo de referencia → Vídeo | Hasta 120 s (plataformas hosteadas) | 480p / 720p | 16-24 | Replica expresiones faciales y movimientos corporales de un performer |
| Wan 2.2 S2V (Sound-to-Video) | Imagen + audio → Vídeo hablante | Variable (segmentos) | 480p / 720p | 16-24 | Lip-sync, expresiones faciales, movimiento de cabeza y cuerpo |

**Capacidades de movimiento verificadas:**
- ✅ Personajes caminando (locomoción corporal)
- ✅ Personajes hablando con sincronización labial (vía S2V o Animate con referencia de audio/vídeo)
- ✅ Expresiones faciales y gesticulación
- ✅ Movimiento de cámara (pans, tilts, dolly, orbital, crane)
- ✅ Interacción con objetos (moderada; depende del prompt y calidad de generación)
- ✅ Coherencia temporal entre frames (mejor que SVD)

**Duración de un clip individual:**
- **Nativo (T2V/I2V):** 5 segundos es el estándar oficial. Algunos despliegues locales permiten extender a 8-10 segundos con pérdida de calidad o coherencia.
- **Wan 2.2 Animate (hosteado):** Hasta 120 segundos reportado en plataformas específicas, pero no es el modo nativo estándar.
- **Para un corto de 90 segundos:** Se necesitan ~18 clips de 5 segundos (o ~11 clips de 8 segundos) unidos en postproducción.

**Comparativa de calidad de movimiento (Wan 2.2 vs. SVD):**

| Criterio | Wan 2.2 | Stable Video Diffusion (SVD/SVD-XT) |
|----------|---------|-------------------------------------|
| Fluidez de movimiento | Alta (movimiento natural, mecánica corporal coherente) | Media (a veces rígido, "tipo presentación") |
| Expresiones faciales | Buenas (especialmente con S2V/Animate) | Limitadas |
| Sincronización labial | Sí (S2V audio-driven) | No nativa |
| Estabilidad temporal (no parpadeo) | Muy buena | Media (bordes de cabello, texturas saltan) |
| Coherencia de identidad entre frames | Buena | Media |
| Duración nativa | 5 s | 4-6 s (14-25 frames) |

---

### 2.3 Duración máxima real de un clip generado

| Modelo / despliegue | Duración máxima por clip | Notas |
|---------------------|--------------------------|-------|
| Wan 2.2 T2V-A14B (nativo, oficial) | 5 segundos | Estándar de fábrica |
| Wan 2.2 T2V-I2V A14B (local, cuantificado) | 5-8 segundos | Posible extender con ajuste de pasos, pero calidad decrece |
| Wan 2.2 Animate (plataformas hosteadas tipo Higgsfield/wan25.ai) | Hasta 120 segundos | No es el modo nativo estándar; depende del proveedor |
| Stable Video Diffusion (SVD 14 frames) | ~4 segundos (a 6 fps) | 14 frames |
| Stable Video Diffusion (SVD-XT 25 frames) | ~6 segundos (a 6 fps) | 25 frames |
| **Requisito del proyecto (clip individual)** | **4-8 segundos** | **Cumplido por Wan 2.2 nativo (5 s estándar)** |

Para un corto de 90 segundos es obligatorio el **montaje de múltiples clips** (postproducción con FFmpeg o similar). Ningún modelo de código abierto actual genera un clip continuo de 90 segundos con movimiento real y coherencia de personaje.

---

### 2.4 Calidad de movimiento: expresiones faciales, cuerpo, objetos

**Expresiones faciales:**
- Wan 2.2 S2V (Sound-to-Video) genera lip-sync sincronizado con audio de entrada, junto con movimiento de cabeza, cejas y expresión facial coherente con el habla.
- Wan 2.2 Animate replica expresiones faciales de un vídeo de referencia (performer) sobre una imagen estática del personaje.
- Calidad: buena para uso en animación de PoC; no es calidad de producción cinematográfica final sin supervisión humana.

**Movimientos corporales:**
- Caminata, sentarse, gestos con las manos, giro de cuerpo: posibles mediante prompts de texto (T2V) o imagen de referencia (I2V/Animate).
- La locomoción completa (caminar por un escenario) es funcional pero puede requerir regeneraciones para evitar deslizamiento de pies o anatomía incorrecta.

**Interacción con objetos:**
- Moderada. Los modelos de vídeo generativo actuales (incluido Wan 2.2) tienen dificultades con interacciones físicas precisas (coger un objeto, abrir una puerta, tocarse la cara). Funcionan mejor con movimientos corporales sueltos y cámara.

**Conclusión de calidad:** Wan 2.2 permite movimiento real y creíble para un PoC de cortos animados, pero requiere control de calidad humano y posible regeneración de planos defectuosos (anatomía, manos, deslizamiento, incoherencias temporales).

---

### 2.5 GPU mínima necesaria (VRAM, CUDA)

**Wan 2.2 T2V/I2V A14B (modelo completo, 27B parámetros MoE, 14B activos por paso):**

| Despliegue | VRAM mínima | VRAM recomendada | GPU ejemplo | Tiempo por clip 5s @720p |
|------------|-------------|------------------|-------------|--------------------------|
| Oficial (sin offloading) | ~80 GB | ~80-96 GB | H100, A100 | N/A (referencia oficial) |
| ComfyUI fp8 + offloading | ~60 GB pico | ~64-80 GB | RTX 4090 (24 GB) solo con offloading agresivo a RAM | Lento |
| Cuantificado (WarpBit, GGUF, etc.) | ~24-30 GB | ~32 GB | RTX 4090 (24 GB) | ~31-56 segundos |
| Variantes pequeñas (1.3B, 5B) | ~8-12 GB | ~16 GB | RTX 3060/4060 Ti | Más rápido, menor calidad |

**Stable Video Diffusion (SVD/SVD-XT):**

| VRAM | GPU ejemplo | Tiempo por clip 25 frames |
|------|-------------|---------------------------|
| 8 GB | RTX 3060, 4060 (con tiling) | ~65-95 segundos |
| 12-16 GB | RTX 3060 12GB, 4060 Ti 16GB | ~38-62 segundos |
| 24 GB | RTX 3090, 4090 | ~16-41 segundos |

**CUDA:** Requerido para ejecución local eficiente (NVIDIA). Se puede ejecutar en CPU pero es inviable para producción.

**Resumen GPU mínima viable para PoC:**
- **Mínima funcional:** RTX 4090 (24 GB VRAM) con cuantificación fp8/offloading, o alquiler de GPU cloud (RTX 4090, A100, H100) por horas.
- **Mínima cómoda:** 2× RTX 4090 o 1× RTX 6000 Ada (48 GB) o A100 80 GB para Wan 2.2 A14B sin offloading extremo.
- **Alternativa cloud:** API de Wan 2.2 (fal.ai, Alibaba Model Studio, replicate, etc.) sin GPU propia.

---

### 2.6 ¿Es viable para producción de 90 cortos mensuales de 90 segundos?

**Cálculo de volumen:**

| Parámetro | Valor |
|-----------|-------|
| Cortos por mes | 90 |
| Duración por corto | 90 segundos |
| Clips por corto (5 s cada uno) | ~18 |
| Total clips al mes | ~1.620 |
| Regeneraciones estimadas (20-30% defectuosos) | ~324-486 clips extra |
| Total clips a generar | ~1.950-2.100 |

**Coste estimado (API cloud, diciembre 2026):**

| Proveedor | Precio por segundo | Coste por clip 5s | Coste mensual (2.100 clips) |
|-----------|-------------------|-------------------|------------------------------|
| Alibaba Model Studio (480p) | $0.015-0.02 | $0.075-0.10 | ~$158-210 |
| Alibaba Model Studio (720p/1080p) | $0.036-0.10 | $0.18-0.50 | ~$378-1.050 |
| fal.ai | $0.04-0.08 | $0.20-0.40 | ~$420-840 |
| Replicate (agregado) | $0.02-0.30 | $0.10-1.50 | ~$210-3.150 |

**Coste estimado (GPU local, RTX 4090, 24 GB):**

| Parámetro | Valor |
|-----------|-------|
| Tiempo por clip 5s @720p | 31-56 segundos |
| Clips por hora GPU | ~64-115 |
| Horas GPU al mes (2.100 clips) | ~18-33 horas |
| Coste cloud GPU (ej. $0.38-0,89/hora) | ~$7-29 (solo GPU activa) |
| Amortización hardware local | Depende de capex |

**Veredicto de viabilidad:**

| Dimensión | Viable | Comentario |
|-----------|--------|------------|
| Movimiento real (requisito funcional) | ✅ SÍ | Wan 2.2 cumple con clips de 5s, habla (S2V), caminar, gestos |
| Duración 4-8s por clip | ✅ SÍ | 5s nativo estándar; 8s posible con ajustes |
| 90 cortos × 90s al mes | ⚠️ PARCIAL | Viable técnicamente, pero requiere montaje de ~18 clips por corto y control de calidad humano |
| GPU local mínima | ⚠️ CONDICIONAL | RTX 4090 (24 GB) con cuantificación; mejor con GPU cloud o 2×4090 |
| Coste sostenible | ⚠️ DE PENDIENTE | Depende del coste por corto aceptable; API cloud económico en 480p, más caro en 720p |

**No es viable con SDXL solo.** SDXL no genera vídeo nativo. Con SVD (derivado de SDXL) la calidad de movimiento es inferior a Wan 2.2.

**Condiciones para proceder:**
1. Usar **Wan 2.2** como modelo de vídeo principal, no SDXL/SVD.
2. Planificar **postproducción obligatoria** para ensamblar ~18 clips por corto.
3. Incluir **control de calidad humano** y regeneración de planos defectuosos (estimado 20-30%).
4. Considerar **GPU cloud** (RTX 4090/A100 bajo demanda) o alquiler de API para evitar capex inicial elevado en el PoC.
5. Usar **S2V o Animate** para la parte de personajes hablando (lip-sync), no depender solo de T2V.

---

## 3. Recomendación

**PROCEDER — pero con condiciones y usando Wan 2.2, no Stable Diffusion XL.**

- **Descartar SDXL como generador de vídeo.** SDXL es imagen estática. No cumple el requisito de movimiento real.
- **Descartar SVD como modelo principal.** SVD genera movimiento limitado y de menor calidad que Wan 2.2; puede usarse como fallback barato para planos simples, no como motor principal.
- **Adoptar Wan 2.2 (T2V/I2V A14B)** como modelo de vídeo nativo. Es el candidato que mejor cumple: movimiento real, 5 segundos por clip, expresiones faciales, lip-sync vía S2V, caminata y gestos.
- **Planificar montaje de múltiples clips.** Ningún modelo genera 90 segundos continuos con coherencia. Se necesitan ~18 clips de 5 segundos por corto.
- **Probar en GPU cloud antes de comprar hardware local.** Un RTX 4090 (24 GB) con cuantificación puede ejecutar Wan 2.2, pero el A14B completo requiere ~60-80 GB sin offloading. Empezar con alquiler de GPU o API para validar el pipeline antes de invertir en hardware.

---

## 4. Riesgos

| Riesgo | Descripción | Impacto | Mitigación |
|--------|-------------|---------|------------|
| R1 | VRAM insuficiente para Wan 2.2 A14B local | Los modelos no cargan o fallan durante la generación | Usar cuantificación (fp8, WarpBit), offloading a RAM, o GPU cloud (A100/H100/RTX 4090) |
| R2 | Coherencia de personaje entre clips | Cada generación puede producir variaciones del personaje | Usar imágenes de referencia maestro, LoRA por personaje, I2V en lugar de T2V para mantener identidad |
| R3 | Sincronización labial imperfecta | Los personajes no parecen hablar de forma creíble | Usar Wan 2.2 S2V (audio-driven) o herramientas externas (Wav2Lip); aceptar sincronización aproximada en PoC |
| R4 | Planos defectuosos (anatomía, manos, deslizamiento) | 20-30% de clips pueden necesitar regeneración | Implementar control de calidad humano y regeneración inteligente de planos fallidos |
| R5 | Coste de GPU cloud desproporcionado | El modelo de negocio no es sostenible | Medir coste por corto en prototipo; optimizar con modelos locales, cuantificación y apagado automático de GPU |
| R6 | Disponibilidad de GPU (colas, stock) | No se puede generar cuando se necesita | Varios proveedores GPU (Vultr, RunPod, servidor propio) y planificación de arranques |
| R7 | Licencias de modelo no permiten uso comercial | No se puede explotar comercialmente los cortos | Verificar licencias de Wan 2.2 antes de uso comercial; priorizar modelos con licencia permisiva |
| R8 | Interacción con objetos limitada | Dificultad para coger objetos, abrir puertas, etc. | Diseñar guiones que minimicen interacciones físicas complejas; usar postproducción si es necesario |
| R9 | Montaje manual de ~18 clips por corto | Carga de trabajo en postproducción | Automatizar montaje con FFmpeg; implementar director de escena IA para generar prompts y programación |

---

## 5. Próximo subagente recomendado

**Subagente: Especialista en IA / ML Engineer con experiencia en modelado de vídeo generativo (Wan 2.2, ComfyUI, cuantificación de modelos).**

Justificación: Tras confirmar que Wan 2.2 es técnicamente viable para el GAP G1, el siguiente paso es un especialista que pueda:
1. Configurar y probar Wan 2.2 localmente o en GPU cloud (VRAM, offloading, cuantificación).
2. Validar la generación de clips de 4-8 segundos con personajes hablando y caminando.
3. Probar Wan 2.2 S2V para sincronización labial y Animate para expresión corporal.
4. Definir el pipeline de generación → montaje → control de calidad.
5. Verificar licencias comerciales de Wan 2.2 (riesgo R7).

Este subagente debe ejecutarse **antes** de cualquier decisión de compra de hardware o contratación de API cloud a escala.

---

## 6. Fuentes consultadas

- Hugging Face: `Wan-AI/Wan2.2-T2V-A14B`, `Wan-AI/Wan2.2-S2V-14B`
- GitHub: `Wan-Video/Wan2.2`
- TensorCore / Eurokommerz / LTX.io / willitrunai.com: VRAM requirements Wan 2.2
- Stability.ai: Stable Video Diffusion (SVD/SVD-XT)
- Higgsfield, wan25.ai, apixo.ai: Wan 2.2 Animate duraciones y capacidades
- fal.ai, Alibaba Model Studio, replicate: Precios API Wan 2.2
- onie.net, lyceum.technology: Coste GPU cloud Wan 2.2
- CSDN / adg.csdn.net: Comparativa Wan 2.2 vs Stable Video Diffusion
- SandBase, comfyui-wiki.com: Wan 2.2 S2V documentación

---

**Fin del documento. No se ha escrito código de producto.**