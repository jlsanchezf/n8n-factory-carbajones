# GAP G9 — Investigación: ¿Es viable entrenar una LoRA por personaje para fijar la identidad visual en generación de imágenes?

**Proyecto:** carbajones (PoC, micro, prospectivo, sin Taiga)  
**Fecha:** 31 de diciembre de 2026  
**Autor:** Subagente experto en entrenamiento de modelos de difusión y LoRA (Low-Rank Adaptation)  
**Estado:** Documentación de investigación. No se ha escrito código de producto.

---

## 1. Contexto del GAP

El gap G9, tal como se registra en `ANALISIS-GAPS-EQUIPO.md`, plantea:

> **"No hay experiencia en entrenamiento de LoRA para fijar la identidad visual de personajes. Puede ser necesario para máxima consistencia visual."** (Prioridad: Bajo / Impacto: Medio)

Comentario del cliente en el análisis de gaps: *"G9 -> No hay experiencia en entrenamiento de LoRA para fijar la identidad visual de personajes. Puede ser necesario para máxima consistencia visual."*

Objetivo del proyecto: generar cortos animados de 90 segundos con personajes recurrentes (el principal es **Lucas**) que mantengan identidad visual entre generaciones (cara, pelo, ojos, ropa, expresión, postura). La mejora M1 del análisis de gaps propone precisamente "Entrenar LoRA por personaje para máxima consistencia visual".

Este documento responde a las cinco preguntas derivadas del comentario del cliente y fundamenta si el entrenamiento de LoRA por personaje es una inversión justificada para el proyecto carbajones.

---

## 2. Hallazgos

### 2.1 ¿Qué es LoRA y cómo funciona para fijar la identidad visual de personajes en generación de imágenes?

**SÍ, LoRA es la técnica estándar de ajuste fino eficiente para fijar la identidad de un personaje en modelos de difusión (Stable Diffusion, SDXL, FLUX, etc.).**

**Qué es LoRA:**
LoRA (*Low-Rank Adaptation*, Hu et al., 2021) es una técnica de fine-tuning parametétricamente eficiente. En lugar de actualizar todos los pesos del modelo base (varios GB, miles de millones de parámetros), LoRA congela los pesos originales e inyecta pequeñas matrices descompuestas de baja rango ("adapters") entrenables en las capas de atención del modelo. El resultado es un fichero adapter muy pequeño (típicamente entre 10 MB y 200 MB, frente a varios GB del modelo base) que se carga sobre el modelo base en tiempo de inferencia.

**Cómo funciona para identidad de personaje:**
Para un personaje como Lucas, se entrena una LoRA asociando una **palabra activadora (trigger word)**, por ejemplo `lucas carbajones` o `lucas oviedo`, con la apariencia visual del personaje (rostro, peinado, color de ojos, vestuario característico, complexión). Durante el entrenamiento, el modelo aprende los patrones de atención cruzada que, al aparecer la palabra activadora en un prompt, generan la identidad visual aprendida en lugar de un rostro genérico.

En la práctica para generación de imagen (etapa previa al vídeo de Wan 2.2 en el pipeline de carbajones):
1. Se reúnen imágenes de referencia de Lucas (distintos ángulos, expresiones, iluminación).
2. Se escriben descripciones (captions) para cada imagen, usando la palabra activadora para referirse al personaje.
3. Se entrena la LoRA sobre un modelo base (p. ej. SDXL o FLUX) con Kohya_ss, OneTrainer o SwarmUI.
4. En inferencia, el prompt contiene la palabra activadora (`lucas carbajones caminando por Oviedo, estilo cartoon`) y el modelo genera a Lucas con su identidad fija.

