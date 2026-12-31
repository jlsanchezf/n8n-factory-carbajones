# GAP G6 — Investigación: ¿Cuántos planos se pueden generar automáticamente sin supervisión humana?

**Proyecto:** carbajones (PoC, micro, prospectivo, sin Taiga)  
**Fecha:** 31 de diciembre de 2026  
**Autor:** Subagente experto en generación de vídeo con IA y automatización de producción audiovisual  
**Estado:** Documentación de investigación. No se ha escrito código de producto.

---

## 1. Contexto del GAP

El gap G6, tal como se registra en `ANALISIS-GAPS-EQUIPO.md`, plantea:

> **"No se sabe cuántos planos se pueden generar automáticamente sin supervisión humana. Determina el grado real de automatización de la dirección de escena IA."** (Prioridad: Medio / Impacto: Medio)

Comentario del cliente en el análisis de gaps: *"G6 -> No se sabe cuántos planos se pueden generar automáticamente sin supervisión humana."*

Objetivo del proyecto: generar cortos animados de 90 segundos divididos en planos de 4-8 segundos (aprox. 15-20 planos por corto), con generación automática sin supervisión humana constante. Modelos: Wan 2.2 (vídeo), Nano Banana/SDXL (imagen), Qwen3-TTS/Kokoro/Piper (audio).

Este documento responde a las cinco preguntas derivadas del comentario del cliente y fundamenta la decisión sobre el grado de automatización realista del pipeline de generación de planos.

---

## 2. Hallazgos

### 2.1 ¿Cuántos planos se pueden generar automáticamente sin supervisión humana con los modelos actuales?

**NO hay una cifra fija; depende del nivel de automatización del pipeline.**

| Nivel de automatización | Planos generables sin intervención humana | Comentario |
|-------------------------|-------------------------------------------|------------|
| **Wan 2.2 en bruto (T2V/I2V, un solo pase, sin QC)** | 100 % técnicamente (el modelo se ejecuta), pero **0 % garantizados en calidad** | El modelo genera cualquier plan que se le pida, pero sin control de calidad no se sabe si el plano es utilizable. Muy alto índice de defectos (anatomía, deriva de personaje, movimiento incoherente). |
| **Pipeline con bucle de verificación agente (tipo CoAgent / ShotFix / ReFactor)** | **~70-72 % pasan a la primera** | CoAgent (arxiv 2512.22536, dic 2025): el 72 % de los planos pasan el verificador en el primer intento (*N* = 1). El 28 % restante requiere regeneración (media 1,4 turnos adicionales; 98 % convergen en ≤ 3 intentos). |
| **Pipeline agente con memoria entre planos (tipo VideoMemory / EvoState / HoloCine)** | Mejora la consistencia inter-plano, pero no elimina la regeneración | VideoMemory (arxiv 2601.03655): consistencia de personaje 0,61 (4 planos) → 0,65 (8 planos) con memoria. HoloCine (CVPR 2026): Wan 2.2 en bruto falla instrucciones multi-plano y genera un único plano estático. |
| **Pipeline con detección temprana de fallo (Early Failure Detection, arxiv 2603.14320)** | Intervención solo en ~40 % de los casos | Detecta fallos temprano en el proceso de difusión y evita regeneración completa en el 60 % restante. |

**Conclusión 2.1:** Con los modelos actuales (Wan 2.2) y sin capa de control de calidad agente, no es posible afirmar un porcentaje de planos "automáticos y fiables". Con un bucle agente de plan-sintetiza-verifica (CoAgent), aproximadamente **7 de cada 10 planos pueden generarse sin intervención humana**, y el resto requiere 1-2 regeneraciones automáticas supervisadas por el verificador antes de posible revisión humana.

---

### 2.2 ¿Qué porcentaje de planos suelen requerir intervención humana (regeneración, ajuste de prompt, cambio de modelo)?

