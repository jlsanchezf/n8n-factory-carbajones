# GAP G3 — Investigación: Sincronización labial (lip-sync) con modelos de código abierto

**Proyecto:** carbajones (PoC, micro, prospectivo, sin Taiga)  
**Fecha:** 31 de diciembre de 2026  
**Autor:** Subagente experto en sincronización labial y modelos de voz open source  
**Estado:** Documentación de investigación. No se ha escrito código de producto.

---

## 1. Contexto del GAP

El gap G3, tal como se registra en `ANALISIS-GAPS-EQUIPO.md`, plantea:

> **"No hay experiencia en sincronización labial con modelos de código abierto (Qwen3-TTS, Kokoro, Piper). Las voces deben sincronizarse con el movimiento de labios de los personajes."** (Prioridad: Alto / Impacto: Media)

El comentario del cliente sobre este gap fue: *"Deriva esta duda a un subagente con skill suficiente para investigar, hay cientos de fuentes por internet que le pueden ayudar."*

Objetivo del proyecto: generar cortos animados de 90 segundos con voces sincronizadas con el movimiento de labios de los personajes (estilo cartoon). Los modelos candidatos para voz son Qwen3-TTS, Kokoro y Piper; para sincronización labial, Wav2Lip y SadTalker (entre otros).

Este documento investiga únicamente si estas herramientas cumplen el requisito de voces sincronizadas con movimiento de labios, su calidad real, coste y viabilidad en estilo cartoon.

---

## 2. Hallazgos

### 2.1 ¿Qwen3-TTS, Kokoro o Piper permiten clonar voz de personaje y sincronización labial?

**Qwen3-TTS — SÍ para clonar voz, NO para sincronización labial.**

Qwen3-TTS (Alibaba, publicado enero 2026, Apache 2.0) soporta clonación de voz "de 3 segundos" a partir de un audio de referencia y su transcripción, mediante los variantes `12Hz-1.7B-Base` y `12Hz-0.6B-Base`. Soporta 10 idiomas incluido español, streaming y ejecución local (GPU o CPU cuantificado con llama.cpp/GGUF). Es apto para crear la voz de un personaje de forma coherente.

**Qwen3-TTS no genera vídeo ni mueve labios.** Solo produce audio (WAV). La sincronización labial es una etapa separada (video/image-to-video) que consume ese audio como entrada. Por tanto: clonación de voz SÍ, lip-sync NO.

**Kokoro — NO para clonar voz, NO para sincronización labial.**

Kokoro-82M (hexgrad, Apache 2.0) tiene 54 voces preset en 8 idiomas. No tiene codificador (encoder) publicado y no admite clonación a partir de una muestra de audio. Existen adapters de la comunidad (kokoro-cloning, inno-kokoro, KokoClone) que añaden clonación, pero no son la versión oficial y requieren entrenamiento/ajuste adicional. No genera vídeo ni hace lip-sync.

**Piper — NO para clonar voz bajo demanda, NO para sincronización labial.**

Piper (OHF-Voice, GPL-3.0) usa voces pre-entrenadas separadas en ONNX. No tiene clonación "sube un clip de 3 segundos y obtén la voz". Para una voz propia hay que entrenar o fine-tunear un modelo propio con un conjunto de datos (audio + transcripción) y exportarlo a ONNX. Es extremadamente rápido (40× tiempo real en CPU, incluso en Raspberry Pi) y apto para producción local, pero no sirve para clonación inmediata de un personaje. No genera vídeo ni hace lip-sync.

**Resumen 2.1:**

| Modelo | Clonación de voz de personaje | Sincronización labial | Licencia | Ejecución local |
|--------|------------------------------|----------------------|----------|-----------------|
| Qwen3-TTS (Base) | SÍ (3 s de referencia) | NO (solo audio) | Apache 2.0 | SÍ (GPU/CPU) |
| Kokoro-82M | NO (voces preset) | NO (solo audio) | Apache 2.0 | SÍ (CPU/GPU) |
| Piper | NO (solo fine-tune propio) | NO (solo audio) | GPL-3.0 | SÍ (CPU/GPU) |

