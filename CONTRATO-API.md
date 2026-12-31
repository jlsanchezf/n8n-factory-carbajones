# CONTRATO-API.md — Proyecto carbajones

## Propósito y alcance

Este fichero define los endpoints REST, esquemas de datos, versionado y medidas de seguridad de la API para la plataforma de generación de cortos animados con IA. Es un **contrato de diseño únicamente**: no se escribe código de producto en esta fase.

**Proyecto:** carbajones (PoC, micro, prospectivo, sin Taiga)  
**Dominio:** D4 — Contrato de API y modelo de datos  
**Estado:** diseño únicamente / no se escribe código  
**Fecha:** 30 de diciembre de 2026  
**Responsable:** Jefe de Proyecto (JP) del proyecto  
**VPS base:** `/home/ubuntu/vps-config/` (única fuente de verdad de puertos, servicios y credenciales)  
**Referencia:** `PROMPT_MAESTRO.md` (especificación técnica del proyecto)

---

## 1. Principios de diseño de API

| Principio | Descripción |
|-----------|-------------|
| RESTful | Endpoints basados en recursos con métodos HTTP estándar (GET, POST, PUT, DELETE). Los identificadores de recurso son UUID. |
| Versionado | Prefijo `/api/v1/` para la primera versión estable. Futuras versiones usarán `/api/v2/`, etc. El versionado va en la ruta, no en la cabecera. |
| JSON | Todos los cuerpos de request y response usan `application/json`. Las fechas usan formato ISO 8601 (UTC). |
| Autenticación por API Key | Cabecera HTTP `X-API-Key` en cada request autenticado. No hay sesiones ni cookies en el PoC. |
| Sin estado (stateless) | Cada request contiene toda la información necesaria para ser procesado; el servidor no guarda estado de sesión entre requests. |
| Errores estandarizados | Todas las respuestas de error incluyen código HTTP y cuerpo JSON con campo `error`, `message` y, opcionalmente, `details`. |
| Recursos pesados fuera de la API | Imágenes y vídeos no viajan en el cuerpo JSON; se exponen mediante endpoints de descarga `/file` y se almacenan en el sistema de archivos / S3 compatible, guardándose solo rutas y metadatos en la API. |

Base URL del PoC (solo local): `http://127.0.0.1:8000/api/v1` (acceso únicamente vía túnel SSH, ver sección 5).

---

## 2. Endpoints por dominio

Cada endpoint indica: método, ruta, descripción y autenticación requerida.

### 2.1 Personajes

Biblioteca de personajes principales, secundarios y figurantes con identidad visual estable (ver 1.3 del prompt maestro).

| Método | Endpoint | Descripción | Autenticación |
|--------|----------|-------------|---------------|
| POST | `/api/v1/characters` | Crear un nuevo personaje | Sí (X-API-Key) |
| GET | `/api/v1/characters` | Listar personajes (con filtros opcionales: rol, escenario habitual) | Sí (X-API-Key) |
| GET | `/api/v1/characters/{id}` | Obtener detalles de un personaje | Sí (X-API-Key) |
| PUT | `/api/v1/characters/{id}` | Actualizar metadatos de un personaje | Sí (X-API-Key) |
| DELETE | `/api/v1/characters/{id}` | Eliminar un personaje (solo si no está referenciado por guiones activos) | Sí (X-API-Key) |
| POST | `/api/v1/characters/{id}/reference-image` | Subir imagen de referencia de un personaje | Sí (X-API-Key) |
| GET | `/api/v1/characters/{id}/reference-image` | Obtener imagen de referencia de un personaje | Sí (X-API-Key) |
| GET | `/api/v1/characters/{id}/views` | Listar vistas de referencia (frontal, lateral, trasera, expresiones, poses) | Sí (X-API-Key) |

### 2.2 Escenarios