**Ventajas para carbajones:**
- Fichero ligero y portable: una LoRA por personaje pesa pocos MB; fácil de versionar, compartir y desplegar en cualquier GPU o cloud.
- Combinable: se puede apilar la LoRA de Lucas con LoRAs de estilo (cartoon) y de escenario (Oviedo) en la misma generación.
- Reutilizable: se entrena una vez por personaje y se usa en todos los cortos y planos siguientes, coste marginal cercano a cero por generación.
- No requiere reentrenar el modelo base completo (inviable en coste y tiempo).

**Limitaciones:**
- No es determinista al 100 %: reduce la deriva de identidad pero no la elimina; sigue habiendo variación entre generaciones.
- Requiere dataset curado (imágenes bien etiquetadas, variedad de ángulos/expresiones) y ajuste de hiperparámetros (tasa de aprendizaje, épocas, regularización).
- Cada personaje necesita su propia LoRA (o una LoRA multi-personaje más compleja y menos estable).
- Las LoRas de diferentes personajes pueden interferir entre sí si comparten trigger words o conceptos mal diferenciados.

**Veredicto 2.1:** LoRA es la técnica adecuada y más usada para fijar identidad visual de personajes en generación de imágenes con modelos de difusión. Es el "endgame" de consistencia (mejora M1), pero no es la única opción ni siempre la primera necesaria.

---

### 2.2 ¿Cuántas imágenes de referencia se necesitan para entrenar una LoRA de personaje (5, 10, 20, 50)?

**SÍ, existen rangos de referencia aceptados por la comunidad; el punto dulce está entre 10 y 20 imágenes de calidad y variadas, y más cantidad no siempre es mejor.**

| Número de imágenes | Adecuación para LoRA de personaje | Comportamiento esperado |
|--------------------|-----------------------------------|-------------------------|
| **5** | Mínimo funcional, frágil | Funciona para rostros sencillos, pero baja consistencia en poses, expresiones y vestuario diferentes al set de entrenamiento. Alta deriva; necesita muchas imágenes de regularización y prompts restrictivos. |
| **10** | Bueno para personajes sencillos | Umbral práctico para un personaje de dibujo animado con vestuario fijo. Consistencia aceptable en la mayoría de planos; puede fallar en ángulos poco representados. |
| **15-20** | **Punto dulce recomendado** | Mejor equilibrio entre calidad de identidad y esfuerzo de curación. Cubre frente, tres cuartos, perfil, cuerpo entero, distintas expresiones y luz. Consistencia robusta para uso en serie. |
| **30-50** | Sobredimensionado para la mayoría | Útil si el personaje cambia de vestuario frecuentemente o se requiere consistencia "forense" en muchos ángulos. Rendimiento decreciente; más tiempo de entrenamiento y más riesgo de sobreajuste (overfitting) si no se regulariza bien. |

**Factores que importan más que la cifra absoluta:**
- **Variedad:** ángulos (frente, 3/4, perfil, cuerpo entero), expresiones, iluminación, fondos distintos. Una LoRA entrenada con 10 fotos todas de frente fallará al generar a Lucas de espaldas.
- **Calidad de las imágenes:** bien expuestas, enfocadas, solo el personaje (o personaje claramente identificable), sin marcas de agua.
- **Etiquetado (captioning):** cada imagen debe describirse con la palabra activadora y detalles del atuendo/expresión, para que el modelo aprenda a asociar la identidad solo con la palabra activadora y no con el fondo o la ropa.
- **Imágenes de regularización:** se añaden imágenes genéricas (p. ej. "niño, niño dibujando, niño corriendo") para evitar que el modelo "olvide" cómo generar conceptos genéricos (desgaste del lenguaje, *language drift*) y evitar sobreajuste.
- **Estilo del proyecto:** si todo es el mismo estilo cartoon y vestuario fijo de Lucas, 10-15 imágenes bastan. Si Lucas cambia de ropa en cada corto, hacen falta más imágenes o separar la identidad del rostro (LoRA de cara) del vestuario (prompt/ControlNet).

