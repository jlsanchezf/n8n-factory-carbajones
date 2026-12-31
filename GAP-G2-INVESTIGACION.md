# GAP G2 — Investigación: ¿Mantiene Nano Banana (Google AI Studio / Gemini Image) la identidad visual de un personaje entre múltiples generaciones?

**Proyecto:** carbajones (PoC, micro, prospectivo, sin Taiga)  
**Fecha:** 31 de diciembre de 2026  
**Autor:** Subagente experto en generación de imágenes con IA y modelos de difusión  
**Estado:** Documentación de investigación. No se ha escrito código de producto.

---

## 1. Contexto del GAP

El gap G2, tal como se registra en `ANALISIS-GAPS-EQUIPO.md`, plantea:

> **"No se sabe si Nano Banana (API) mantiene la identidad del personaje entre 5-10 generaciones. La consistencia visual es crítica para personajes recurrentes y la biblia visual."** (Prioridad: Alto / Impacto: Alta)

El comentario del cliente sobre este gap fue: *"Deriva esta duda a un subagente con skill suficiente para investigar, hay cientos de fuentes por internet que le pueden ayudar."*

Objetivo del proyecto: generar cortos animados de 90 segundos con personajes recurrentes que mantengan identidad visual. El personaje principal es **Lucas**, y se necesitan entre 5 y 10 imágenes de Lucas en distintos ángulos y situaciones sin que su identidad (rostro, complexión, vestuario característico, estilo) se diluya.

Modelos candidatos para imágenes: Nano Banana (Google AI Studio API externa), SDXL, IP-Adapter.

Este documento investiga únicamente la viabilidad de mantener la identidad visual de Lucas con Nano Banana y sus alternativas.

---

## 2. Hallazgos

### 2.1 ¿Nano Banana mantiene la identidad visual de un personaje entre múltiples generaciones?

**SÍ, de forma nativa y sin entrenamiento previo, siempre que se le proporcione una o más imágenes de referencia.**

Nano Banana (el apodo de Google para sus modelos de generación/edición de imagen de la familia Gemini, p. ej. `gemini-nano-banana-2.1`, `gemini-nano-banana-3` y `gemini-3-pro-image` / Nano Banana Pro) soporta **reference images** (imágenes de referencia) como entrada de la generación. El modelo usa esas imágenes para anclar el sujeto y evitar que cada generación parta de cero.

Capacidades verificadas en la documentación oficial de Google y en guías de implementación (Runware, Google AI Studio, Google Cloud):

| Capacidad | Detalle verificado |
|-----------|-------------------|
| Imágenes de referencia por llamada | Hasta **14** imágenes de referencia en una sola generación |
| Personajes consistentes por llamada | Hasta **4** personajes con consistencia de identidad |
| Objetos con fidelidad | Hasta **10** objetos |
| Consistencia entre edición y edición | Mantiene el sujeto a través de conversaciones/ediciones sucesivas (edit iterativo) |
| Cambio de formato/estilo | La identidad sobrevive a cambios de estilo (3D, acuarela, ilustración) y de contexto |
| Ángulos y poses | Permite generar el mismo personaje de frente, tres cuartos, perfil, cuerpo entero, etc., a partir de la referencia |

**Evidencia de benchmarks:** El benchmark de consistencia de personajes `character-consistency-benchmark-2026` (CharaFlow, 30/12/2026) ejecutó 100 generaciones multi-ángulo comparando Google, OpenAI y ByteDance. Nano Banana 2.1 y Nano Banana 3 obtuvieron puntuaciones altas en geometría de rostro y perfiles laterales (Nano Banana 3: 97,4; Nano Banana 2.1: 94,6 en una escala 0-100), aunque Nano Banana 2.1 mostró una ligera caída de puntuación en grids de expresión (-8,2 puntos vs. su propia línea base), lo que indica que la consistencia es alta pero **no determinista ni perfecta al 100 %**.