**SÍ, existe un porcentaje estimado, y suele estar entre el 20 % y el 40 % para producción de calidad.**

| Fuente / escenario | % planos que requieren intervención | Detalle |
|--------------------|-------------------------------------|---------|
| CoAgent (plan-sintetiza-verifica, Wan 2.2 implícito) | **28 %** | Planos que no pasan el verificador a la primera y necesitan regeneración guiada. |
| ReFactor (reflexión agente, Qwen3.5) | 10-30 % | 70 % de episodios "fáciles" necesitan 0 reflexiones; en "difíciles" baja al 42 % sin reflexión (es decir, 58 % necesitan al menos una). |
| Early Failure Detection | ~40 % | El pipeline interviene solo en el 40 % de los casos donde predice fallo. |
| Estimación práctica para corto animado con personaje recurrente (Lucas) | **30-50 %** | La consistencia de identidad entre planos (vestuario, rostro, komplexión) eleva la tasa de regeneración vs. planos sueltos sin personaje. |
| Estimación conservadora para producción final de cartoon | **40-60 %** | Incluye ajustes de prompt, cambio de modelo (T2V → I2V con referencia), ajuste de cámara y regeneración por defectos de animación. |

**Conclusión 2.2:** En un pipeline automatizado con verificador agente, se espera que **entre el 20 % y el 40 % de los planos requieran algún tipo de intervención humana** (regeneración, ajuste de prompt o cambio de modelo). En un pipeline sin verificador, la tasa de planos utilizables a la primera es desconocida y probablemente inferior.

---

### 2.3 ¿Qué factores afectan a la necesidad de supervisión humana?

**SÍ. Los factores están bien documentados y se agrupan en cuatro categorías:**

| Factor | Cómo afecta a la supervisión humana |
|--------|-------------------------------------|
| **Complejidad de escena** | Escenas con múltiples elementos en movimiento, efectos climáticos o interacciones físicas aumentan la probabilidad de defectos (objetos que aparecen/desaparecen, físicas imposibles). |
| **Número de personajes** | Cada personaje adicional eleva el riesgo de deriva de identidad, confusión de rostros y mezclas de vestuario entre personajes. |
| **Expresiones faciales y lip-sync** | Wan 2.2 S2V y Animate generan sincronización labial, pero la calidad es "buena para PoC, no producción final". Expresiones complejas o diálogos rápidos suelen requerir ajuste o regeneración. |
| **Movimiento de cámara** | Pans, tilts, dolly y cámara orbital son posibles pero inestables; pueden generar parpadeo, distorsión de bordes o pérdida de coherencia temporal. |
| **Coherencia inter-plano (personaje, vestuario, fondo)** | El principal factor de intervención. Sin memoria o LoRA, el personaje cambia de aspecto entre planos. |
| **Duración del clip** | Clips más largos (hacia 8 s) acumulan más deriva temporal que clips de 5 s; mayor riesgo de regeneración. |
| **Tipo de modelo y modo** | T2V (texto→vídeo) es menos controlable que I2V (imagen→vídeo con referencia de frame clave). I2V reduce la intervención al anclar la composición inicial. |
| **Estilo visual exigido** | Cartoon homogéneo requiere consistencia de trazo y paleta; cualquier desviación visual obliga a regenerar. |

**Conclusión 2.3:** La supervisión humana se concentra en planos con **múltiples personajes, diálogos con lip-sync, cámara en movimiento y requisitos de continuidad visual entre planos**. Los planos simples (un personaje, acción sencilla, cámara fija) son los más aptos para generación automática sin supervisión.

---

### 2.4 ¿Existen herramientas de control de calidad automático para detectar defectos en generación de vídeo con IA?

**SÍ, existen, pero ninguna es todavía un "gate" fiable al 100 %; la revisión humana sigue siendo necesaria.**