**Veredicto 2.2:** Para Lucas en carbajones (estilo cartoon, vestuario característico, 5-10 generaciones por corto), **10-15 imágenes de referencia bien variadas** son suficientes para una LoRA funcional. 5 es el mínimo arriesgado; 20-50 solo justifican si hay muchos atuendos o ángulos exigentes.

---

### 2.3 ¿Cuánto tiempo y coste tiene entrenar una LoRA de personaje en GPU local vs cloud?

**SÍ, el entrenamiento de una LoRA de personaje es rápido y barato frente a entrenar un modelo base; el coste dominante es la curación del dataset, no el compute.**

#### 2.3.1 Tiempo de entrenamiento (estimaciones, modelo base SDXL o FLUX.1 [dev])

| Configuración | GPU local (RTX 4090 24 GB) | Cloud GPU (alquiler por hora) | Tiempo aproximado |
|---------------|----------------------------|-------------------------------|-------------------|
| 10-15 imágenes, 10-15 épocas, SDXL | Viable (24 GB justo, usar fp8/bf16) | RTX 4090 / A10G / A100 | 1-3 horas |
| 20-30 imágenes, 15-20 épocas, SDXL | Viable con optimización | RTX 4090 / A100 | 2-5 horas |
| 15-20 imágenes, FLUX.1 [dev] | Más pesado; requiere cuantificación o split | A100 recomendada | 3-8 horas |
| 50 imágenes, muchas épocas | Lento, posible sobreajuste | A100 / H100 | 5-12 horas |

*Nota: el tiempo incluye captioning automático o manual (puede añadir 30-120 min de trabajo humano).*

#### 2.3.2 Coste de compute (diciembre 2026, estimaciones de mercado)

| Escenario | Precio GPU/hora | Horas estimadas | Coste total por LoRA de personaje |
|-----------|-----------------|-----------------|-----------------------------------|
| Cloud RTX 4090 (RunPod, Vast.ai, Lambda) | ~$0,40-0,70 | 1-4 h | **~$0,40-2,80** |
| Cloud A100 40/80 GB | ~$1,10-2,20 | 1-3 h | **~$1,10-6,60** |
| GPU local (RTX 4090 propia) | Electricidad + amortización | 1-4 h | Margen eléctrico + depreciación (coste indirecto, bajo para uso esporádico) |

**Coste total real por personaje:** entre **~$1 y ~$10** de compute, más el tiempo humano de curación del dataset y validación. Una vez entrenada, la LoRA pesa pocos MB y se reutiliza indefinidamente en todos los cortos y planos de ese personaje, coste marginal por generación ≈ 0.

#### 2.3.3 Comparación con alternativas sin entrenamiento

| Técnica | ¿Entrenamiento? | Tiempo de setup | Coste | Consistencia de identidad |
|---------|-----------------|-----------------|-------|---------------------------|
| Nano Banana con imagen de referencia (GAP G2) | No | Minutos | ~$0,03-0,06/imagen (API) | Alta (no determinista) |
| IP-Adapter / IP-Adapter FaceID | No | Minutos | Local (electricidad) | Muy alta para rostro |
| PuLID / InstantID | No | Minutos | Local | Muy alta para rostro |
| **LoRA por personaje** | **Sí (1-5 h)** | **Horas (dataset + train)** | **~$1-10 compute + tiempo humano** | **Muy alta / bulletproof** |

**Veredicto 2.3:** Entrenar una LoRA de personaje es rápido (1-5 horas) y barato (~$1-10 en cloud) por personaje. El coste real no es el GPU, es el tiempo humano de curar el dataset y validar resultados. Para un PoC con un personaje (Lucas), es asequible pero no es la opción más veloz de poner en marcha.

---

### 2.4 ¿Es viable entrenar una LoRA por personaje para un proyecto de 90 cortos mensuales con múltiples personajes?

**SÍ es viable técnicamente, pero no es prioritario para el PoC inicial; se justifica más en fase de producción/scaling (mejora M1), no como requisito de arranque.**