**Limitación importante:** Nano Banana no tiene "memoria" permanente entre sesiones de API sin estado. Si no se vuelve a pasar la imagen de referencia (o una imagen generada previamente como referencia), el modelo no recuerda a Lucas de una llamada a la siguiente. Cada generación es independiente salvo que se le inyecte la referencia.

**Veredicto 2.1:** SÍ, Nano Banana mantiene la identidad visual de un personaje entre múltiples generaciones **cuando se le alimenta la imagen de referencia del personaje en cada llamada**. No lo hace automáticamente "de memoria" entre sesiones aisladas.

---

### 2.2 ¿Cuántas imágenes de referencia se necesitan para que el modelo reconozca y mantenga al personaje?

**Mínimo funcional: 1 imagen de referencia bien tomada (retrato limpio, de frente, bien iluminado, solo el personaje).**

**Recomendado para el proyecto carbajones (Lucas): entre 2 y 4 imágenes de referencia**, preferiblemente una "hoja de personaje" (character sheet) o un kit de anclaje con:
- 1 retrato de frente (anclaje principal de identidad)
- 1 imagen de tres cuartos o perfil (para ángulos)
- 1 imagen de cuerpo entero (complexión y vestuario)
- Opcional: 1 imagen con la expresión/actitud más frecuente de Lucas

**Por qué más de una mejora el resultado:**
- Una sola referencia ancla bien el rostro, pero puede dejar ambigüedades en complexión, vestuario o detalles no visibles en ese ángulo.
- Varias referencias desde ángulos distintos estabilizan la identidad y reducen la deriva cuando se pide a Lucas de perfil, de espaldas o en acción.
- Nano Banana soporta hasta 14 referencias, por lo que hay margen de sobra para 5-10 generaciones de Lucas.

**Buenas prácticas verificadas en la comunidad de Nano Banana:**
- Subir la referencia y pedir explícitamente "same character" / "mismo personaje" en el prompt.
- Mantener el mismo ratio de aspecto entre generaciones para reducir deriva.
- Re-anclar: usar la última generación aceptada de Lucas como referencia para la siguiente, en lugar de volver siempre a la imagen original (evita deriva acumulativa).
- Repetir los descriptores de estilo (estilo cartoon, paleta de colores, contornos) en cada prompt.

**Veredicto 2.2:** Con **1 imagen de referencia** ya funciona; con **2-4 imágenes de referencia** (distintos ángulos) es robusto para el requisito de 5-10 generaciones de Lucas.

---

### 2.3 ¿Cuáles son las alternativas si Nano Banana no mantiene bien la identidad?

Si Nano Banana resulta insuficiente (deriva excesiva, coste de API, dependencia de conexión externa, o necesidad de consistencia "forense" a largo plazo), las alternativas se ordenan de menor a mayor complejidad/control:

| Alternativa | Qué es | Grado de consistencia | Entrenamiento requerido | Notas para carbajones |
|-------------|--------|-----------------------|------------------------|-----------------------|
| **IP-Adapter + SDXL** | Inyecta identidad visual desde una imagen de referencia en la generación por diffusion | Alta (rostro reconocible, no pixel-perfect) | No (cero entrenamiento) | Buena alternativa local; funciona con SDXL en ComfyUI/AUTOMATIC1111 |
| **IP-Adapter FaceID / FaceID Plus v2** | Usa InsightFace para extraer un vector de identidad facial y condicionar la generación | Muy alta para el rostro | No | Ideal si lo crítico es que Lucas tenga siempre la misma cara |
| **PuLID** | Inyección de identidad facial sin reentrenamiento, preserve editabilidad | Muy alta | No | Alternativa moderna a IP-Adapter FaceID |
| **InstantID** | Identidad facial desde una referencia en tiempo real | Alta | No | Similar a FaceID; atención a licencias (no comercial en algunos casos) |
| **LoRA por personaje (DreamBooth / Kohya_ss)** | Ajusta fino del modelo base con 15-50 imágenes del personaje | Muy alta / bulletproof | Sí (horas de compute, dataset curado) | El "endgame" para consistencia a largo plazo; se menciona en el análisis de gaps como mejora M1 |
| **ControlNet (OpenPose / Canny)** | Controla pose y composición, no identidad por sí solo | Nula para identidad | No | Se usa junto a IP-Adapter/LoRA para fijar pose de Lucas |
| **Face-swap (InsightFace / Roop)** | Reemplaza el rostro generado por el de la referencia | Pixel-perfect en el rostro | No | Útil como paso de postproducción sobre escenas ya generadas |
| **Best-of-K + Identity Memory** | Genera K variantes y selecciona la más similar a la referencia; propaga identidad entre frames | Media-alta | No | Técnica de pipeline, no de modelo |

