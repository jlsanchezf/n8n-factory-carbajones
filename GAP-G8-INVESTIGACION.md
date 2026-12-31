# GAP G8 — Generación de escenas reconocibles de Oviedo con IA

**Proyecto:** carbajones (PoC, micro, prospectivo, sin Taiga)  
**Objetivo:** Cortos animados de 90 segundos ambientados en Oviedo real  
**Escenarios requeridos:** Plaza de la Catedral, Plaza del Fontán, Campo San Francisco, Calle Gascona, Calle Uría, Plaza Escandalera, Ayuntamiento, Parque de Invierno, Calle Mon, Monte Naranco  
**Requisito del cliente:** Escenarios reconocibles, no ciudades ficticias genéricas  
**GAP detectado:** "No hay experiencia en generación de escenas reales de Oviedo con IA. La IA puede no generar localizaciones reconocibles, lo que rompe el requisito de ciudad real."

---

## Hallazgos

### 1. ¿Es posible generar escenas reconocibles de Oviedo (monumentos, calles, plazas específicas) con modelos de imagen y vídeo de IA actuales?

**Sí, pero no de forma nativa ni "out of the box".** Los modelos base de generación de imagen y vídeo (Midjourney, DALL-E, Stable Diffusion XL, Flux.1, Imagen, Kling, Runway, Luma, etc.) no conocen Oviedo como ubicación geográfica específica. Si se pide simplemente "Plaza de la Catedral de Oviedo" en el prompt, el resultado será una plaza catedralicia genérica o una alucinación arquitectónica, no el monumento real de Oviedo.

Lo que sí es posible es anclar la identidad del lugar mediante **condicionamiento visual** sobre imágenes de referencia reales de Oviedo:

- **Imagen:** SDXL / Flux.1 + IP-Adapter (referencia visual sin entrenamiento) + LoRA (fine-tune ligero sobre fotos de Oviedo) + ControlNet (estructura, composición, profundidad) + img2img/inpainting para ajustes locales.
- **Vídeo:** Workflows tipo ComfyUI con AnimateDiff, IP-Adapter + ControlNet por frame, reference-to-video (Kling, Seedance, etc.), generación de keyframes consistentes + interpolación, y ensamblaje externo (DaVinci Resolve / Premiere).

**Conclusión:** Es técnicamente factible, pero requiere un pipeline de producción construido alrededor de fotos reales de Oviedo, no solo prompts de texto.

### 2. ¿Qué técnicas existen para mantener la identidad de un lugar (LoRA, IP-Adapter, imágenes de referencia, inpainting)?

| Técnica | ¿Entrenamiento? | Fidelidad de identidad | Uso para escenarios de Oviedo |
|---|---|---|---|
| **IP-Adapter** (SDXL, Flux Redux) | No (inmediato) | Media-alta | Inyecta estilo y rasgos visuales de una foto de referencia como "prompt visual". Útil para empezar rápido y validar el concepto. |
| **IP-Adapter FaceID / PuLID / InstantID** | No | Alta (rostros) | Pensado para personas; menos aplicable a arquitectura, pero el principio de "referencia facial → identidad" se traslada a referencias de monumentos. |
| **LoRA** (Low-Rank Adaptation) | Sí (horas, GPU) | Muy alta (95%+ producción) | Se entrena con 15–30 fotos variadas de un lugar. Es el camino de alta fidelidad para escenas que se reutilizarán en varios cortos. |
| **ControlNet** (Canny, Depth, OpenPose, Scribble) | No | Estructura/composición | Bloquea la geometría y el encuadre de una foto real de Oviedo; la IA rellena detalles manteniendo la estructura del lugar. |
| **Imagen de referencia + img2img / inpainting** | No | Variable | Parte de una foto real de Oviedo y la transforma (estilo animado, hora del día, estación) conservando la reconocibilidad del lugar. |
| **Best-of-K + Identity Memory / reranking** | No | Mejora la selección | Genera varias candidaturas y selecciona la más fiel automáticamente (clasificador de identidad o puntuación CLIP/DINOv2). |

**Patrón recomendado para producción:**  
`LoRA del lugar (identidad) + IP-Adapter (referencia visual por escena) + ControlNet (estructura/composición) + img2img/inpainting (ajustes) + selección Best-of-K`.  
Esto se documenta en múltiples flujos de narrativa visual y producción cinematográfica con ComfyUI (IP-Adapter + ControlNet + AnimateDiff).