**Cálculo de viabilidad:**
- Las LoRAs se entrenan **una vez por personaje**, no por corto. Si el proyecto tiene 3-5 personajes recurrentes, son 3-5 LoRAs para entrenar una única vez, reutilizables en los 90 cortos mensuales y en todos los planos de cada corto.
- Coste de compute total de entrenamiento: ~$5-30 (todos los personajes), despreciable frente al coste de generación de vídeo (Wan 2.2) e imágenes (Nano Banana).
- El coste por generación con LoRA es el mismo que sin ella (se carga el adapter sobre el modelo base); no hay coste recurrente adicional por usar la LoRA.

**Cuándo SÍ tiene sentido entrenar LoRA por personaje:**
- Cuando se requiere consistencia "bulletproof" entre muchos planos y episodios (la identidad no puede variar).
- Cuando Nano Banana + IP-Adapter dejan una deriva inaceptable en planos clave (rostro, vestuario).
- Cuando el proyecto escala más allá del PoC y se quiere reducir el % de regeneraciones por inconsistencia visual (GAP G6/G7).

**Cuándo NO tiene sentido (o puede esperar) en carbajones ahora:**
- Fase PoC con un personaje principal (Lucas): Nano Banana con 2-4 referencias ya cumple (GAP G2). Añadir LoRA añade complejidad operativa (dataset, entrenamiento, versionado, trigger words, posibles conflictos entre LoRAs).
- Múltiples personajes secundarios que aparecen poco: el coste de curar dataset y entrenar una LoRA por cada uno no se amortiza.
- Dependencia de modelo base: la LoRA está ligada a SDXL/FLUX; si el pipeline de imagen cambia a otro modelo base, la LoRA no sirve directamente.

**Veredicto 2.4:** Es viable entrenar una LoRA por personaje para 90 cortos mensuales con varios personajes (una sola vez por personaje, coste bajo, reutilización total), pero para el **PoC inicial es una optimización prematura**. Se recomienda validar primero con Nano Banana (+ IP-Adapter como plan B) y pasar a LoRA solo si la deriva de identidad obliga a demasiadas regeneraciones (umbral del 30-40 % de intervención humana en GAP G6).

---

### 2.5 ¿Existen alternativas más ligeras que LoRA para fijar la identidad (IP-Adapter, reentrenamiento parcial, etc.)?

**SÍ, existen varias alternativas más ligeras (sin entrenamiento o con entrenamiento mínimo) que suelen ser suficientes para fijar identidad en un PoC.**

| Alternativa | ¿Entrenamiento? | Grado de consistencia | Notas para carbajones |
|-------------|-----------------|-----------------------|-----------------------|
| **Nano Banana + imágenes de referencia** (GAP G2) | No | Alta (no determinista) | Motor principal ya validado; hasta 14 referencias, hasta 4 personajes, $0,03-0,06/imagen. |
| **IP-Adapter + SDXL/FLUX** | No | Alta para identidad general | Inyecta rasgos de una imagen de referencia mediante cross-attention. Instantáneo, cero entrenamiento. Ideal como plan B local sin API externa. |
| **IP-Adapter FaceID / FaceID Plus v2** | No (usa InsightFace) | Muy alta para el rostro | Extrae vector de identidad facial. Ideal si lo crítico es que Lucas tenga siempre la misma cara. |
| **PuLID** | No | Muy alta, preserva editabilidad | Inyección de identidad facial sin reentrenamiento. Alternativa moderna a FaceID. |
| **InstantID** | No | Alta | Identidad facial en tiempo real desde una referencia; atención a licencias (algunas no comerciales). |
| **Textual Inversion** | Sí (ligero, embeddings) | Media-alta | Aprende tokens que representan al personaje; más antiguo, menos flexible que LoRA. |
| **ControlNet (OpenPose/Canny)** | No | Nula para identidad por sí sola | Controla pose y composición; se combina con IP-Adapter/LoRA, no sustituye a la identidad. |
| **Face-swap / Roop / InsightFace** | No (post-proceso) | Pixel-perfect en rostro | Reemplaza el rostro generado por el de referencia en postproducción; útil sobre escenas ya generadas. |
| **Best-of-K + Identity Memory** | No (técnica de pipeline) | Media-alta | Genera K variantes y selecciona la más similar a la referencia; propaga identidad entre frames. |