**Recomendación de arquitectura híbrida:** Usar Nano Banana como motor principal (API, rápido, sin infraestructura propia) y tener un pipeline local de **SDXL + IP-Adapter FaceID (o LoRA de Lucas)** como plan B para generaciones críticas o para reducir la dependencia de la API externa de Google.

**Veredicto 2.3:** Existen alternativas sólidas. IP-Adapter + SDXL es la alternativa más inmediata y sin entrenamiento; LoRA por personaje es la alternativa definitiva para máxima consistencia.

---

### 2.4 ¿Cuál es el coste aproximado por generación con Nano Banana API?

Nano Banana se factura a través de la **Gemini API** (Google AI Studio / Vertex AI). No hay nivel gratuito (Free Tier) para este modelo en la API; se requiere cuenta de Google Cloud con facturación vinculada. Los precios siguientes son los list prices oficiales de Google (verificados diciembre 2026):

**Nano Banana 3 y Nano Banana 2.1 (estándar, recomendados para volumen):**

| Resolución | Tokens de salida | Coste por imagen (estándar) | Coste por imagen (Batch, -50 %) |
|------------|------------------|-----------------------------|---------------------------------|
| 1K (1024×1024) | 1.120 | **$0,0336** | ~$0,0168 |
| 2K | 1.680 | **$0,0504** | ~$0,0252 |
| 4K | 3.780 | **$0,113** | ~$0,0567 |
| 8K (solo Nano Banana 3) | 11.340 | **$0,3402** | ~$0,1701 |

**Nano Banana Pro (`gemini-3-pro-image`):** $0,134 por imagen 1K/2K; $0,24 por 4K (Batch: mitad).

**Costes adicionales por llamada (se suman a la imagen de salida):**
- Cada imagen de referencia enviada: 1.120 tokens de entrada (~$0,0017 a $0,0045 según modelo; input se factura a $1,50 por 1M tokens en Nano Banana 3/2.1).
- Tokens de "thinking" del modelo (si se usan): $7,50 por 1M tokens (puede añadir unos céntimos por imagen en llamadas complejas).
- Grounding con Búsqueda de Google: no aplicable a generación de imagen pura.

**Ejemplo de coste para el proyecto (Lucas, 5-10 imágenes a 1K):**
- 10 imágenes × $0,0336 = **$0,336** (estándar)
- Con 1 imagen de referencia por llamada: +~$0,004 de input → todavía por debajo de **$0,40** para 10 imágenes.
- Con Batch API: ~**$0,17** para 10 imágenes.

**Comparativa rápida:** Nano Banana 3/2.1 es aproximadamente un cuarto del coste de Nano Banana Pro y comparable o algo más caro que FLUX en modo rápido ($0,015 por 1K), pero mucho más barato que generar y entrenar LoRAs propias o mantener GPU local 24/7.

**Veredicto 2.4:** Entre **$0,03 y $0,06 por imagen 1K** (Nano Banana 3/2.1 estándar), muy económico para el volumen del PoC (5-10 imágenes por corto). El coste no es un bloqueador.

---

### 2.5 ¿Es viable mantener la identidad de Lucas entre 5-10 imágenes diferentes?

**SÍ, es viable, con condiciones.**

