# GAP G5 — Investigación: Integración de WanGP como servicio independiente y desacoplado

**Proyecto:** carbajones (PoC, micro, prospectivo, sin Taiga)  
**Fecha:** 31 de diciembre de 2026  
**Autor:** Subagente experto en integración de modelos de vídeo con IA y arquitectura de sistemas  
**Estado:** Documentación de investigación. No se ha escrito código de producto.

---

## 1. Contexto del GAP

El gap G5 (ver `ANALISIS-GAPS-EQUIPO.md`, tabla de gaps, fila G5) plantea:

> "No hay experiencia en integración de WanGP como servicio independiente y desacoplado. La arquitectura depende de esta integración sin acoplar la aplicación a WanGP."

El `HLD.md` (sección 2.4 Adaptador de WanGP, línea 118) deja este punto como pendiente explícito con una advertencia:

> [!WARNING] Verificar si WanGP tiene API REST o solo CLI para integración. Definir cómo se envían prompts y referencias.

El `ARQUITECTURA-DOMINIOX-GESTION-OFICINA.md` (sección 6, líneas 262-263) reabre las mismas preguntas:

- Investigar las interfaces disponibles de WanGP (API REST, HTTP, CLI).
- Verificar si WanGP soporta envío de imágenes de referencia (image-to-video).

El objetivo del proyecto es que la aplicación principal (FastAPI + PostgreSQL + colas de trabajo) se comunique con WanGP a través de un `VideoAdapter` intercambiable, sin importar librerías de WanGP directamente, de modo que en el futuro se pueda sustituir WanGP por otro motor de vídeo (Kling, Sora, Runway, etc.) sin tocar el resto del sistema.

Este documento responde a las cinco preguntas del cliente y fundamenta la decisión de arquitectura sobre WanGP.

---

## 2. Hallazgos

### 2.1 ¿WanGP tiene API REST o solo CLI para integración con aplicaciones externas?

**NO (no nativa).** WanGP no expone una API REST/HTTP propia de fábrica para integración externa.

Lo que WanGP sí ofrece, según su documentación oficial (`deepbeepmeep/WanGP`, docs/API.md, docs/README.md, docs/DEEPY.md):

| Interfaz | Descripción | ¿Útil para app externa? |
|----------|-------------|-------------------------|
| **CLI** | `python wgp.py` con flags (`--listen`, `--server-port`, `--offline`, `--mcp`, `--mcp-host`, `--mcp-api-version`, etc.). | Parcial: es la forma de lanzar el servicio, no una API de integración por sí misma. |
| **Gradio Web UI** | Interfaz gráfica local para generación manual. | No: está pensada para uso humano, no para automatización de app externa. |
| **Python API (`shared/api.py`)** | Wrapper in-process sobre la ruta de generación de WanGP. `init(root=...)`, `session.submit_task(settings)`, `job.events`, `job.result()`. | **Limitado:** es in-proceso (mismo proceso de Python que WanGP). No es un servidor HTTP remoto al que llamar desde otra máquina. |
| **MCP (Model Context Protocol)** | `--mcp` expone herramientas de generación a agentes mediante MCP (stdio o host remoto con `--mcp-host`). | Parcial: diseñado para agentes/IA, requiere transporte MCP; no es REST directo. |
| **Deepy** | Asistente conversacional interno de WanGP para generar vídeo/imagen/audio. | No: interfaz de chat interna. |

**Conclusión:** WanGP no tiene un endpoint REST `POST /generate` ni `GET /tasks/{id}` nativo que la aplicación de carbajones pueda llamar por HTTP desde otro servidor. Para integrar WanGP desde una app externa (FastAPI en 127.0.0.1:8000) habría que añadir una **capa fina de adaptación HTTP** (wrapper) sobre la Python API de WanGP, o exponer el MCP de WanGP mediante un transporte remoto. Esto es factible, pero no es "out of the box".

> Nota: existen servicios cloud de terceros (Alibaba Model Studio / DashScope, geekai.co, CrazyRouter, apiverse.ai) que exponen Wan 2.2 mediante API REST, pero son APIs del modelo Wan 2.2 en la nube, **no** son WanGP, y no resuelven la integración con una instancia local de WanGP.

### 2.2 ¿Cómo se envían prompts y imágenes de referencia a WanGP?

**SÍ, con matices.** WanGP soporta envío de prompts de texto y múltiples tipos de entrada de imagen/vídeo/audio, pero el mecanismo depende de la interfaz usada:

**Vía Python API (`shared/api.py`)** — `session.submit_task(settings)` con un diccionario `settings` que incluye:

| Campo | Descripción |
|-------|-------------|
| `model_type` | identificador del modelo (ej. una variante de Wan 2.2, LTX, Hunyuan, etc.) |
| `prompt` | prompt de texto principal |
| `video_length` / `duration_seconds` | duración del clip |
| `force_fps` | fps forzado |
| Entradas de imagen (media inputs) | `start image` (primera imagen), `end image` (última imagen), `reference images` (imágenes de referencia inyectadas en frames específicos), `background` |
| Entradas de vídeo | `control video` / `source video` (VACE, continuación de vídeo), `injected frames` |
| Entradas de audio | `audio prompt` / `soundtrack`, `speaker` (audio de referencia) |

**Vía Gradio Web UI:** campos de texto para el prompt y subidores de archivos para Start Image, End Image, Reference Images, Control Video, etc.

**Vía Deepy (chat):** plantillas "Video Generator", "Video Generator with Ref.", "Video With Speech"; se pueden añadir referencias con `/add <path>`.

**Particularidades de WanGP sobre referencias de imagen:**
- Si se dan Start Image y End Image, WanGP usa End Image si ambas están presentes; Start Image es la emparejada con los prompts de texto.
- Las referencias inyectadas tienen etiqueta temporal (ej. "Image reference no 2 (Frame 2s/15s)"); una referencia en el extremo de una ventana se identifica como end image.
- VACE permite inyectar personas/objetos de referencia en posiciones de frame concretas y forzar áreas a mantenerse o reemplazarse mediante máscara de vídeo.

**Conclusión:** Sí, se pueden enviar prompts e imágenes de referencia, pero la forma estructurada y automatizable es la Python API in-process (dict `settings`), no una llamada REST con JSON multipart.

### 2.3 ¿Cómo se consulta el estado de un trabajo de generación de vídeo?

**SÍ, vía Python API in-process.** No hay endpoint HTTP de consulta de estado nativo.

Mecanismos disponibles en WanGP:

| Mecanismo | Qué devuelve | Uso |
|-----------|--------------|-----|
| `job.events` (iterador) | `ProgressUpdate` (phase, status, progress, current_step, total_steps), `PreviewUpdate` (imagen previa latente), `StreamMessage` (stdout/stderr), eventos de error | Consumo en tiempo real del progreso y logs de generación |
| `job.result()` | `GenerationResult` con `success`, `generated_files` (lista de rutas absolutas), `errors` (lista de `GenerationError` con stage y mensaje) | Resultado final tras completado |
| `job.cancel()` | solicita cancelación de la generación activa | Interrupción |
| Herramientas MCP | consultas de estado y generación desde agentes compatibles con MCP | Integración con agentes IA |

Los eventos de progreso incluyen la fase de inferencia y porcentaje, permitiendo a un orquestador externo saber si un trabajo está en curso, completado o fallado. Los errores no lanzan excepción desde `submit_task`; aparecen en `result.errors` y en eventos `on_error`.

**Conclusión:** El estado se consulta de forma sincrónica/bloqueante o mediante iteración de eventos dentro del mismo proceso donde corre WanGP. Desde una app externa separada no hay `GET /tasks/{id}` directo; habría que exponerlo mediante la capa de adaptación HTTP mencionada en 2.1.

### 2.4 ¿Cómo se recuperan los vídeos generados?

**SÍ, vía `result.generated_files`.**

`GenerationResult.generated_files` es una lista de rutas absolutas a todos los archivos generados por el trabajo, incluidas ejecuciones con éxito parcial. Ejemplo de ruta: `C:\WanGP\outputs\clip_001.mp4` (o el equivalente en Linux según `output_dir`).

- El directorio de salida se configura con `output_dir` en `init(...)` o con la clave `rgba_video_output` / rutas de `wgp_config.json`.
- Los archivos persisten en disco local (no hay auto-purgado a las 24 horas como ocurre en las APIs cloud de Alibaba Model Studio; esos son servicios de terceros, no WanGP local).
- Además del archivo de vídeo, `generated_files` puede incluir metadatos, previews y otros medios según el modelo.

**Conclusión:** La recuperación de archivos es directa y local desde la Python API. Desde una app externa, el `VideoAdapter` debería copiar o exponer esos archivos (volumen compartido, S3, o descarga vía HTTP tras el wrapper).

### 2.5 ¿Es posible desacoplar WanGP de la aplicación principal para cambiar a otro motor de vídeo en el futuro?