| Herramienta / enfoque | Qué detecta | Limitación verificada |
|-----------------------|-------------|----------------------|
| **CoAgent Verifier Agent** (arxiv 2512.22536) | VLM que critica cada plano y dispara regeneración si calidad < umbral | Depende del VLM subyacente; no elimina intervención humana, solo la reduce. |
| **ShotFix Evaluator** (arxiv 2612.16083) | Agente VLM que evalúa fallos de guion, objetos omitidos, deriva de personaje | Framework de árbol de corrección; aún en fase de investigación, no producto maduro. |
| **DVAR / GenVID** (arxiv 2601.20297) | Detección y clasificación de artefactos por ejes: apariencia, movimiento, cámara | Mejor modelo (DVAR-Mean-7B): precisión 0,800 en conjunto; aún deja defectos sin detectar. |
| **Spotlight** (arxiv 2511.18102) | Localización y explicación de errores finos con VLM | Los VLM actuales quedan por detrás del humano (~2x peor en localización precisa). Gemini 2.5 Pro: 0,250 S+P vs humano 0,5. |
| **HumanScore** (arxiv 2604.20157) | Biomecánica del movimiento humano (anatomía, cinética, jitter) | Métrica de evaluación, no gate de producción automatizado. |
| **HuM-Eval** (arxiv 2604.25361) | Evaluación coarse-to-fine de movimiento humano con pose 2D/3D | Correlación con humano 58,2 %; útil como métrica, no como filtro automático definitivo. |
| **Early Failure Detection** (arxiv 2603.14320) | Detección temprana de fallo en latentes de difusión, intervención selectiva | Reduce coste de regeneración 2,5x, pero sigue necesitando criterio de aceptación. |
| **Estudio Zenodo (2026) sobre VLMs locales como gate** | Evaluó Qwen3-VL, Gemma 4 como puertas de calidad | **Conclusión: ningún VLM es usable como gate.** Humanos siguen siendo el gate confiable; falsos positivos hasta el 58 % en unidades sin defectos. |

**Conclusión 2.4:** Existen herramientas de QC automático (verificadores agente, detectores de artefactos DVAR/Spotlight, métricas de biomecánica), pero **ninguna sustituye la revisión humana en producción**. Se pueden usar como primer filtro para reducir la carga de revisión humana, no para eliminarla.

---

### 2.5 ¿Es viable generar un corto de 90 segundos (15-20 planos) con menos de 30 % de intervención humana?

**SÍ, pero solo con condiciones estrictas y es borderline.**

| Condición | ¿Cumplida en carbajones? | Impacto en el objetivo < 30 % |
|-----------|--------------------------|------------------------------|
| Pipeline agente con bucle plan-sintetiza-verifica (tipo CoAgent) | No implementado todavía | Esencial. Sin él, la intervención es impredecible y probablemente > 30 %. |
| Uso de I2V con frame de referencia (imagen clave por plano) en lugar de T2V puro | Planificado (Nano Banana/SDXL para imágenes de referencia) | Reduce deriva y regeneraciones; clave para alcanzar < 30 %. |
| Memoria entre planos / LoRA de personaje (Lucas) | No implementado (G9 pendiente) | Sin ello, la consistencia de Lucas entre 15-20 planos forzará muchas regeneraciones. |
| Planos simples (1 personaje, cámara fija, acción sencilla) | Depende del guion | Los guiones complejos empujan la intervención por encima del 30 %. |
| Verificador automático como primer filtro + revisión humana solo en planos marcados | No implementado (M3 pendiente) | Permite que la intervención humana se concentre en el 20-30 % de planos fallidos. |

**Cálculo de viabilidad para 15-20 planos:**
- Con CoAgent (72 % primera pasada): de 15 planos, ~11 pasan automáticamente; ~4 requieren intervención → **27 % intervención**. De 20 planos, ~14 pasan; ~6 requieren intervención → **30 % intervención**.
- Con personaje recurrente y sin LoRA/memoria: la tasa real probablemente sube al 35-50 %.
- **Veredicto:** Viable para el extremo bajo (15 planos, guiones sencillos) con pipeline agente completo; **no garantizado para 20 planos o guiones complejos** sin memoria de personaje y verificador agente implementados.