Nano Banana soporta nativamente el flujo que necesita el proyecto:
1. Crear la imagen de referencia de Lucas (retrato de personaje, estilo cartoon definido en la biblia visual, GAP G11).
2. Generar 5-10 imágenes de Lucas pasando siempre la referencia (o la última versión aceptada de Lucas) como `referenceImages`, con prompts que indiquen "same character" y el ángulo/escena deseada.
3. Re-anclar iterativamente para evitar deriva acumulativa.

**Condiciones para que sea viable en la práctica:**
- Usar **Nano Banana 3 o 2.1** (mejores que el original Nano Banana / Nano Banana 2 en consistencia según benchmarks).
- Proveer **al menos 2-4 referencias de Lucas** desde distintos ángulos al inicio (kit de anclaje).
- Establecer un **umbral de aceptación humano**: revisar cada generación y regenerar si el rostro o el vestuario de Lucas se desvían (esperar un 10-30 % de rechazos/regeneraciones, tal como se asume en GAP G1 para el vídeo).
- Mantener una **biblia visual** (estilo, paleta, contornos, proporciones) y repetir esos descriptores en cada prompt (GAP G11 pendiente).
- Tener un **plan B local** (SDXL + IP-Adapter FaceID o LoRA de Lucas) si la deriva de Nano Banana resulta inaceptable para algún plano clave.

**Veredicto 2.5:** Viable para 5-10 imágenes de Lucas. No es consistencia "forense" al 100 % determinista, pero es suficiente para un PoC de cortos animados con control de calidad humano y regeneración de planos defectuosos.

---

## 3. Recomendación

**PROCEDER con Nano Banana como motor de generación de imágenes de Lucas, con condiciones y plan B.**

- **Adoptar Nano Banana 3 o 2.1** (Gemini API) para generar las 5-10 imágenes de Lucas por corto, pasando siempre imagen(es) de referencia del personaje.
- **Crear un kit de anclaje de Lucas:** 2-4 imágenes de referencia (frente, tres cuartos/perfil, cuerpo entero) que definan su identidad visual, alineadas con la biblia visual (GAP G11).
- **Flujo de re-anclaje:** usar la última generación aceptada de Lucas como referencia para la siguiente, para minimizar deriva acumulativa.
- **Control de calidad humano:** revisar cada generación; regenerar los planos donde la identidad de Lucas se desvíe (esperar un porcentaje de rechazos).
- **Plan B:** mantener un pipeline local de **SDXL + IP-Adapter FaceID (o PuLID)** como alternativa sin dependencia de API externa, y considerar **entrenar una LoRA de Lucas** (mejora M1 del análisis de gaps) si el proyecto escala más allá del PoC y se exige consistencia bulletproof.
- **No usar Nano Banana Pro por defecto:** es 4× más caro que Nano Banana 3/2.1; reservarlo solo para planos clave donde se requiera la máxima calidad.

**No descartar Nano Banana.** Es técnicamente apto para el requisito de identidad visual de Lucas entre 5-10 generaciones, con un coste ínfimo por imagen.

---

## 4. Riesgos

| ID | Riesgo | Descripción | Impacto | Mitigación |
|----|--------|-------------|---------|------------|
| R1 | Deriva de identidad entre generaciones | Aunque se pase referencia, el rostro o vestuario de Lucas puede variar ligeramente de una imagen a otra | Medio | Re-anclar iterativamente; usar 2-4 referencias de distintos ángulos; QA humana y regeneración |
| R2 | No hay memoria persistente entre llamadas de API | Nano Banana no recuerda a Lucas entre sesiones sin volver a pasar la referencia | Medio | Siempre incluir `referenceImages` en cada llamada; guardar las imágenes de referencia maestras en el repositorio del proyecto |
| R3 | Dependencia de API externa de Google | Corte de servicio, cambios de precio o de modelo pueden interrumpir el pipeline | Medio | Mantener plan B local (SDXL + IP-Adapter); no hardcodear dependencia exclusiva de Nano Banana |
| R4 | Coste acumulado por regeneraciones | Cada generación fallida se paga; las retries son el coste oculto más grande | Bajo-Medio | Definir criterios de aceptación claros antes de generar; usar Batch API para volumen |
| R5 | Licencia y uso comercial | Verificar que los términos de Google AI Studio / Gemini API permiten uso comercial de las imágenes generadas | Medio | Revisar Términos de Servicio de Google AI Studio antes de explotar comercialmente los cortos |
| R6 | Consistencia estilo entre imágenes | Además del personaje, el estilo cartoon debe ser homogéneo (biblia visual, GAP G11) | Medio | Repetir descriptores de estilo en cada prompt; congelar el "bloque de identidad" del prompt por personaje |

