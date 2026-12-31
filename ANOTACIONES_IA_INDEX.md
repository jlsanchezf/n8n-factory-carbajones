# 📋 Índice de Anotaciones IA: — Proyecto carbajones

Este documento lista todos los puntos marcados con **🔍 IA:** en los documentos de prospección.
Cada anotación requiere revisión y decisión del cliente antes de pasar a ejecución.

| # | Documento | Sección / Contexto | Anotación |
|---|-----------|-------------------|-----------|
| 1 | ALCANCE-REQUISITOS.md | IA: Confirmar que Wan 2.2 puede generar movimiento real en 4-8 segundos. Si no, el obje... | [Revisar en Wiki.js] |
| 2 | ALCANCE-REQUISITOS.md | IA: Verificar si Qwen3-TTS/Kokoro/Piper permiten sincronización labial aceptable con el... | [Revisar en Wiki.js] |
| 3 | ALCANCE-REQUISITOS.md | IA: Definir dónde se guardarán modelos, referencias y generaciones (volumen persistente... | [Revisar en Wiki.js] |
| 4 | ANALISIS_FUNCIONAL.md | IA: Confirmar que 20 pasos de inferencia son suficientes para calidad aceptable en 1024... | [Revisar en Wiki.js] |
| 5 | ANALISIS_FUNCIONAL.md | IA: Decidir si Kokoro o Piper son suficientes para clonar voz de personaje con pocos mi... | [Revisar en Wiki.js] |
| 6 | ANALISIS-GAPS-EQUIPO.md | IA: Probar con 5-10 generaciones si se mantiene el estilo y aspecto del personaje. | [Revisar en Wiki.js] |
| 7 | ANALISIS-GAPS-EQUIPO.md | IA: Medir coste real en el prototipo (cuántas imágenes, cuántos vídeos, cuántos segundo... | [Revisar en Wiki.js] |
| 8 | ANALISIS-GAPS-EQUIPO.md | IA: Probar con imágenes reales de referencia de Oviedo y verificar si la IA las reconoce. | [Revisar en Wiki.js] |
| 9 | ANALISIS_TECNICO.md | IA: Verificar disponibilidad y licencia comercial de Wan 2.2 para uso comercial. | [Revisar en Wiki.js] |
| 10 | ANALISIS_TECNICO.md | IA: Verificar cuota gratuita de Google AI Studio y coste por imagen generada. | [Revisar en Wiki.js] |
| 11 | ANALISIS_TECNICO.md | IA: Verificar si T4 de Colab gratuito es suficiente para SDXL y Wan 2.2, o si se necesi... | [Revisar en Wiki.js] |
| 12 | CONTRATO-API.md | IA: Confirmar que el endpoint de generación de vídeo acepta imágenes de referencia y pa... | [Revisar en Wiki.js] |
| 13 | CONTRATO-API.md | IA: Definir formato de salida (MP4, WebM) y resolución máxima del corto final. | [Revisar en Wiki.js] |
| 14 | GOBERNANZA-ESCALABILIDAD.md | IA: Confirmar si este presupuesto es aceptable para el volumen esperado de cortos mensu... | [Revisar en Wiki.js] |
| 15 | GOBERNANZA-ESCALABILIDAD.md | IA: Definir cuántas imágenes por mes se pueden generar con la cuota gratuita y cuándo s... | [Revisar en Wiki.js] |
| 16 | HLD.md | IA: Verificar si WanGP tiene API REST o solo CLI para integración. Definir cómo se enví... | [Revisar en Wiki.js] |
| 17 | HLD.md | IA: Verificar VRAM mínima requerida (24GB? 48GB?) y si funciona en GPU T4 de Colab grat... | [Revisar en Wiki.js] |
| 18 | INTELIGENCIA-DOMINIOX-MERCADO.md | IA: Verificar si este coste es realista con modelos actuales de vídeo por imagen (SDXL,... | [Revisar en Wiki.js] |
| 19 | INTELIGENCIA-DOMINIOX-MERCADO.md | IA: Verificar si hay datos reales o es una estimación aproximada. | [Revisar en Wiki.js] |
| 20 | LLD.md | IA: Confirmar si resolution_width/height deben ser 512x512, 1024x1024 o personalizable ... | [Revisar en Wiki.js] |
| 21 | LLD.md | IA: Definir número máximo de reintentos y tiempo de timeout por trabajo. | [Revisar en Wiki.js] |
| 22 | MAPA-PREGUNTAS-ABIERTAS.md | IA: Estas 6 preguntas son críticas para decidir si el proyecto es viable. Cada respuest... | [Revisar en Wiki.js] |
| 23 | MAPA-PREGUNTAS-ABIERTAS.md | IA: Verificar si Wan 2.2 realmente permite movimiento real de personajes hablando y cam... | [Revisar en Wiki.js] |
| 24 | MAPA-PREGUNTAS-ABIERTAS.md | IA: Decidir entre Nano Banana (API externa, pago por uso) y modelos locales (SDXL, Qwen... | [Revisar en Wiki.js] |
| 25 | PRODUCTO-DOMINIOX-APIFICADO.md | IA: Verificar si este coste es aceptable para el cliente objetivo o si hay que optimiza... | [Revisar en Wiki.js] |
| 26 | PRODUCTO-DOMINIOX-APIFICADO.md | IA: Validar con clientes potenciales si estos rangos de precio son aceptables. | [Revisar en Wiki.js] |
| 27 | PROMPT_MAESTRO.md | IA: Confirmar qué modelos se usarán finalmente (Nano Banana, SDXL, Wan 2.2, etc.). | [Revisar en Wiki.js] |
| 28 | PROMPT_MAESTRO.md | IA: Verificar licencias de SDXL, IP-Adapter, modelos de voz antes de uso comercial. | [Revisar en Wiki.js] |
| 29 | PROPUESTA-SOLUCION.md | IA: Validar con pruebas reales antes de comprometerse con este precio de venta. | [Revisar en Wiki.js] |
| 30 | PROPUESTA-SOLUCION.md | IA: Verificar si es realista con la cuota de GPU disponible y el tiempo de generación p... | [Revisar en Wiki.js] |
| 31 | TENDENCIAS-DOMINIO1-OTROS-SECTORES.md | IA: Definir la biblia visual concreta (colores, contornos, proporciones) antes de gener... | [Revisar en Wiki.js] |

---
Total de anotaciones pendientes: 31

Cada anotación requiere decisión del cliente antes de pasar a ejecución del proyecto.

**Cómo usar:** Revisar cada anotación, responder con decisión (sí/no/modificar) y el JP actualizará el documento correspondiente.