Localizaciones reconocibles de Oviedo (Plaza de la Catedral, Plaza del Fontán, Campo San Francisco, Calle Gascona, Calle Uría, Plaza Escandalera, Ayuntamiento, Parque de Invierno, Calle Mon, Monte Naranco).

| Método | Endpoint | Descripción | Autenticación |
|--------|----------|-------------|---------------|
| POST | `/api/v1/scenarios` | Crear un nuevo escenario | Sí (X-API-Key) |
| GET | `/api/v1/scenarios` | Listar escenarios | Sí (X-API-Key) |
| GET | `/api/v1/scenarios/{id}` | Obtener detalles de un escenario | Sí (X-API-Key) |
| PUT | `/api/v1/scenarios/{id}` | Actualizar un escenario | Sí (X-API-Key) |
| DELETE | `/api/v1/scenarios/{id}` | Eliminar un escenario (solo si no está en uso) | Sí (X-API-Key) |
| POST | `/api/v1/scenarios/{id}/reference-image` | Subir imagen de referencia de un escenario | Sí (X-API-Key) |
| GET | `/api/v1/scenarios/{id}/reference-image` | Obtener imagen de referencia de un escenario | Sí (X-API-Key) |
| GET | `/api/v1/scenarios/{id}/views` | Listar vistas de referencia por ángulo y perspectiva | Sí (X-API-Key) |

### 2.3 Guiones

Textos narrativos proporcionados por el usuario que el sistema interpreta en escenas y planos.

| Método | Endpoint | Descripción | Autenticación |
|--------|----------|-------------|---------------|
| POST | `/api/v1/scripts` | Crear un nuevo guion narrativo | Sí (X-API-Key) |
| GET | `/api/v1/scripts` | Listar guiones | Sí (X-API-Key) |
| GET | `/api/v1/scripts/{id}` | Obtener detalles de un guion | Sí (X-API-Key) |
| PUT | `/api/v1/scripts/{id}` | Actualizar un guion | Sí (X-API-Key) |
| DELETE | `/api/v1/scripts/{id}` | Eliminar un guion | Sí (X-API-Key) |
| POST | `/api/v1/scripts/{id}/interpret` | Solicitar interpretación IA del guion en escenas y planos (dirección de escena) | Sí (X-API-Key) |
| GET | `/api/v1/scripts/{id}/storyboard` | Obtener storyboard previo para revisión antes de lanzar generaciones | Sí (X-API-Key) |

### 2.4 Escenas

Unidades narrativas dentro de un guion, con escenario y personajes participantes.

| Método | Endpoint | Descripción | Autenticación |
|--------|----------|-------------|---------------|
| POST | `/api/v1/scripts/{script_id}/scenes` | Crear una escena dentro de un guion | Sí (X-API-Key) |
| GET | `/api/v1/scripts/{script_id}/scenes` | Listar escenas de un guion | Sí (X-API-Key) |
| GET | `/api/v1/scenes/{id}` | Obtener detalles de una escena | Sí (X-API-Key) |
| PUT | `/api/v1/scenes/{id}` | Actualizar una escena | Sí (X-API-Key) |
| DELETE | `/api/v1/scenes/{id}` | Eliminar una escena | Sí (X-API-Key) |

### 2.5 Planos

Divisiones cortas de 4–8 segundos que se ensamblan en el corto final. Cada plano tiene estado de control de calidad.