---

## 5. Próximo subagente recomendado

**Subagente: Especialista en IA / ML Engineer con experiencia en generación de imágenes consistentes (Nano Banana, IP-Adapter, SDXL, LoRA, ComfyUI).**

Justificación: Tras confirmar que Nano Banana es técnicamente viable para el GAP G2, el siguiente paso es un especialista que pueda:

1. Configurar y probar Nano Banana mediante la Gemini API con imágenes de referencia de Lucas.
2. Validar la generación de 5-10 imágenes de Lucas en distintos ángulos y medir la deriva de identidad real (no solo teórica).
3. Crear el kit de anclaje de Lucas (referencias maestras) y el bloque de identidad del prompt (estilo, paleta, contornos).
4. Implementar el plan B local: SDXL + IP-Adapter FaceID (o PuLID) como alternativa sin API externa.
5. Evaluar el entrenamiento de una LoRA de Lucas (mejora M1) si se requiere consistencia bulletproof más allá del PoC.
6. Definir el pipeline de generación → revisión humana → regeneración → montaje con el vídeo de Wan 2.2 (GAP G1).

Este subagente debe ejecutarse **antes** de cerrar la decisión de producción de imágenes del proyecto y antes de cualquier gasto recurrente en la API de Google.

---

## 6. Fuentes consultadas

- Google AI Studio — `Gemini Nano Banana 2.1` (aistudio.google.com/docs/models/gemini-nano-banana-2.1)
- Google Developers Blog — *Introducing Gemini 2.5 Flash Image (aka nano-banana)* (developers.googleblog.com)
- Google Cloud Blog — *Use Gemini 2.5 Flash Image (nano banana) on Vertex AI* (cloud.google.com)
- Google Codelabs — *Generating Consistent Imagery with Gemini Nano Banana* (codelabs.developers.google.com)
- Runware Docs — *Keeping characters and products consistent (Nano Banana 2)* (runware.ai/docs/models/google-nano-banana-2/guides/character-consistency)
- CharraFlow — *Character Consistency Benchmark 2026* (github.com/iohaoyu/character-consistency-benchmark-2026)
- Artificial Studio — *Nano Banana Pricing 2027* (app.artificialstudio.ai)
- Model Pricer — *Nano Banana 3 Pricing* (modelpricer.com)
- Yovid — *Nano Banana 3 Price* (yovid.ai/blog)
- i10x.ai — *Nano Banana 3: API Pricing, 8K, Layers and Availability* (i10x.ai)
- Laozhang.ai — *Nano Banana 3 API Pricing* (blog.laozhang.ai)
- arxiv.org — *Improving Character Identity Consistency in ...* (pdf 2611.32383, SDXL + LoRA + IP-Adapter + ControlNet)
- GitHub — *DarkWaterReflection/character-consistency-comfyui* (IP-Adapter FaceID)
- GitHub — *tkottke90/comfyui-character-workflow* (guía SDXL consistente, IP-Adapter, LoRA)
- iimagined.ai — *ComfyUI Consistent Character Workflow* (IP-Adapter, PuLID, FLUX.2 klein)
- AgentBus — *How to Generate Consistent Characters Across AI Images* (IP-Adapter, textual inversion, InsightFace)

---

**Fin del documento. No se ha escrito código de producto.**