**SÍ, arquitectonicamente posible, con una condición de implementación.**

Factores a favor del desacoplamiento:

1. WanGP se ejecuta como aplicación independiente (`python wgp.py`) en un servidor GPU separado (Vultr, RunPod, Modal o servidor local con GPU NVIDIA). No está embebido en la app principal.
2. La arquitectura de carbajones ya prevé una capa de `VideoAdapter` con interfaz común (`generate(prompt, parameters, references) -> result_path`, `health_check()`), implementada para "Wan 2.2 vía WanGP" en servidor GPU remoto (ver `HLD.md` sección 2.3 y `ARQUITECTURA-DOMINIOX-GESTION-OFICINA.md` sección 2.4).
3. La app principal no importa librerías de WanGP directamente; todo el acoplamiento queda contenido en el `VideoAdapter`.
4. La configuración de conexión (URL, puerto, autenticación) vive en variables de entorno / `.env` (`WANGI_URL`, `WANGI_API_KEY`), no hardcodeada.

Condición / esfuerzo necesario:

- Como WanGP no tiene API REST nativa (2.1), el `VideoAdapter` no puede llamar a WanGP por HTTP directamente. Debe añadirse una **capa fina de exposición HTTP** sobre la Python API de WanGP (ej. un pequeño servidor FastAPI/Flask que corra junto a WanGP en el servidor GPU y exponga `POST /generate`, `GET /tasks/{id}`, `GET /files/{path}`), o bien usar el transporte MCP de WanGP remoto. Ese wrapper es lo que el `VideoAdapter` llamaría realmente.
- Al cambiar a otro motor (Kling, Sora, Runway, modelos locales alternativos), solo se reimplementa el `VideoAdapter` (y posiblemente su wrapper HTTP correspondiente), sin tocar el backend, el gestor de trabajos ni la base de datos.

**Conclusión:** El desacoplamiento es posible y está alineado con el diseño de adaptadores del proyecto, pero requiere implementar el puente HTTP (o MCP remoto) entre la app y WanGP, porque WanGP no lo ofrece nativamente.

---

## 3. Recomendación

**BUSCAR ALTERNATIVA / PROCEDER CON CONDICIONES — no descartar WanGP, pero no asumir integración REST nativa.**

| Opción | Veredicto | Justificación |
|--------|-----------|---------------|
| Usar WanGP tal cual, sin wrapper | ❌ No viable | No tiene API REST/HTTP nativa; su Python API es in-proceso. Una app FastAPI externa no puede llamarla directamente desde otro servidor. |
| Usar WanGP con capa fina de adaptación HTTP (wrapper sobre `shared/api.py`) | ✅ Proceder con condiciones | Permite mantener a WanGP como motor inicial y cumplir el requisito de adaptador intercambiable. El wrapper es desarrollo adicional menor, pero necesario. |
| Usar API REST de terceros (Alibaba Model Studio, geekai, CrazyRouter, apiverse) para Wan 2.2 | ⚠️ Alternativa válida | Sí tiene REST nativo, pero es modelo cloud de terceros (no WanGP local), con costes por segundo, datos retenidos 24 h, y dependencia de proveedor externo. Rompe el objetivo de ejecutar WanGP en servidor GPU propio. |
| Descartar WanGP y adoptar otro motor con REST nativo desde el inicio | ⚠️ Alternativa | Únicamente si el cliente prioriza "integración REST sin wrapper" sobre "motor local propio". Requiere reevaluar costes, licencias y hardware. |

**Recomendación del subagente:** Proceder con **WanGP como motor inicial**, implementando el `VideoAdapter` sobre una **capa fina de adaptación HTTP** (wrapper) expuesta en el servidor GPU de WanGP. Esto preserva:
- Ejecución local/independiente de WanGP en servidor GPU propio.
- Interfaz común de adaptador en la app principal.
- Capacidad de cambiar a otro motor en el futuro reimplementando solo el `VideoAdapter`.

---

## 4. Riesgos