| Método | Endpoint | Descripción | Autenticación |
|--------|----------|-------------|---------------|
| POST | `/api/v1/scenes/{scene_id}/shots` | Crear un plano dentro de una escena | Sí (X-API-Key) |
| GET | `/api/v1/scenes/{scene_id}/shots` | Listar planos de una escena | Sí (X-API-Key) |
| GET | `/api/v1/shots/{id}` | Obtener detalles de un plano | Sí (X-API-Key) |
| PUT | `/api/v1/shots/{id}` | Actualizar un plano | Sí (X-API-Key) |
| DELETE | `/api/v1/shots/{id}` | Eliminar un plano | Sí (X-API-Key) |
| POST | `/api/v1/shots/{id}/generate` | Solicizar generación de vídeo del plano (motor de vídeo) | Sí (X-API-Key) |
| GET | `/api/v1/shots/{id}/status` | Consultar estado de generación de un plano | Sí (X-API-Key) |
| GET | `/api/v1/shots/{id}/result` | Obtener resultado (vídeo) de un plano completado | Sí (X-API-Key) |
| POST | `/api/v1/shots/{id}/validate` | Marcar un plano como validado o rechazado (control de calidad) | Sí (X-API-Key) |
| POST | `/api/v1/shots/{id}/regenerate` | Solicitar regeneración inteligente de un plano rechazado | Sí (X-API-Key) |

### 2.6 Trabajos de generación (colados)

Trabajos asíncromos en la cola de procesamiento (imagen, vídeo, audio, ensamblaje).

| Método | Endpoint | Descripción | Autenticación |
|--------|----------|-------------|---------------|
| GET | `/api/v1/jobs` | Listar trabajos de generación (con filtros de estado y tipo) | Sí (X-API-Key) |
| GET | `/api/v1/jobs/{id}` | Obtener estado y progreso de un trabajo | Sí (X-API-Key) |
| POST | `/api/v1/jobs/{id}/retry` | Reintentar un trabajo fallido | Sí (X-API-Key) |
| DELETE | `/api/v1/jobs/{id}` | Cancelar un trabajo pendiente o en curso | Sí (X-API-Key) |
| GET | `/api/v1/jobs/{id}/logs` | Obtener logs de ejecución de un trabajo | Sí (X-API-Key) |

### 2.7 Voces

Biblioteca de voces permanentes asociadas a personajes (Qwen3-TTS, Kokoro, Piper, alternativas).

| Método | Endpoint | Descripción | Autenticación |
|--------|----------|-------------|---------------|
| POST | `/api/v1/voices` | Crear una voz de personaje | Sí (X-API-Key) |
| GET | `/api/v1/voices` | Listar todas las voces | Sí (X-API-Key) |
| GET | `/api/v1/voices/{id}` | Obtener detalles de una voz | Sí (X-API-Key) |
| PUT | `/api/v1/voices/{id}` | Actualizar una voz | Sí (X-API-Key) |
| DELETE | `/api/v1/voices/{id}` | Eliminar una voz | Sí (X-API-Key) |
| POST | `/api/v1/voices/{id}/generate-audio` | Generar audio a partir de texto con una voz (diálogo, narración) | Sí (X-API-Key) |
| GET | `/api/v1/voices/{id}/samples` | Listar muestras de audio generadas con la voz | Sí (X-API-Key) |

### 2.8 Imágenes generadas

Resultado de generación de imágenes (referencias, vistas, planos base) mediante motores de imagen (Nano Banana, Qwen-Image, FLUX, Z-Image).

| Método | Endpoint | Descripción | Autenticación |
|--------|----------|-------------|---------------|
| GET | `/api/v1/images` | Listar imágenes generadas | Sí (X-API-Key) |
| GET | `/api/v1/images/{id}` | Obtener metadatos de una imagen | Sí (X-API-Key) |
| GET | `/api/v1/images/{id}/file` | Descargar archivo de imagen | Sí (X-API-Key) |
| DELETE | `/api/v1/images/{id}` | Eliminar una imagen generada | Sí (X-API-Key) |

### 2.9 Vídeos generados

Resultado de generación de planos animados mediante motores de vídeo (Wan 2.2, WanGP, futuros).