**Conclusión 2.1:** Ninguno de los tres modelos de voz hace sincronización labial por sí mismo. Todos generan solo audio. Para el proyecto se necesita un pipeline de dos etapas: (1) TTS → audio del personaje, (2) lip-sync (imagen + audio → vídeo con labios movidos). Qwen3-TTS es el único de los tres que permite clonar la voz de un personaje concreto de forma inmediata.

---

### 2.2 ¿Qué herramientas de sincronización labial existen y cuál es la calidad real?

Existe una distinción fundamental entre herramientas **audio-driven** (imagen fija + audio → cabeza habla) y **video-driven** (imagen + vídeo de referencia de un performer → la imagen copia las expresiones). Para el proyecto (solo se tiene voz, no actor de referencia) son relevantes las audio-driven.

| Herramienta | Tipo de entrada | Qué produce | Movimiento | Licencia | Calidad real (veredicto de pruebas públicas) |
|-------------|----------------|-------------|------------|----------|---------------------------------------------|
| **Wav2Lip** | Foto/vídeo + audio | Boca sincronizada con el audio (parche 96×96 pegado sobre el rostro) | Solo boca; cabeza estática | Investigación (no comercial) | **Mejor sincronización labial pura** (LSE-C ~9.6-10.2, casi tan bueno como vídeo real sincronizado). Pero la boca es suave/borrosa, tono púrpura en los labios, costura visible bajo la barbilla, no hay movimiento de cabeza. En rostros de dibujo animado/anime la boca queda "como con una capa de mercromina" (borrosa) salvo que se fine-tunee con LoRA sobre el estilo objetivo. |
| **SadTalker** | Foto + audio | Cabeza completa hablando (labios, expresión, pose de cabeza) desde audio | Cabeza + expresión generadas | Apache 2.0 | Rostro nítido (especialmente 512 px + GFPGAN), movimiento de cabeza natural, pero formas bucales más pequeñas y calmadas que Wav2Lip. Sincronización labial buena pero inferior a Wav2Lip en métrica pura (LSE-C ~7.3). Corta a un solo rostro (256 px); en imágenes con varios rostros puede elegir el incorrecto. Lento (ver 2.3). |
| **MuseTalk** | Vídeo/foto + audio | Nuevo movimiento labial sobre un rostro existente; el resto del vídeo se mantiene | Boca + mandíbula; sigue el movimiento de la fuente | MIT | Muy alta fidelidad visual, 30 FPS en V100, región facial 256×256 reinsertada en resolución original. Buena alternativa si ya hay un vídeo base del personaje. |
| **LivePortrait** | Foto + vídeo de referencia | La foto copia expresiones y pose de cabeza de un vídeo performer | Cabeza completa, muy fluida | MIT | Requiere vídeo de referencia (no sirve solo con audio). Excelente para reenactment, no para lip-sync puro a partir de voz. |
| **Sync Labs (comercial, sync.so)** | Vídeo/foto + audio (cloud) | Lip-sync hasta 4K | Cabeza + boca | Propietario (pago) | Calidad comercial más alta (lipsync-2-pro hasta 4K). Desde $0,04-0,13/segundo ($2,40-$7,98 por minuto). No es código abierto. |
| **HeyGen (comercial)** | Foto + audio/guion (cloud) | Vídeo parlante completo | Cabeza + boca + expresión | Propietario (pago) | Publicable directamente, pero es servicio cerrado y de pago. |

**Calidad real en síntesis:**