**Jerarquía recomendada para carbajones (de más ligero a más potente):**
1. **Nivel 1 (arranque):** Nano Banana con 2-4 imágenes de referencia de Lucas + bloque de identidad en el prompt (ya validado en GAP G2).
2. **Nivel 2 (plan B local / reducir dependencia API):** SDXL + IP-Adapter (o IP-Adapter FaceID) en ComfyUI/AUTOMATIC1111, sin entrenamiento.
3. **Nivel 3 (consistencia bulletproof, mejora M1):** Entrenar LoRA de Lucas (y de otros personajes recurrentes si es necesario), una vez, reutilizable en todos los cortos.

**Veredicto 2.5:** Existen alternativas más ligeras y sin entrenamiento (Nano Banana reference, IP-Adapter, PuLID, FaceID) que cubren bien la consistencia en un PoC. LoRA es la opción más potente pero no la primera necesaria.

---

## 3. Recomendación

**BUSCAR ALTERNATIVA PRIMERO; LoRA como mejora posterior (M1), no como requisito de arranque.**

- **No entrenar LoRA todavía para el PoC.** El proyecto no tiene experiencia en entrenamiento de LoRA (ese es el gap G9), y para un personaje principal (Lucas) Nano Banana con imágenes de referencia ya cumple el requisito de identidad visual entre 5-10 generaciones (GAP G2). Añadir LoRA ahora añade complejidad operativa sin beneficio proporcional en esta fase.
- **Usar Nano Banana como motor de imagen principal** con kit de anclaje de Lucas (2-4 referencias: frente, tres cuartos/perfil, cuerpo entero) y bloque de identidad en el prompt, tal como se define en GAP G2.
- **Mantener un plan B local sin entrenamiento:** SDXL + IP-Adapter (o IP-Adapter FaceID / PuLID) para reducir la dependencia de la API de Google y como alternativa si la deriva de Nano Banana resulta inaceptable en algún plano clave.
- **Aplazar el entrenamiento de LoRA a la mejora M1** cuando se valide empíricamente (piloto de corto completo) que la inconsistencia visual obliga a más del 30-40 % de regeneraciones (GAP G6/G7). Entonces sí: entrenar una LoRA por personaje recurrente (una sola vez por personaje, reutilizable en los 90 cortos mensuales).
- **Si se llega a entrenar LoRA:** empezar por Lucas únicamente, con 10-15 imágenes variadas, en cloud RTX 4090/A100 (coste ~$1-10), y validar antes de extender a otros personajes.

**Recomendación resumida:** descartar LoRA como bloqueo de entrada; buscar alternativas más ligeras primero (Nano Banana + IP-Adapter); pasar a LoRA solo si los datos de producción lo exigen.

---

## 4. Riesgos