| Método | Endpoint | Descripción | Autenticación |
|--------|----------|-------------|---------------|
| GET | `/api/v1/videos` | Listar vídeos generados | Sí (X-API-Key) |
| GET | `/api/v1/videos/{id}` | Obtener metadatos de un vídeo | Sí (X-API-Key) |
| GET | `/api/v1/videos/{id}/file` | Descargar archivo de vídeo | Sí (X-API-Key) |
| DELETE | `/api/v1/videos/{id}` | Eliminar un vídeo generado | Sí (X-API-Key) |

### 2.10 Cortos completos (ensamblaje)

Ensamblaje final de planos, audio, música y efectos en un corto de ~90 segundos.

| Método | Endpoint | Descripción | Autenticación |
|--------|----------|-------------|---------------|
| POST | `/api/v1/shorts` | Crear un nuevo corto (ensamblaje de planos) | Sí (X-API-Key) |
| GET | `/api/v1/shorts` | Listar todos los cortos | Sí (X-API-Key) |
| GET | `/api/v1/shorts/{id}` | Obtener detalles de un corto | Sí (X-API-Key) |
| PUT | `/api/v1/shorts/{id}` | Actualizar metadatos de un corto | Sí (X-API-Key) |
| DELETE | `/api/v1/shorts/{id}` | Eliminar un corto | Sí (X-API-Key) |
| POST | `/api/v1/shorts/{id}/assemble` | Solicitar ensamblaje del corto final (postproducción) | Sí (X-API-Key) |
| GET | `/api/v1/shorts/{id}/status` | Consultar estado de ensamblaje del corto | Sí (X-API-Key) |
| GET | `/api/v1/shorts/{id}/file` | Descargar archivo de vídeo final del corto | Sí (X-API-Key) |

---

## 3. Esquemas de datos (JSON)

Todos los esquemas usan `application/json`. Los identificadores son UUID. Las marcas de tiempo usan ISO 8601 en UTC.

### 3.1 Personaje

```json
{
  "id": "uuid",
  "name": "string",
  "role": "main | secondary | extra",
  "description": "string",
  "personality": "string",
  "physical_description": {
    "hair_color": "string",
    "hair_style": "string",
    "eye_color": "string",
    "eye_shape": "string",
    "height": "string",
    "build": "string",
    "facial_features": "string",
    "apparent_age": "string"
  },
  "clothing": {
    "top": "string",
    "bottom": "string",
    "shoes": "string",
    "accessories": ["string"]
  },
  "reference_images": {
    "front": "string",
    "profile": "string",
    "back": "string",
    "expressions": ["string"],
    "poses": ["string"]
  },
  "voice_id": "uuid | null",
  "movement_characteristics": "string",
  "style_notes": "string",
  "generation_config": {
    "model": "string",
    "version": "string",
    "parameters": { }
  },
  "created_at": "datetime",
  "updated_at": "datetime"
}
```

### 3.2 Escenario

```json
{
  "id": "uuid",
  "name": "string",
  "location": "string",
  "description": "string",
  "reference_images": {
    "front": "string",
    "side": "string",
    "wide": "string",
    "angles": ["string"]
  },
  "style": "string",
  "lighting": "string",
  "transitable_areas": ["string"],
  "entry_exit_points": ["string"],
  "urban_furniture": ["string"],
  "generation_config": {
    "model": "string",
    "version": "string",
    "parameters": { }
  },
  "created_at": "datetime",
  "updated_at": "datetime"
}
```

### 3.3 Guion

```json
{
  "id": "uuid",
  "title": "string",
  "description": "string",
  "narrative_text": "string",
  "estimated_duration_seconds": "integer",
  "status": "pending | interpreted | completed",
  "created_at": "datetime",
  "updated_at": "datetime"
}
```

### 3.4 Escena

```json
{
  "id": "uuid",
  "script_id": "uuid",
  "name": "string",
  "description": "string",
  "scenario_id": "uuid",
  "order": "integer",
  "characters": ["uuid"],
  "duration_seconds": "integer",
  "created_at": "datetime"
}
```

### 3.5 Plano