- **Sincronización labial pura (boca ↔ audio):** Wav2Lip es el referente open source; sus resultados son preferidos sobre versiones no sincronizadas >90% del tiempo en estudios de usuario y sus métricas LSE-C están casi al nivel de vídeo realmente sincronizado. SadTalker sincroniza bien pero con formas bucales más contenidas. MuseTalk equilibra calidad visual y sincronización.
- **Naturalidad del rostro completo (cabeza, expresión, parpadeo):** SadTalker y LivePortrait ganan sobre Wav2Lip (que no mueve la cabeza).
- **Rostro nítido:** SadTalker a 512 px + GFPGAN y MuseTalk conservan detalle; Wav2Lip degrada la zona bucal (parche 96×96 estirado).

**Limitación crítica para estilo cartoon:** Wav2Lip y SadTalker están entrenados sobre rostros reales. Al alimentarles personajes de dibujo animado/2D/3D stylizado, la boca de Wav2Lip se vuelve borrosa (pérdida del prior de rostro real) a menos que se fine-tunee (LoRA) sobre datos del estilo objetivo o se use una variante reentrenada en anime. SadTalker funciona en estilo ilustrado pero recorta a un solo rostro y puede fallar en encuadre.

---

### 2.3 ¿Cuál es la calidad real de sincronización labial que se puede esperar?

**Calidad esperable (open source, ejecución local):**

- **Wav2Lip:** Sincronización labial excelente (boca abre y cierra al ritmo de las palabras), pero la zona bucal es suave y pierde detalle, y el personaje no mueve la cabeza ni gestiona con el rostro. Aceptable para un PoC de cortos animados si el encuadre es medio/plano general (boca <15% del cuadro). No aceptable en primer plano sin fine-tuning sobre estilo cartoon.
- **SadTalker:** Sincronización labial buena y cabeza/expresión que acompañan, lo que reduce la sensación de "máscara". Más lento y con más requerimientos de ajuste (enhancer GFPGAN muy costoso). Mejor para encuadres medio/cerca donde importa que la cabeza se mueva al hablar.
- **MuseTalk:** Buen equilibrio, ideal si el pipeline ya genera un vídeo base del personaje (por ejemplo de Wan 2.2) y solo se quiere re-sincronizar los labios con la voz final.
- **Calidad "publicable":** Ninguna herramienta open source alcanza calidad de producción final sin supervisión humana y, en planos de cartoon/primer plano, probable fine-tuning o retoque manual. Para calidad broadcast/publicable directa, las herramientas comerciales (Sync Labs, HeyGen) están un escalón por encima.

**Importante:** la sincronización labial solo resuelve "que el personaje diga lo correcto" (audio ↔ boca). No resuelve la **actuación/expresión emocional** (que el personaje parezca enfadado, triste, etc.). Esa capa emocional debe añadirse por separado (análisis de sentimiento del texto + ajuste de coeficientes de expresión en SadTalker, o dirección de escena).

---

### 2.4 ¿Qué coste tiene ejecutar estos modelos (GPU, tiempo por minuto de audio)?

#### Voz (TTS)

| Modelo | Hardware | Velocidad aproximada | Coste (autoalojado) |
|--------|----------|----------------------|---------------------|
| Qwen3-TTS (0.6B/1.7B Base) | GPU (CUDA) o CPU cuantificado | Generación rápida, streaming (primer paquete ~97 ms) | Electricidad/hardware propio; sin coste por uso (Apache 2.0) |
| Kokoro-82M | CPU o GPU | ~2 s por frase; muy ligero (82 M parámetros) | Mínimo; cabe en Raspberry Pi |
| Piper | CPU (incluso Raspberry Pi) | ~40× tiempo real | Mínimo; el más barato de ejecutar |

#### Sincronización labial (medidas públicas reales, 11,3 s de audio a 25 fps)

