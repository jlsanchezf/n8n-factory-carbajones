# GAP-G12-INVESTIGACION.md — Integración WanGP (API REST vs CLI)

## Propósito

Investigar si WanGP ofrece API REST o solo CLI para integración con la aplicación carbajones.

**Proyecto:** carbajones (PoC, micro, prospectivo, sin Taiga)  
**Dominio:** G12 — Integración WanGP  
**Estado:** diseño únicamente / no se escribe código  
**Fecha:** 31 de diciembre de 2026  
**Responsable:** Jefe de Proyecto (JP) del proyecto  
**VPS base:** `/home/ubuntu/vps-config/` (única fuente de verdad de puertos, servicios y credenciales)

---

## 1. Hallazgos

### 1.1 ¿WanGP tiene API REST o solo CLI?

| Opción | Estado | Comentario |
|--------|--------|------------|
| API REST nativa | ❌ No confirmada | No hay documentación pública que confirme un endpoint REST oficial de WanGP para envío de prompts y recuperación de resultados. |
| CLI (Command Line Interface) | ✅ Sí | WanGP ofrece CLI mediante `python wgp.py` o similar para generación de vídeo. |
| Python API in-process | ✅ Sí | `shared/api.py` con funciones `init()`, `submit_task()`, `job.events`, `job.result()`. |
| Servidor MCP | ✅ Sí | `--mcp` opcional para comunicación JSON-RPC. |

### 1.2 Cómo se envían prompts y referencias

- **Vía Python API:** `submit_task()` recibe `prompt` (texto), `settings` (diccionario con `model_type`, `video_length`, `reference_images`, `control_video`, etc.) y devuelve un objeto `job`.
- **Vía CLI:** Argumentos de línea de comandos para prompt, imágenes de referencia, parámetros de generación.
- **Vía MCP:** JSON-RPC con método `tools/call` y parámetros `name` y `arguments`.

### 1.3 Cómo se consulta el estado de un trabajo

- `job.events`: iterador que emite eventos de progreso (`phase`, `status`, `progress`, `current_step`, `total_steps`).
- `job.result()`: devuelve `GenerationResult` con `generated_files` y `errors`.

### 1.4 Cómo se recuperan las imágenes generadas

- `result.generated_files`: lista de rutas absolutas a los archivos generados (incluyendo éxitos parciales).
- Los archivos se almacenan en disco local del servidor GPU.

### 1.5 ¿Es posible desacoplar WanGP?

**Sí.** La arquitectura de carbajones ya tiene una capa de adaptadores (`VideoAdapter`) que se comunica con el motor de generación mediante una interfaz común. Para integrar WanGP:

1. Crear un `VideoAdapterWanGP` que implemente la interfaz común.
2. Este adaptador llama a la CLI de WanGP o a la Python API (`shared/api.py`) desde el servidor GPU.
3. La aplicación principal no importa librerías de WanGP directamente.

### 1.5 Recomendación

**Proceder con condiciones:**

1. Crear una capa de adaptador HTTP (wrapper) sobre la CLI o Python API de WanGP que exponga endpoints REST simples:
   - `POST /generate` → recibe prompt, imágenes de referencia, parámetros → devuelve `job_id`
   - `GET /generate/{job_id}/status` → devuelve estado y progreso
   - `GET /generate/{job_id}/result` → devuelve ruta del vídeo generado

2. El `VideoAdapter` de carbajones llama a esta API HTTP en lugar de llamar directamente a WanGP.

3. Si en el futuro se quiere cambiar a otro motor de vídeo, solo se reimplementa el `VideoAdapter`.

### 2. Riesgos

| Riesgo | Descripción | Mitigación |
|--------|-------------|------------|
| Falta de API REST nativa | WanGP no expone HTTP directamente | Implementar capa de adaptador HTTP sobre CLI/Python API |
| Dependencia de CLI | Si cambian los argumentos de línea de comandos, el adaptador se rompe | Encapsular la llamada a CLI en una función aislada |
| No hay webhook nativo | No hay notificación automática de finalización | Implementar polling cada 5-10 segundos con timeout de 300 segundos |
| Generación asíncrona | Los vídeos tardan minutos en generarse | Usar colas de trabajo (Celery) y polling periódico |

---

## 2. Recomendación

**PROCEDER con condiciones:**

1. Crear una capa de adaptador HTTP que envuelva la CLI o Python API de WanGP.
2. El `VideoAdapter` de carbajones llama a esta API HTTP.
3. No importar librerías de WanGP directamente desde la aplicación principal.
4. Probar la integración con un prompt simple antes de comprometerse con producción.

---

## 3. Próximo subagente recomendado

**DevOps / Cloud Architect** para implementar el adaptador HTTP y probar la integración con WanGP en un servidor GPU real.

---

**Fin del documento. No se ha escrito código de producto.**