| ID | Riesgo | Descripción | Impacto | Mitigación |
|----|--------|-------------|---------|------------|
| R1 | Falta de experiencia en entrenamiento de LoRA | El equipo no sabe curar datasets, ajustar hiperparámetros ni validar LoRAs; riesgo de tiempo perdido y resultados pobres | Medio | Aplazar LoRA a la mejora M1; asignar a un subagente especializado cuando se decida entrenar |
| R2 | Sobreajuste (overfitting) de la LoRA | Con pocas o poco variadas imágenes, la LoRA reproduce las fotos de entrenamiento pero falla en nuevos ángulos/expresiones | Medio | Usar 10-15 imágenes variadas, imágenes de regularización y no exceder épocas |
| R3 | Conflicto entre LoRAs de varios personajes | Si se entrenan LoRAs para múltiples personajes con trigger words mal diferenciadas, pueden mezclarse identidades | Bajo-Medio | Usar trigger words distintas y específicas por personaje (`lucas carbajones`, `ana Oviedo`, etc.) |
| R4 | Acoplamiento al modelo base | Una LoRA entrenada en SDXL no sirve si el pipeline cambia a otro modelo base (p. ej. FLUX, Nano Banana) | Medio | Documentar el modelo base de cada LoRA; no depender exclusivamente de una LoRA para la identidad |
| R5 | Complejidad operativa innecesaria en PoC | Dataset, entrenamiento, versionado y trigger words añaden carga que el PoC no necesita todavía | Bajo | Validar primero con Nano Banana + IP-Adapter; entrenar LoRA solo si los datos de producción lo exigen |
| R6 | Deriva de identidad no eliminada ni con LoRA | Incluso con LoRA, la identidad no es 100 % determinista; sigue habiendo variación y posible necesidad de QA humana y regeneración | Medio | Mantener control de calidad humano y re-anclaje; no esperar consistencia "forense" al 100 % |

---

## 5. Próximo subagente recomendado

**Subagente: Especialista en IA / ML Engineer con experiencia en entrenamiento de LoRA para modelos de difusión (Kohya_ss, OneTrainer, SwarmUI, SDXL/FLUX) y pipelines de identidad de personaje.**

Justificación: Tras confirmar que (1) LoRA es técnicamente viable y asequible por personaje, pero (2) no es prioritaria para el PoC inicial porque Nano Banana y las alternativas sin entrenamiento cubren la necesidad de identidad visual, el siguiente subagente debe ser lanzado **solo si y cuando** los datos de un piloto de corto completo demuestren que la inconsistencia visual obliga a más del umbral de regeneraciones aceptable. Sus tareas serían:

1. Curar el dataset de Lucas (10-15 imágenes variadas, bien captionadas, con trigger word definida).
2. Entrenar y validar una LoRA de Lucas sobre SDXL/FLUX en cloud GPU (RTX 4090/A100).
3. Integrar la LoRA en el pipeline de generación de imágenes (ComfyUI/SD webui) y medir la reducción de deriva vs. Nano Banana/IP-Adapter.
4. Definir el proceso de versionado y reutilización de la LoRA en los 90 cortos mensuales.
5. Evaluar si merece la pena extender a otros personajes recurrentes.

Este subagente debe ejecutarse **después** de validar el pipeline base con Nano Banana y solo si la mejora M1 (LoRA por personaje) se activa por necesidad real de consistencia, no como requisito de arranque.

---

## 6. Fuentes consultadas

- Hu et al. — *LoRA: Low-Rank Adaptation of Large Language Models* (arxiv 2106.09685), base técnica de LoRA aplicada a modelos de difusión.
- Kohya_ss / kohya-ss/sd-scripts — herramienta estándar de entrenamiento de LoRA para Stable Diffusion/SDXL.
- OneTrainer — interfaz de entrenamiento de LoRA y Textual Inversion para modelos de difusión.
- Civitai / Hugging Face — repositorios y ejemplos de LoRAs de personajes y estilos (rangos de 10-20 imágenes como referencia de comunidad).
- GAP G2 (`GAP-G2-INVESTIGACION.md`) — identidad de Lucas con Nano Banana (referencias, coste, alternativas IP-Adapter).
- GAP G6 (`GAP-G6-INVESTIGACION.md`) — automatización, % de intervención humana y mejora M1 (LoRA por personaje).
- ANALISIS-GAPS-EQUIPO.md — gap G9 y mejora M1 del proyecto carbajones.

---

**Fin del documento. No se ha escrito código de producto.**