### 3. ¿Cuántas imágenes de referencia se necesitan para que el modelo reconozca un lugar específico?

- **IP-Adapter (sin entrenamiento):** 1–4 imágenes de referencia bastan para inyectar estilo, pero la fidelidad es limitada y puede haber "drift" de identidad entre generaciones.
- **LoRA de lugar/identidad:** El consenso actual es **15–30 imágenes variadas** (unos 20 es el punto óptimo), cubriendo:
  - Diferentes ángulos (frente, tres cuartos, lateral, cenital)
  - Diferentes encuadres (plano general, medio, detalle)
  - Diferentes condiciones de luz (sol, sombra, amanecer, atardecer, noche artificial)
  - Diferentes estaciones o estados (con/y sin gente, con/y sin coches)
- Menos de 12 imágenes → riesgo de memorizar una sola foto (pose/fondo fijos) y drift en nuevos encuadres.
- Más de 40 imágenes → rendimientos decrecientes salvo que aporte variedad real.

**Para Oviedo:** con 10 escenarios, se necesitaría aproximadamente un **dataset de 150–300 fotos reales de Oviedo** (15–30 por escenario), bien curadas, para entrenar 10 LoRAs específicas de lugar (o un único LoRA multiescena con trigger words por ubicación).

### 4. ¿Existen modelos fine-tuneados específicamente para ciudades españolas o ciudades en general?

**No se han encontrado modelos fine-tuneados públicos específicos para Oviedo ni para ciudades españolas concretas** en los repositorios habituales (Civitai, Hugging Face, etc.). Lo que existe:

- Modelos base generales (SD1.5, SDXL, Flux.1) con conocimiento parcial de monumentos muy famosos (Sagrada Familia, Alhambra, Torre Eiffel), pero no de Oviedo.
- Contenido generado por IA con temática española (ej. representaciones costumbristas de comunidades autónomas en prensa), pero no modelos fine-tuneados para reconocimiento de ciudades reales.
- **ALIA** (modelo de lenguaje del Ministerio para la Transformación Digital, 40B parámetros, entrenado con datos socioculturales de España) es un modelo de **texto**, no de generación de imagen, por lo que no sirve directamente para este GAP.
- No existe un "Oviedo LoRA" ni un "Ciudades Españolas Checkpoint" listo para usar.

**Conclusión:** Habría que **entrenar los propios modelos/LoRAs** con fotos reales de Oviedo. No hay atajo de modelo preentrenado para ciudades españolas.

### 5. ¿Es viable generar escenarios de Oviedo reconocibles con IA para una serie de 90 cortos mensuales?

**Sí, es viable, pero con condiciones y un coste de preparación inicial.**

Viabilidad por pilares:

- **Reconocimiento de lugar:** Alto, si se invierte en LoRAs por escenario + fotos reales de referencia. Sin ellas, el requisito de "ciudad real" se incumple.
- **Consistencia entre los 90 cortos:** Mantenible con un pipeline estándar (mismo checkpoint, mismos LoRAs, mismo set de referencias IP-Adapter, parámetros versionados, "actor sheet" por escenario).
- **Volumen (90 cortos/mes):** Alrededor de 3 cortos al día. Es sostenible con generación por lotes, selección automatizada (Best-of-K) y postproducción ensamblada externamente. No es viable hacerlo a mano corto a corto sin automatización.
- **Calidad de animación (90 segundos):** Los modelos de vídeo actuales generan clips cortos (3–10 s) con consistencia temporal limitada. Un corto de 90 s requiere ensamblaje de múltiples generaciones, keyframes consistentes, interpolación y edición externa. Esto es un reto de ingeniería de flujo, no de imposibilidad técnica.

**Coste estimado de entrada:** Sesión de fotografía real de los 10 escenarios de Oviedo (varios ángulos, horas del día), entrenamiento de ~10 LoRAs (una tarde/noche en GPU de alquiler o local), configuración del pipeline ComfyUI y validación de unas 20–30 imágenes por escenario antes de arrancar la serie.

---

## Recomendación

**Proceder (con condiciones).** El GAP G8 no es un bloqueo definitivo, sino un requisito de infraestructura de generación. Se recomienda:

1. **No depender solo de prompts de texto.** Nunca bastará para Oviedo reconocible.
2. **Fase piloto de validación:** Fotografiar los 10 escenarios, entrenar 1–2 LoRAs (ej. Plaza de la Catedral + Campo San Francisco), generar una batería de pruebas y validar el reconocimiento con personas de Oviedo (o con el cliente) antes de comprometer la serie completa.
3. **Pipeline estándar:** ComfyUI o similar con SDXL/Flux.1 + IP-Adapter + ControlNet + LoRAs por escenario + img2img/inpainting + Best-of-K + ensamblaje de vídeo externo.
4. **Documentar el "actor sheet" por escenario:** misma referencia, mismos pesos de IP-Adapter, mismo trigger word de LoRA, mismos parámetros de semilla y pasos, para garantizar consistencia a lo largo de los 90 cortos.

Si tras el piloto el reconocimiento no supera un umbral aceptable (ej. 80% de encuestas o validación del cliente), entonces se debería **buscar alternativa** (rodaje real de planos de establecimiento + animación superpuesta, o escenarios híbridos real/IA). Descartar la IA para este requisito solo tiene sentido si el presupuesto no permite la sesión de fotos y el entrenamiento de LoRAs.

---

## Riesgos

| Riesgo | Descripción | Mitigación |
|---|---|---|
| **Drift de identidad entre cortos** | El mismo escenario se ve diferente en cortos distintos, rompiendo la continuidad de "Oviedo real". | LoRA por escenario + pesos fijos de IP-Adapter + actor sheet versionado + selección Best-of-K con clasificador de identidad. |
| **Falta de modelo preentrenado de Oviedo** | No existe LoRA ni checkpoint público; hay que entrenar desde cero con fotos reales. | Sesión de fotografía dedicada; dataset de 15–30 imágenes por escenario; entrenamiento interno o en GPU de alquiler. |
| **Consistencia temporal en vídeo (90 s)** | Generar 90 segundos de animación coherente es difícil; los modelos de vídeo sufren parpadeo y morphing entre frames. | Keyframes consistentes generados con IA + interpolación + ensamblaje externo; limitar movimientos de cámara complejos. |
| **Sobreajuste del LoRA** | Con pocas fotos, el LoRA memoriza una sola imagen (ángulo, luz, gente) y no generaliza a nuevos encuadres. | Dataset variado (ángulos, luces, estaciones); máximo 30 imágenes bien curadas; validación con pruebas de nuevo encuadre. |
| **Derechos de imagen / propiedad** | Usar fotos reales de Oviedo puede incluir personas, coches, comercios o edificios con derechos. | Fotografías propias del proyecto, evitar primeros planos de personas, difuminar matrículas y logos, revisar uso comercial de imágenes de referencia. |
| **Coste y tiempo de preparación** | Entrenar 10 LoRAs y configurar el pipeline consume tiempo antes del primer corto entregable. | Hacer un piloto con 1–2 escenarios primero; escalar solo si pasa la validación de reconocimiento. |
| **Alucinación arquitectónica** | La IA puede inventar elementos que no existen en la plaza o calle real (columnas extra, colores wrong). | Inpainting sobre fotos reales + ControlNet de profundidad/estructura + revisión humana de cada fondo clave. |

---

## Próximo subagente recomendado

**Rapid Prototyper** (o Senior Developer con perfil de IA generativa) para ejecutar un **piloto de validación del GAP G8**:

- Ejecutar una sesión fotográfica real de los 10 escenarios de Oviedo (o al menos 2 prioritarios).
- Entrenar 1–2 LoRAs específicas de lugar (SDXL o Flux.1).
- Configurar un pipeline de prueba con IP-Adapter + ControlNet + LoRA.
- Generar una batería de imágenes de prueba y validar el reconocimiento de Oviedo con el cliente o personas locales.
- Definir el "actor sheet" y parámetros estándar antes de escalar a los 90 cortos mensuales.

Este subagente debe entregar el piloto validado (o descartado) antes de comprometer la producción de la serie animada.

---

**Estado del documento:** Investigación de GAP completada. Sin código de producto.  
**Fecha:** 31 de diciembre de 2026  
**Aplica a:** /home/ubuntu/proyectos/carbajones