**Conclusión 2.5:** Es viable generar un corto de 90 segundos con menos de 30 % de intervención humana **solo si** se implementa: (1) bucle agente de verificación y regeneración selectiva, (2) I2V con imagen de referencia por plano, (3) memoria o LoRA para consistencia del personaje, y (4) guiones con planos de complejidad moderada. Sin estos elementos, la intervención humana probablemente exceda el 30 %.

---

## 3. Recomendación

**PROCEDER — pero con condiciones y treatiento del GAP G6 como requisito de arquitectura, no como hecho consumado.**

- **No asumir automatización total.** Asumir como baseline de diseño que entre el 20 % y el 40 % de los planos necesitarán intervención humana (regeneración, ajuste de prompt o cambio de modelo).
- **Implementar un bucle agente de control de calidad** (plan-sintetiza-verifica, tipo CoAgent/ShotFix) antes de considerar el pipeline "automático". El verificador actúa como primer filtro; la intervención humana se reserva para planos que el agente no resuelve.
- **Usar I2V con imagen de referencia** (Nano Banana/SDXL para el frame clave → Wan 2.2 I2V para animar) en lugar de T2V puro, para reducir la deriva de personaje y cámara.
- **Tratar la consistencia de Lucas (personaje recurrente) como requisito crítico.** Evaluar LoRA por personaje (mejora M1) o memoria entre planos si la tasa de regeneración por inconsistencia visual excede el 30 % en pruebas.
- **Validar empíricamente antes de comprometerse:** ejecutar un piloto de un corto completo (15-20 planos) y medir el % real de planos que pasan el QC a la primera. Ese dato debe validar o corregir la estimación del 70-72 %.
- **No descartar la intervención humana** como parte normal del proceso: el objetivo es "sin supervisión humana constante", no "sin supervisión humana".

---

## 4. Riesgos

| Riesgo | Descripción | Impacto | Mitigación |
|--------|-------------|---------|------------|
| R1 | El 70-72 % de primera pasada (CoAgent) no se reproduce en carbajones con personaje recurrente y estilo cartoon | La intervención real supera el 30 %, invalidando el requisito de automatización | Piloto obligatorio de un corto completo antes de escalar; medir % real de planos aprobados a la primera |
| R2 | Deriva de identidad de Lucas entre 15-20 planos sin LoRA ni memoria | Muchos planos rechazados por inconsistencia visual | Implementar I2V con referencia, evaluar LoRA por personaje (M1) o memoria narrativa (M9) |
| R3 | Ninguna herramienta de QC automático es un gate fiable al 100 % (estudio Zenodo: VLMs ciegos o indiscriminados) | La revisión humana sigue siendo necesaria; no se elimina la supervisión | Usar QC automático como filtro primero, no como sustituto; reservar revisión humana para planos marcados |
| R4 | Planos complejos (múltiples personajes, lip-sync, cámara en movimiento) requieren regeneración frecuente | El % de intervención sube por encima del 30 % en guiones complejos | Diseñar guiones con planos de complejidad moderada para el PoC; reservar planos complejos para revisión humana prioritaria |
| R5 | Falta de bucle agente de verificación y regeneración inteligente | Cada plano defectuoso requiere intervención manual completa | Implementar M3 (QC automático) y M4 (regeneración inteligente) antes de considerar el pipeline automático |
| R6 | El corto de 90 s requiere montaje de ~18 clips (Wan 2.2 nativo genera 5 s por clip) | Carga en postproducción que no es "supervisión de generación" pero sí intervención humana | Automatizar montaje con FFmpeg (M10) y director de escena IA (M5) |

---

## 5. Próximo subagente recomendado

**Subagente: Especialista en IA / ML Engineer con experiencia en pipelines de vídeo generativo agente (Wan 2.2, ComfyUI, bucle plan-sintetiza-verifica, VLM como verificador).**

