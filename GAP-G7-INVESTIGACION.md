# GAP-G7 — Control de Calidad de Generación de Vídeo con IA (Cortos Animados)

**Proyecto:** carbajones (PoC, micro, prospectivo, sin Taiga)  
**Ámbito:** Generación de cortos animados de 90 segundos con 15-20 planos cada uno  
**GAP G7:** "No se sabe cuántos planos pasan el control de calidad a la primera. Determina el coste real de producción y el porcentaje de regeneraciones."  
**Comentario del cliente:** "G7 -> Cuando hagamos las POC lo veremos. Pero un proyecto no pasará a producción sin validación humana previa."  
**Autor:** Subagente experto en control de calidad de generación de vídeo con IA  
**Fecha:** 31 de diciembre de 2026

---

## 1. Hallazgos

| Pregunta | Sí/No | Justificación |
|----------|-------|---------------|
| **¿Existe un porcentaje público y consensuado de planos de IA que pasan el QC a la primera?** | No | No hay un estándar de industria único. Las cifras disponibles dependen del modelo, el estilo, la complejidad del plano y el rigor del criterio de aceptación. Las fuentes consultadas reportan rangos muy amplios: de un 5-15% (flujos principiantes sin referencias) hasta un 60-80% (planos simples/template con buena preproducción), y sólo alrededor del 25% de los clips generados llegan al corte final en producciones documentadas (invideo.io, domer.io). |
| **¿Se pueden esperar tasas altas de aprobación automática en dibujos animados de 90 segundos con 15-20 planos?** | No (no sin validación humana) | El estilo animado/2D estilizado es más indulgente que el fotorrealista, pero la consistencia del personaje entre planos, la continuidad del movimiento y la ausencia de artefactos de morfing siguen siendo puntos de fallo frecuentes. Ninguna fuente soporta una aprobación automática sin intervención humana para un corto completo. |
| **¿Existen herramientas de control de calidad automático que puedan validar planos sin intervención humana?** | Sí, parcialmente | Existen herramientas que detectan artefactos y marca momentos problemáticos (Artlint, UploadCheck for Seedance, BytePlus AIGC video quality check, frameqc, ArtiFix, y el uso de NVIDIA Nemotron para revisión de vídeo generado). Sin embargo, todas son de "asistencia a la decisión": señalan sospechas, pero la decisión de aceptar/rechazar/regenerar sigue requiriendo criterio humano, especialmente en narrativa y continuidad entre planos. |
| **¿Está documentado el coste de regeneración por plano rechazado en el proyecto?** | No | El proyecto carbajones no documenta todavía costes unitarios de generación ni de regeneración. La literatura referencia la fórmula: coste efectivo por activo entregado = coste por intento ÷ tasa de aceptación en primera pasada. A un 40% de aceptación se paga 2,5× por plano entregado; a un 25%, 4×. |

### Hallazgos clave extraídos de la investigación

1. **Tasa de aceptación en primera pasada (First-Pass Acceptance Rate):**  
   - Flujos principiantes / sin referencias: **5–15%**.  
   - Planos simples, template, estilo consistente: **60–80%**.  
   - Planos complejos (cámara movida, personajes humanos, continuidad entre planos): **30–40%** o inferior.  
   - Sólo **~25%** de los clips generados llegan al corte final; de un clip de 15 segundos se usa de media **~5 segundos** (invideo.io).  
   - Se estima una media de **3 generaciones por plano usable**.

2. **Factores que afectan la aprobación automática de un plano:**  
   - Consistencia del personaje entre planos (misma cara, ropa, proporciones).  
   - Ausencia de artefactos visuales (morfing, miembros extraños, objetos que aparecen/disparen, texturas que se derriten).  
   - Consistencia de cámara y movimiento (no saltos de corte no deseados, física creíble).  
   - Sincronía labial y audio (cuando hay diálogo).  
   - Iluminación y estilo visual coherente con el resto del corto.  
   - Calidad del prompt y uso de referencias de imagen (image-to-video mejora drásticamente la consistencia frente a text-to-video).  
   - Duración del plano: planos más cortos (5-8 s) aguantan mejor que largos.

3. **Coste de regeneración por plano rechazado:**  
   - No hay un coste fijo universal; depende del proveedor (Runway Gen-3, Luma Dream Machine, Kling, Pika, Sora, Veo, MiniMax Hailuo) y de la resolución/duración.  
   - El impacto económico se mide en el **coste efectivo por plano entregado**: cuanto menor la tasa de aceptación en primera pasada, más intentos (y más dinero/tiempo) se necesitan por plano aprobado.  
   - Un generador más barato pero con baja tasa de aceptación puede resultar más caro que uno premium que acierte a la primera (domer.io).