| Herramienta | GPU | Tiempo por ~11 s | Factor vs. tiempo real | VRAM pico | Coste estimado (GPU cloud, ej. RTX 3090 ~$0,193/h) |
|-------------|-----|------------------|------------------------|-----------|---------------------------------------------------|
| Wav2Lip | RTX 4090 | ~11 s | ~1× (tiempo real) | ~4-10 GB | ~céntimos por clip |
| Wav2Lip | Colab T4 (gratis) | ~53 s | ~4,7× | ~10,7 GB | Gratis (T4) / muy barato |
| SadTalker 256 px | RTX 4090 | ~28 s | ~2,5× | ~4,7 GB | Muy barato |
| SadTalker 512 px + GFPGAN | RTX 4090 | ~119 s | ~10,6× | ~10 GB | Unos céntimos por clip |
| SadTalker 512 px + GFPGAN | Colab T4 | ~540 s | ~47,8× | ~8,5 GB | Gratis (T4) pero lento |
| MuseTalk | RTX 3090 | ~34 s por 8 s | ~4× | ~7,6 GB | Bajo |

**Por minuto de vídeo generado (estimación):**

- Wav2Lip: ~1 minuto de GPU por minuto de vídeo (tiempo real) en GPU potente.
- SadTalker 256 px: ~2,5 minutos de GPU por minuto de vídeo.
- SadTalker 512 px + GFPGAN: ~10-11 minutos de GPU por minuto de vídeo.
- MuseTalk: ~4-5 minutos de GPU por minuto de vídeo.

**Veredicto de coste:** La sincronización labial open source autoalojada es **barata** (céntimos a pocos dólares por corto de 90 s si se usa GPU propia o cloud bajo demanda). El coste dominante no es el lip-sync sino la generación de vídeo de los personajes (Wan 2.2, ver GAP G1) y el TTS es prácticamente gratuito localmente. La nube comercial de lip-sync (Sync Labs/HeyGen) cuesta entre $2,40 y ~$8 por minuto de salida.

#### Hardware mínimo viable para el PoC

- **Mínima funcional:** NVIDIA GPU con ≥8 GB VRAM (RTX 3060 12 GB es el "punto dulce" citado para SadTalker), 16 GB RAM, ~10 GB disco libre por herramienta, CUDA. Wav2Lip corre en ≥6 GB; SadTalker ≥8 GB; MuseTalk ≥8 GB (recomendado 12-24 GB).
- **Recomendada:** RTX 4090 (24 GB) o alquiler de GPU cloud (RTX 4090/A100 bajo demanda) para evitar capex inicial en el PoC.
- CPU solo es inviable para producción (SadTalker ~85 minutos por 11 segundos en 2 vCPU).

---

### 2.5 ¿Es viable sincronizar labios de personajes de estilo cartoon con estas herramientas?

**SÍ, pero con condiciones y no "out of the box" en calidad final.**

- **Wav2Lip** en estilo cartoon/anime produce boca borrosa ("capa de mercromina") porque su prior está entrenado en rostros reales. Se mitiga con fine-tuning LoRA sobre datos del estilo objetivo (se reporta reducción de borrosidad del 70% al ~20%) o usando variantes reentrenadas en rostros de anime. En encuadres medios donde la boca ocupa <15% del cuadro, el defecto es menos perceptible.
- **SadTalker** funciona sobre ilustraciones/2D stylizado, genera cabeza completa y expresión, pero recorta a un único rostro (256 px) y en imágenes multirostros puede seleccionar el incorrecto. En estilo cartoon es usable, aunque requiere revisión humana y posible regeneración.
- **MuseTalk** es más indiferente al estilo porque re-dibuja solo la región bucal sobre un vídeo/foto existente; funciona bien si el personaje ya tiene un vídeo base.
- **Conclusión:** Para un PoC de cortos animados en estilo cartoon, es viable usar Wav2Lip (encuadres medios) o SadTalker (primer plano/cabeza) con control de calidad humano y regeneración de planos defectuosos. Para calidad final en primer plano de estilo cartoon, probablemente se necesite fine-tuning (LoRA) sobre el estilo del personaje o pasar a herramientas comerciales.