Justificación: Tras confirmar que es técnicamente viable generar planos con Wan 2.2 y que aproximadamente el 70 % pueden pasar un verificador automático a la primera (dejando un 20-30 % para intervención humana), el siguiente paso es un especialista que pueda:

1. Diseñar e implementar el bucle agente de control de calidad (verificador + regeneración selectiva) sobre Wan 2.2.
2. Probar I2V con imagen de referencia para reducir la deriva de personaje entre planos.
3. Validar empíricamente el % real de planos aprobados a la primera en un piloto de corto completo (15-20 planos).
4. Evaluar la necesidad de LoRA por personaje (Lucas) o memoria entre planos si la inconsistencia visual supera el umbral del 30 %.
5. Definir la interfaz de intervención humana: qué planos se marcan para revisión y cómo se retroalimenta al generador.

Este subagente debe ejecutarse **antes** de comprometerse con el objetivo de "menos de 30 % de intervención humana" y antes de cualquier decisión de producción a escala (90 cortos mensuales).

---

## 6. Fuentes consultadas

- CoAgent: Collaborative Planning and Consistency Agent for Coherent Video Generation — arxiv 2512.22536 (dic 2025). Pass rate 72 % primera pasada, 28 % regeneración, 98 % convergencia en ≤ 3 intentos.
- ShotFix: Agentic Tree Search for Multi-Shot Video Generation — arxiv 2612.16083 (dic 2026). Evaluador, proyector, selector y conector VLM sobre Wan2.2-T2V-A14B.
- ReFactor: Reflection-Augmented Agentic Video Generation — arxiv 2612.30972 (dic 2026). 70-90 % de episodios sin reflexión en prompts fáciles; 58 % en difíciles.
- Spotlight: Identifying and Localizing Video Generation Errors Using VLMs — arxiv 2511.18102 (sep 2026). VLMs ~2x peor que humanos en localización de errores; Gemini 2.5 Pro 0,250 S+P vs humano 0,5.
- Can Local Vision Models Catch Generative-Video Hallucinations? — Zenodo 24838160 (2026). Ningún VLM usable como gate de calidad; revisión humana sigue siendo el gate confiable.
- Artifact-Aware Evaluation for High-Quality Video Generation (DVAR/GenVID) — arxiv 2601.20297 (ene 2026). Taxonomía de artefactos (apariencia, movimiento, cámara); DVAR-Mean-7B precisión 0,800.
- Early Failure Detection and Intervention in Video Diffusion Models — arxiv 2603.14320 (mar 2026). Intervención en ~40 % de casos; 2,5x menos overhead que regeneración completa.
- VideoMemory: Toward Consistent Video Generation via Memory Integration — arxiv 2601.03655 (ene 2026). Consistencia de personaje 0,61 (4 planos) → 0,65 (8 planos) con memoria.
- HoloCine: Holistic Generation of Cinematic Multi-Shot Long Video Narratives — CVPR 2026. Wan 2.2 en bruto falla instrucciones multi-plano; genera un solo plano estático.
- MSVBench: Towards Human-Level Evaluation of Multi-Shot Video Generation — ACL 2026. Wan2.2-I2V paridad con modelos comerciales en consistencia de vídeo; puntuación media humana 3,36/5.
- The Pygmalion Problem in Video Generation Models — arxiv 2612.35704 (dic 2026). Comportamiento de Wan2.2 con contenido representado vs real.
- HumanScore / HuM-Eval — arxiv 2604.20157 / 2604.25361 (abr 2026). Métricas de biomecánica y movimiento humano en vídeo generado.
- GAP G1, G2, G4, G5 — `GAP-G*-INVESTIGACION.md` en este proyecto (contexto de modelos Wan 2.2, Nano Banana, coste y arquitectura).

---

**Fin del documento. No se ha escrito código de producto.**