4. **Porcentaje estimado para un proyecto de dibujos animados con IA (carbajones):**  
   - Escenario optimista (buenos prompts, referencias de personaje, estilo 2D estilizado, planos cortos): **40–60%** a la primera.  
   - Escenario realista (primera POC, sin biblioteca de referencias consolidada): **25–40%** a la primera.  
   - Escenario pesimista (planos complejos, muchos personajes, continuidad estricta entre 15-20 planos): **<25%** a la primera.  
   - En ningún caso se justifica saltarse la validación humana previa antes de producción, tal como exige el cliente.

5. **Herramientas de QC automático identificadas:**  
   - **Artlint** (artlint.com): detecta glitches visuales, errores de continuidad y problemas de reproducción en vídeo generado por IA.  
   - **UploadCheck for Seedance** (uploadcheck.app): inspección automática de artefactos de generación antes de publicar.  
   - **BytePlus AIGC video quality check:** detecta rangos de tiempo con problemas y emite tipos de incidencia y frames de evidencia.  
   - **frameqc** (GitHub): hojas de contacto (contact sheets) con frames muestreados para revisión rápida visual.  
   - **ArtiFix** (arxiv.org/abs/2611.40165): reparación automática de artefactos en vídeo de IA (aún en investigación).  
   - **NVIDIA Nemotron** (Hugging Face blog): clasificación de clips como pass / review / error.  
   - Todas requieren revisión humana final; ninguna aprueba un plano de forma autónoma para producción.

---

## 2. Recomendación

**Proceder, pero con validación humana obligatoria y piloto acotado.**

El GAP G7 no debe bloquear el arranque de las POC, pero sí debe gestionarse como un riesgo de coste y calendario. Se recomienda:

- Ejecutar la POC midiendo la tasa de aceptación en primera pasada de los 15-20 planos del corto piloto.
- Establecer un **gate de validación humana** previo a cualquier paso a producción (requisito explícito del cliente).
- Usar herramientas de QC automático (Artlint, frameqc o similares) como **filtro previo** que reduzca la carga de revisión humana, no como sustituto.
- Definir umbrales de aceptación por tipo de plano (simple vs. complejo) antes de escalar.

---

## 3. Riesgos

| Riesgo | Descripción | Impacto | Mitigación |
|--------|-------------|---------|------------|
| **Tasa de aceptación baja** | Si solo el 25-40% de los planos pasa a la primera, el coste real se multiplica (2,5× a 4× por plano entregado). | Alto (coste y plazo) | Medir en POC; usar referencias de personaje y estilo; acotar duración de planos. |
| **Falta de consistencia entre planos** | El personaje o el estilo cambia de un plano a otro, rompiendo la continuidad del corto. | Alto (calidad narrativa) | Generar keyframes de referencia; image-to-video en lugar de text-to-video; libreria de estilos. |
| **Confianza excesiva en QC automático** | Las herramientas automáticas tienen falsos positivos/negativos; no detectan problemas de narrativa o continuidad entre planos. | Medio (calidad) | Validación humana obligatoria; QC automático solo como filtro. |
| **Coste de regeneración no presupuestado** | Cada plano rechazado implica regeneración (tiempo + créditos de API). | Medio (presupuesto) | Presupuestar con tasa de aceptación conservadora (25-40%) en la POC. |
| **Validación humana como cuello de botella** | Revisar 15-20 planos por corto consume tiempo de persona cualificada. | Medio (plazo) | Usar contact sheets (frameqc) y QC automático para pre-filtrar. |
| **Modelo cambiante** | Los modelos de generación de vídeo evolucionan rápido; una tasa medida hoy puede no ser válida en 6 meses. | Bajo-medio | Re-medir en cada iteración de modelo; no anclarse a un solo proveedor. |

---

## 4. Próximo subagente recomendado

**n8n-workflow-patterns** o **Workflow Architect**

**Motivación:** Una vez el GAP G7 quede cuantificado mediante la POC, el siguiente paso lógico es diseñar el pipeline de producción que incorpore: generación de planos → QC automático (filtro) → validación humana (gate) → regeneración de planos rechazados → ensamblaje del corto de 90 segundos. Un especialista en patrones de flujo de trabajo podrá modelar este árbol de decisión (happy path, ramas de rechazo, bucles de regeneración, puntos de parada humana) de forma operativa en n8n, que es la herramienta de automatización del stack del VPS.

**Alternativa si se prioriza el coste:** **Automation Governance Architect** — para auditar si el coste de regeneración esperado hace viable el proyecto antes de invertir más en POC.

---

### Notas para el equipo

- Este documento es **investigación, no código de producto**. No se ha modificado ningún fichero de implementación.
- El GAP G7 queda **abierto pendiente de medición en POC**, tal como sugiere el cliente ("Cuando hagamos las POC lo veremos").
- Cumple con el Artículo 2 del Código Penal y Biblia de Operación (README, CONSUMO-VPS.md, TODO.md ya existen en el proyecto).
