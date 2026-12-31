# GAP G4 — Coste real de generar un corto de 90 segundos con GPU cloud

**Proyecto:** carbajones (PoC, micro, prospectivo, sin Taiga)  
**Ubicación:** Oviedo  
**Objetivo:** 90 cortos animados mensuales de 90 segundos cada uno  
**Presupuesto GPU mensual:** 200 € estimado  
**Modelos:** Wan 2.2 (vídeo), Nano Banana / SDXL (imagen), Qwen3-TTS / Kokoro / Piper (voz)  
**Fecha:** 31 de diciembre de 2026  
**Fuentes:** Google AI Studio (Nano Banana 2.1), fal.ai, Replicate, toolnova (Wan 2.2 pricing), lyceum.technology (Wan 2.2 en cloud GPU), arunbaby.com (Qwen3-TTS self-hosting), gigagpu.com (Kokoro/Piper).

---

## 1. Coste estimado de generar una imagen (Nano Banana / SDXL)

| Proveedor / modelo | Resolución | Coste por imagen | Observaciones |
|---|---|---|---|
| Google AI Studio — Nano Banana 2.1 (Standard) | 1K (1024×1024) | ~$0,0336 (~0,032 €) | API de pago por uso; batch 50 % más barato (~$0,0168) |
| Google AI Studio — Nano Banana 2.1 | 2K (2048×2048) | ~$0,0504 (~0,048 €) | |
| fal.ai / Replicate / Together — SDXL | 1024×1024 | ~$0,002 – $0,004 (~0,002 – 0,004 €) | API de código abierto, muy barato |
| Endless / Magnific / Krea — Nano Banana Pro | 1K | $0,06 – $0,33 | Terceros, más caro que la API directa de Google |

**Conclusión parcial:** una imagen clave por plano cuesta entre céntimos (SDXL) y ~0,05 € (Nano Banana 1K). Para 15–20 planos por corto: **entre ~0,04 € y ~1,0 €** por corto solo en imágenes.

---

## 2. Coste estimado de generar un clip de vídeo de 5–8 segundos (Wan 2.2)

| Modalidad | Coste por segundo de vídeo | Coste por clip (5–8 s) | Coste por 90 s (un corto) |
|---|---|---|---|
| API Wan 2.2 (toolnova, 2026) | ~$0,04 / seg (~0,038 €) | ~0,19 – 0,30 € | ~3,40 € por corto |
| GPU cloud on-demand (lyceum.technology) | — | ~$1,36 por clip (A100 on-demand) | muy caro |
| GPU alquilada tipo RTX 4090 (glows.ai) | ~$0,004 – 0,016 / seg | ~0,02 – 0,08 € | ~0,36 – 1,44 € por corto |
| GPU propia amortizada | despreciable (electricidad + desgaste) | ~0 € | ~0 € |

**Conclusión parcial:** Wan 2.2 por API comercial cuesta unos **3–4 € por corto de 90 segundos**. Con GPU propia/alquilada baja a **menos de 1,5 € por corto**.

---

## 3. Coste estimado de generar audio de voz (Qwen3-TTS / Kokoro / Piper)

| Modelo / modalidad | Coste por hora de audio | Coste por 90 s (un corto) |
|---|---|---|
| Qwen3-TTS self-hosted en RunPod (arunbaby.com) | ~$1,09 / hora | ~0,027 € |
| Qwen3-TTS en AWS Graviton Spot (ocdevel, 2026) | ~$5–7 / mes (uso sostenido) | despreciable por unidad |
| Kokoro-82M self-hosted (thakicloud, gigagpu) | muy bajo (7,5 J/seg de audio en CPU) | ~0,01 € o menos |
| Piper self-hosted | local, casi marginal | ~0 € |

**Conclusión parcial:** el audio es la partida más barata. Con TTS local (Kokoro/Piper) o Qwen3-TTS self-hosted, **menos de 0,05 € por corto de 90 segundos**.

---

## 4. Coste total estimado de un corto de 90 segundos

Suposición: **15–20 planos de 4–6 segundos cada uno** (≈ 90 s de vídeo final), una imagen clave por plano y voz en off continua.

### Escenario A — APIs comerciales (Nano Banana + Wan 2.2 API + TTS cloud)
| Partida | Coste por corto |
|---|---|
| Imágenes (20 × Nano Banana 1K, $0,0336) | ~0,64 € |
| Vídeo (90 s × Wan 2.2 API, ~0,038 €/seg) | ~3,40 € |
| Audio (90 s, Qwen3-TTS cloud) | ~0,03 € |
| **Total por corto** | **~4,07 €** |

**90 cortos mensuales:** ~366 €/mes → **supera el presupuesto de 200 €** (aprox. 1,8× el presupuesto).

### Escenario B — GPU propia / alquilada para vídeo e imagen (SDXL o Nano Banana local + Wan 2.2 local + TTS local)
| Partida | Coste por corto |
|---|---|
| Imágenes (20 × SDXL local o Nano Banana en GPU propia) | ~0,05 – 0,20 € |
| Vídeo (90 s, Wan 2.2 en GPU alquilada RTX 4090) | ~0,36 – 1,44 € |
| Audio (Kokoro / Piper local) | ~0,01 € |
| **Total por corto** | **~0,42 – 1,65 €** |