```json
{
  "id": "uuid",
  "scene_id": "uuid",
  "name": "string",
  "description": "string",
  "scenario_id": "uuid",
  "characters": ["uuid"],
  "action": "string",
  "movement": "string",
  "camera": "string",
  "duration_seconds": "integer",
  "dialogue": "string | null",
  "voice_id": "uuid | null",
  "audio": "string | null",
  "visual_references": ["string"],
  "prompt_used": "string | null",
  "model_used": "string | null",
  "version": "string | null",
  "seed": "integer | null",
  "status": "pending | generating | generated | validated | rejected | pending_regeneration",
  "video_path": "string | null",
  "generation_time_seconds": "float | null",
  "error_message": "string | null",
  "created_at": "datetime",
  "updated_at": "datetime"
}
```

### 3.6 Trabajo de generación

```json
{
  "id": "uuid",
  "shot_id": "uuid | null",
  "short_id": "uuid | null",
  "type": "image | video | audio | assemble",
  "status": "pending | processing | completed | failed | cancelled",
  "progress_percent": "integer",
  "prompt": "string | null",
  "model": "string | null",
  "parameters": { },
  "result_path": "string | null",
  "started_at": "datetime | null",
  "completed_at": "datetime | null",
  "gpu_time_seconds": "float | null",
  "estimated_cost": "float | null",
  "error_message": "string | null",
  "created_at": "datetime"
}
```

### 3.7 Voz

```json
{
  "id": "uuid",
  "character_id": "uuid",
  "name": "string",
  "model": "string",
  "voice_settings": { },
  "language": "string",
  "created_at": "datetime",
  "updated_at": "datetime"
}
```

### 3.8 Imagen generada

```json
{
  "id": "uuid",
  "shot_id": "uuid | null",
  "character_id": "uuid | null",
  "scenario_id": "uuid | null",
  "model": "string",
  "version": "string",
  "prompt": "string",
  "parameters": { },
  "reference_image": "string | null",
  "file_path": "string",
  "generation_time_seconds": "float | null",
  "created_at": "datetime"
}
```

### 3.9 Vídeo generado

```json
{
  "id": "uuid",
  "shot_id": "uuid",
  "model": "string",
  "version": "string",
  "prompt": "string",
  "parameters": { },
  "reference_images": ["string"],
  "duration_seconds": "float",
  "file_path": "string",
  "generation_time_seconds": "float | null",
  "gpu_provider": "string | null",
  "created_at": "datetime"
}
```

### 3.10 Corto completo

```json
{
  "id": "uuid",
  "title": "string",
  "description": "string",
  "script_id": "uuid",
  "total_duration_seconds": "integer",
  "status": "planning | generating | assembling | completed | failed",
  "shots": ["uuid"],
  "audio_tracks": ["uuid"],
  "video_path": "string | null",
  "created_at": "datetime",
  "updated_at": "datetime"
}
```

---

## 4. Códigos de estado HTTP

| Código | Significado | Uso en esta API |
|--------|-------------|-----------------|
| 200 | OK | Solicitud GET/PUT exitosa |
| 201 | Created | Recurso creado correctamente (POST) |
| 204 | No Content | Recurso eliminado correctamente (DELETE) |
| 400 | Bad Request | Solicitud mal formada o parámetros inválidos |
| 401 | Unauthorized | Cabecera `X-API-Key` faltante o inválida |
| 403 | Forbidden | La clave es válida pero no tiene permisos sobre el recurso |
| 404 | Not Found | Recurso no encontrado |
| 409 | Conflict | Conflicto de estado (ej. recurso duplicado o guion ya interpretado) |
| 422 | Unprocessable Entity | Error de validación de datos del cuerpo de request |
| 429 | Too Many Requests | Límite de peticiones excedido (rate limiting) |
| 500 | Internal Server Error | Error interno del servidor |
| 503 | Service Unavailable | Motor de IA, GPU o servicio de almacenamiento no disponible |