| ID | Riesgo | Descripción | Impacto | Mitigación |
|----|--------|-------------|---------|------------|
| R1 | Falta de API REST nativa en WanGP | No hay `POST /generate` ni `GET /tasks/{id}`; se necesita wrapper HTTP propio sobre la Python API in-process. | Medio | Desarrollar wrapper ligero (FastAPI/Flask) en el servidor GPU que exponga generación, consulta de estado y descarga de archivos; el `VideoAdapter` llama a ese wrapper. |
| R2 | Acoplamiento accidental a la Python API de WanGP | Si el `VideoAdapter` importa `shared.api` directamente, se rompe el desacoplamiento. | Medio | El `VideoAdapter` solo habla HTTP/MCP contra el wrapper; nunca importa librerías de WanGP. |
| R3 | Estado y recuperación de archivos desde app externa | Sin wrapper, no hay forma de consultar progreso ni obtener rutas de archivos desde fuera del proceso de WanGP. | Medio | El wrapper debe exponer endpoints de estado (`GET /tasks/{id}`) y entrega de archivo (`GET /files/{id}` o proxy de descarga). |
| R4 | Cambio de motor de vídeo en el futuro | Cada nuevo motor puede tener distinta API, parámetros y formatos de referencia. | Medio | Mantener el contrato del `VideoAdapter` estable (`generate`, `health_check`); mapear parámetros propios de cada motor dentro de su adaptador. |
| R5 | Dependencia de un único servidor GPU | WanGP corre en una instancia GPU externa; si cae, la generación de vídeo se detiene. | Medio | Diseñar el gestor de trabajos con reintentos y colas; permitir varios proveedores GPU (Vultr/RunPod/local) tras el adaptador. |
| R6 | Licencias de WanGP / Wan 2.2 | Uso comercial de los cortos generados podría estar restringido según la licencia del modelo. | Alto | Verificar licencias de WanGP y Wan 2.2 antes de explotación comercial (véase gap G10 del análisis de gaps). |

---

## 5. Próximo subagente recomendado

**Subagente: Ingeniero de software / Arquitecto de backend con experiencia en integración de servicios de IA y diseño de adaptadores (interfaz común, puertos y adaptadores).**

Justificación: Tras confirmar que WanGP no tiene API REST nativa y que requiere una capa de adaptación HTTP para ser invocado desde la aplicación de carbajones, el siguiente paso es un perfil que pueda:

1. Diseñar e implementar el `VideoAdapter` con la interfaz común definida en `HLD.md` (`generate`, `health_check`).
2. Definir el wrapper HTTP fino sobre la Python API de WanGP (endpoints de generación, consulta de estado, entrega de archivo).
3. Especificar el contrato de comunicación app ↔ servidor GPU (variables de entorno `WANGI_URL`, `WANGI_API_KEY`, autenticación, serialización de prompts y referencias).
4. Validar el desacoplamiento: demostrar que se puede cambiar el adaptador por otro motor sin modificar el backend ni el gestor de trabajos.
5. Estimar el esfuerzo de desarrollo del wrapper y su despliegue en el servidor GPU.

Este subagente debe ejecutarse **antes** del LLD detallado y de cualquier decisión de despliegue de WanGP en servidor GPU externo.

---

## 6. Fuentes consultadas

- GitHub `deepbeepmeep/WanGP` — docs/API.md (Python API `shared/api.py`, `init`, `submit_task`, `job.events`, `job.result`, `GenerationResult`, `generated_files`, eventos de progreso/error, cancel), docs/README.md (CLI, Gradio, `--mcp`, `--mcp-host`, ejecución independiente en servidor GPU), docs/DEEPY.md (plantillas de generación, referencias de imagen), docs/PROMPTS.md (start/end/reference images, control video, audio prompt), docs/MODELS.md (Wan 2.2-based models, Prism Video), docs/VACE.md (referencias inyectadas, máscaras de vídeo).
- GitHub `Faadred/Wan2GP`, `Square-Zero-Labs/Wan2GP`, `axiomgraph/WanGP-Portable` — forks y variantes de WanGP.
- Alibaba Cloud Model Studio / DashScope — Wan 2.2 image-to-video by first and last frame API reference (REST, `POST /api/v1/services/aigc/image2video/video-synthesis`, `GET /api/v1/tasks/{task_id}`, retención 24 h) — servicio de terceros, no WanGP local.
- geekai.co, CrazyRouter, apiverse.ai — wrappers REST de Wan 2.2 (t2v/i2v/kf2v/move/mix) — APIs de modelo en la nube, no WanGP.
- Documentación interna del proyecto carbajones: `HLD.md` (sección 2.4 Advertencia pendiente de verificar), `ARQUITECTURA-DOMINIOX-GESTION-OFICINA.md` (sección 6 integración con WanGP), `ANALISIS-GAPS-EQUIPO.md` (gap G5), `ANOTACIONES_IA_INDEX.md` (ítem 16: verificar si WanGP tiene API REST o solo CLI).

---

**Fin del documento. No se ha escrito código de producto.**