---

## 3. Recomendación

**PROCEDER — con condiciones, arquitectura de dos etapas y plan de fine-tuning.**

- **No depender de un solo modelo de voz para el lip-sync.** Qwen3-TTS (Base) es el candidato recomendado para clonar la voz del personaje (3 s de referencia, español, Apache 2.0, local). Kokoro y Piper se descartan para clonación de personaje (no clonan bajo demanda), aunque Piper/Kokoro pueden servir como voces genéricas baratas si no se requiere clonación específica.
- **Pipeline de dos etapas:** (1) Qwen3-TTS genera el audio del personaje; (2) herramienta de lip-sync (Wav2Lip o SadTalker) anima la imagen del personaje con ese audio.
- **Selección de herramienta de lip-sync por encuadre:** Wav2Lip para planos medios/generales (mejor sincronización pura, más rápido); SadTalker para planos medio-cerca/primer plano donde importa movimiento de cabeza y expresión. MuseTalk como alternativa si ya existe un vídeo base del personaje.
- **Estilo cartoon:** planificar fine-tuning LoRA de Wav2Lip/SadTalker sobre el estilo del personaje si los resultados en pruebas son borrosos; aceptar sincronización aproximada en la fase inicial del PoC.
- **Control de calidad humano:** revisar y regenerar planos donde la sincronización o la identidad del rostro se desvíen (esperar un porcentaje de rechazos, análogo a GAP G1/G2).
- **Probar en GPU cloud antes de comprar hardware local:** alquilar RTX 4090/A100 bajo demanda para validar el pipeline TTS → lip-sync → montaje antes de capex.

**No descartar el gap.** Es técnicamente viable sincronizar labios de personajes con herramientas open source, pero requiere la etapa de vídeo separada del TTS y aceptación de limitaciones de calidad en estilo cartoon sin fine-tuning.

---

## 4. Riesgos

| ID | Riesgo | Descripción | Impacto | Mitigación |
|----|--------|-------------|---------|------------|
| R1 | Los modelos de voz no hacen lip-sync | Qwen3-TTS/Kokoro/Piper generan solo audio; se necesita una etapa de vídeo separada | Alto | Diseñar pipeline de dos etapas (TTS + lip-sync); no asumir que el TTS mueve los labios |
| R2 | Calidad borrosa en estilo cartoon | Wav2Lip/SadTalker entrenados en rostros reales; boca de personajes 2D/anime queda borrosa sin fine-tuning | Alto | Fine-tuning LoRA sobre estilo objetivo; usar encuadres medios; probar variantes reentrenadas en anime |
| R3 | Sincronización imperfecta / "máscara" | Wav2Lip no mueve cabeza; SadTalker formas bucales más contenidas; sensación de falta de naturalidad | Medio | Combinar Wav2Lip (boca) + SadTalker (cabeza) por encuadre; añadir capa emocional por separado (análisis de sentimiento del texto) |
| R4 | Lentitud de SadTalker en alta calidad | 512 px + GFPGAN ~10× tiempo real; costoso en volumen de 90 cortos × 90 s | Medio | Usar 256 px sin enhancer para la mayoría; reservar 512+GFPGAN para planos clave; hybridar Wav2Lip (rápido) + SadTalker (solo planos críticos) |
| R5 | VRAM insuficiente | SadTalker 512+GFPGAN y MuseTalk requieren 8-10 GB; Wav2Lip ≥6 GB | Medio | Alquilar GPU cloud (RTX 4090/A100) o usar RTX 4090 local; cuantificación/offloading |
| R6 | Un solo rostro (SadTalker) | Corta a un rostro; en imágenes con varios rostros elige el incorrecto | Medio | Asegurar un solo rostro por frame; preprocesar con detección de rostro única |
| R7 | Coste de GPU cloud en volumen | 90 cortos mensuales × 90 s generan mucho render de lip-sync | Bajo-Medio | Medir coste por corto en prototipo; autoalojar en GPU propia; apagar GPU cuando no se use |
| R8 | Licencia de Wav2Lip | Versión oficial de investigación, no comercial | Medio | Verificar licencia antes de uso comercial; considerar MuseTalk (MIT) o SadTalker (Apache 2.0) para explotación comercial |
| R9 | Calidad no "publicable" sin intervención humana | Ninguna herramienta open source alcanza calidad broadcast final sin QA/retoque | Medio | Incluir control de calidad humano y regeneración; considerar herramientas comerciales (Sync Labs/HeyGen) si se exige calidad final directa |