Formato de error estandarizado:

```json
{
  "error": "string",
  "message": "string",
  "details": { } | null
}
```

---

## 5. Seguridad y autenticación

| Elemento | Descripción |
|----------|-------------|
| Autenticación | Cabecera HTTP `X-API-Key` con la clave API del usuario en cada request que lo requiera. |
| Autorización | En el PoC, cualquier clave válida accede a todos los recursos. En producción se añadirá RBAC (roles y permisos). |
| Sin estado | No se usan sesiones ni cookies; cada request es independiente. |
| Rate limiting | Máximo 100 peticiones por minuto por API Key (ajustable por entorno). |
| CORS | Deshabilitado en el PoC; acceso solo local vía túnel SSH (`127.0.0.1`). En producción, orígenes explícitos y credenciales controladas. |
| Validación de entrada | Todos los cuerpos de request se validan antes de procesar (esquemas de la sección 3). |
| Sanitización | Nombres de archivo y rutas sanitizados para prevenir path traversal. |
| Secretos | Las API Keys se almacenan en variables de entorno o ficheros `.env` con permisos `600`; nunca se comitean en Git. |
| Almacenamiento de activos | Rutas y metadatos en la API; los archivos pesados (imágenes, vídeos) residen en sistema de archivos local o almacenamiento compatible con S3, sin exponerse directamente en cuerpos JSON. |
| Auditoría | Registro de actividad de generación y consumo de GPU para control de costes. |

---

## 6. RESTRICCIONES Y GUARDRAILS (tabla SÍ/NO)

| # | Restricción | Verificación | SÍ / NO |
|---|-------------|--------------|---------|
| R1 | Todo en `127.0.0.1` en el PoC. | API accesible solo vía túnel SSH. | [ ] |
| R2 | No exponer puertos a internet. | UFW denegando todo excepto SSH. | [ ] |
| R3 | No hardcodear secretos. | API keys en `.env` con permisos `600`. | [ ] |
| R4 | No escribir código de producto. | Solo definición de endpoints y esquemas en este documento. | [ ] |
| R5 | No inventar puertos/credenciales fuera de `/home/ubuntu/vps-config/`. | Puerto según `HOWTO-VPS-CONFIG.md`; n8n en 5678 si se usa para webhooks. | [ ] |
| R6 | Proyecto micro: sin Taiga como fuente de verdad. | Gestión de tareas en `TODO.md` local. | [ ] |
| R7 | Cada endpoint tiene método HTTP, ruta, descripción y autenticación definidos. | Verificado en sección 2. | [ ] |
| R8 | Cada esquema de datos tiene campos, tipos y restricciones definidos. | Verificado en sección 3. | [ ] |
| R9 | Códigos de estado HTTP documentados para cada operación. | Verificado en sección 4. | [ ] |
| R10 | Seguridad y autenticación definidas (API Key, rate limiting, CORS, validación). | Verificado en sección 5. | [ ] |
| R11 | Independencia del proveedor de GPU. | La API no acopla la aplicación a WanGP ni a ningún proveedor concreto (adaptadores de modelo). | [ ] |
| R12 | Planos cortos de 4–8 segundos, corto de ~90 segundos. | Reflejado en los esquemas de Plano y Corto. | [ ] |

---

## 7. PRÓXIMO SUBAGENTE RECOMENDADO

**Se recomienda lanzar el subagente de arquitectura de software (Fase 5) como siguiente.**

Justificación: Con el contrato de API y el modelo de datos definidos (secciones 2 y 3), el siguiente paso lógico es diseñar la arquitectura de oficina / motor Open Source: cómo se conectan los componentes, cómo se integra WanGP sin acoplamiento, cómo se gestiona el almacenamiento persistente de modelos y activos, y cómo se separa la aplicación del motor de generación e infraestructura GPU.

---

**Fin del documento. No se ha escrito código.**