**90 cortos mensuales:** ~38 – 149 €/mes → **dentro del presupuesto de 200 €**.

### Escenario intermedio — Imagen Nano Banana API + vídeo GPU propia + TTS local
~0,64 € (imágenes) + ~1,00 € (vídeo GPU) + ~0,01 € (audio) ≈ **1,65 €/corto** → ~149 €/mes. También dentro del presupuesto, pero más holgado.

---

## 5. ¿Es sostenible generar 90 cortos mensuales con este coste?

**Sí, pero solo con la arquitectura adecuada.**

- **Con APIs comerciales de vídeo (Wan 2.2 API) e imagen (Nano Banana API):** NO es sostenible. Un corto cuesta ~4 € y 90 cortos cuestan ~366 €/mes, superando el presupuesto de 200 € en un 83 %.
- **Con GPU propia/alquilada para vídeo e imagen + TTS local (Kokoro/Piper):** SÍ es sostenible. El coste cae a ~0,4–1,7 € por corto, es decir, ~38–149 €/mes para 90 cortos, dentro del presupuesto de 200 € con margen.

Por tanto, la sostenibilidad del modelo de negocio depende enteramente de no depender de APIs de pago por uso para el vídeo (la partida más cara) y de usar TTS local.

---

## Hallazgos

- **Sí, se conoce el coste real de generar un corto de 90 segundos.** Se ha estimado con datos de proveedores reales (Google AI Studio, fal/Replicate para SDXL, Wan 2.2 API y cloud GPU, Qwen3-TTS/Kokoro/Piper).
- **Sí, el dato es crítico para el modelo de negocio.** El coste por corto varía de ~4 € (APIs comerciales) a ~0,5–1,6 € (GPU propia + TTS local), y esa diferencia decide si 90 cortos mensuales caben en 200 €/mes o no.
- **Sí, es sostenible bajo condiciones.** Con GPU propia/alquilada para Wan 2.2 y SDXL/Nano Banana local, y TTS local (Kokoro o Piper), 90 cortos mensuales cuestan aproximadamente 40–150 €/mes, dentro del presupuesto de 200 €.

## Recomendación

**Proceder**, pero con la siguiente arquitectura de costes:

1. **Vídeo:** ejecutar Wan 2.2 en GPU propia o alquilada (ej. RTX 4090 en cloud), no por API de pago por uso. Es la partida que más pesa.
2. **Imagen:** usar SDXL local o Nano Banana en GPU propia; si se usa Nano Banana por API, limitar a 1K y aceptar un sobrecoste pequeño.
3. **Voz:** usar Kokoro o Piper en local (casi marginal), o Qwen3-TTS self-hosted. Evitar TTS de pago por carácter/minuto.
4. **Control mensual:** monitorizar el coste real por corto tras las primeras producciones y reajustar el modelo de negocio si el coste por clip de vídeo se desvía del estimado.

No descartar el proyecto, pero no aprobar el plan basado en APIs comerciales de vídeo.

## Riesgos

| Riesgo | Descripción | Mitigación |
|---|---|---|
| Sobrecoste de API de vídeo | Wan 2.2 por API cuesta ~3–4 €/corto y haría inviables los 90 cortos mensuales dentro de 200 € | Ejecutar Wan 2.2 en GPU propia/alquilada; prototipar primero un corto para medir coste real por segundo de render |
| Disponibilidad de GPU cloud | Alquiler de RTX 4090/A100 bajo demanda puede tener listas de espera o precios volátiles | Reservar instancias con antelación; considerar GPU propia amortizada a largo plazo |
| Calidad vs coste | Baja resolución o menos pasos de muestreo abaratan pero degradan la calidad del corto | Definir estándar mínimo de calidad (resolución, FPS, pasos) y medir coste real a ese estándar |
| Coste oculto de almacenamiento y salida | Renderizar 90 cortos genera muchos GB de vídeo e imágenes intermedias | Incluir almacenamiento en el presupuesto; purgar intermedios tras montaje |
| TTS de voz clonada | Qwen3-TTS/Kokoro requieren muestras de voz de calidad para clonar; mala clonación obliga a regrabar | Preparar dataset de voz de referencia antes de producir en serie |
| Obsolescencia de modelos | Wan 2.2, Nano Banana y Qwen3-TTS pueden ser reemplazados por versiones más caras o con licencias restringidas | Mantener modelos con pesos abiertos (Apache/MIT) y versión pinned en el pipeline |

## Próximo subagente recomendado

**n8n-workflow-patterns** o **n8n-agents**: una vez validado el coste por corto, el siguiente paso es diseñar el pipeline de automatización (imagen → vídeo → voz → montaje) como workflow en n8n, incluyendo error handling y control de costes por ejecución. También sería útil un **n8n-multi-instance** si se planea separar entorno de pruebas y producción de renderizado.

---
*Documento de investigación únicamente. No contiene código de producto.*