---

## 5. Próximo subagente recomendado

**Subagente: Especialista en IA / ML Engineer con experiencia en sincronización labial y generación de vídeo (Wav2Lip, SadTalker, MuseTalk, Qwen3-TTS, ComfyUI, cuantificación de modelos).**

Justificación: Tras confirmar que el lip-sync open source es técnicamente viable para el GAP G3, el siguiente paso es un especialista que pueda:

1. Configurar y probar el pipeline de dos etapas: Qwen3-TTS (audio del personaje) + Wav2Lip/SadTalker (animación de labios).
2. Validar la clonación de voz de un personaje con Qwen3-TTS Base (3 s de referencia, español) y medir la semejanza real.
3. Probar Wav2Lip y SadTalker sobre personajes de estilo cartoon del proyecto y medir la calidad de sincronización y la borrosidad bucal.
4. Evaluar fine-tuning LoRA de Wav2Lip/SadTalker sobre el estilo cartoon si los resultados directos son insuficientes.
5. Definir el pipeline de generación → lip-sync → montaje (FFmpeg) → control de calidad.
6. Verificar licencias comerciales de los modelos de lip-sync y TTS antes de explotación comercial (riesgo R8).
7. Estimar el coste real por corto de 90 segundos (TTS + lip-sync + generación de vídeo de GAP G1).

Este subagente debe ejecutarse **antes** de cualquier decisión de compra de hardware o contratación de API cloud para la etapa de audio/vídeo del proyecto.

---

## 6. Fuentes consultadas

- arXiv: Qwen3-TTS Technical Report (2601.15621) — voz, clonación 3 s, 10 idiomas, Apache 2.0
- GitHub: QwenLM/Qwen3-TTS — modelo, uso de clonación, variantes Base/CustomVoice/VoiceDesign
- Hugging Face: Qwen/Qwen3-TTS-12Hz-0.6B-Base, hexgrad/Kokoro-82M, rhasspy/piper (OHF-Voice/piper1-gpl)
- GitHub: Rudrabha/Wav2Lip (A Lip Sync Expert Is All You Need, 2008.10010); GeniusMe/SadTalker (CVPR 2023, 2211.12194); TMElyralab/MuseTalk (2410.10122); Kwwfg2/LivePortrait
- Pruebas comparativas públicas (diciembre 2026): sadtalker.ai (Wav2Lip vs SadTalker vs Sync Labs; GPU benchmarks; VRAM; costes por minuto); rfab.ai (AI Lip Sync Comparison, anime/cartoon); 2ds.cn (Wav2Lip vs SadTalker en漫剧/estilo cartoon, umbral de confianza SyncNet, fine-tuning LoRA); aireiter.com (MuseTalk review y costes); musetalkai.com (MuseTalk vs Wav2Lip, VRAM); nexgpu.net (guías VRAM Wav2Lip/SadTalker/LivePortrait); aliyun developer community (SadTalker en ComfyUI, 8 GB VRAM)
- ANALISIS-GAPS-EQUIPO.md, GAP-G1-INVESTIGACION.md, GAP-G2-INVESTIGACION.md (proyecto carbajones)

---

**Fin del documento. No se ha escrito código de producto.**
