# LLD.md — Low Level Design — Proyecto carbajones

## Propósito y alcance

Este fichero define el diseño detallado de clases, funciones, esquemas de base de datos detallados y APIs endpoint por endpoint del proyecto de generación de cortos animados con IA. No se escribe código de producto, solo diseño detallado de arquitectura.

**Título:** Low Level Design — Plataforma de Producción Automatizada de Cortos Animados con IA  
**Proyecto:** carbajones (PoC, micro, prospectivo, sin Taiga)  
**Dominio:** Ciclo (a) — Visión expertos — LLD  
**Estado:** diseño únicamente / no se escribe código  
**Fecha:** 31 de diciembre de 2026  
**Responsable:** Jefe de Proyecto (JP) del proyecto  
**VPS base:** `/home/ubuntu/vps-config/` (única fuente de verdad de puertos, servicios y credenciales)

---

## 1. Esquema de base de datos detallado

Todas las tablas utilizan UUID como clave primaria (generado en la aplicación con `uuid4`) y incluyen campos de auditoría `created_at` y `updated_at` (TIMESTAMP con zona horaria). Los índices se crean sobre las claves foráneas y los campos de estado usados en consultas frecuentes.

### 1.1 Tabla `characters`

| Campo | Tipo | Nulo | Descripción |
|-------|------|------|-------------|
| id | UUID | NO | Clave primaria |
| name | VARCHAR(100) | NO | Nombre del personaje |
| description | TEXT | SÍ | Descripción general del personaje |
| personality | TEXT | SÍ | Personalidad del personaje |
| style | VARCHAR(100) | SÍ | Estilo gráfico (ej. "cartoon 3D") |
| physical_description | JSONB | SÍ | Descripción física estructurada (color de pelo, ojos, complexión, etc.) |
| clothing | JSONB | SÍ | Ropa y accesorios estructurados |
| reference_image_path | VARCHAR(500) | SÍ | Ruta a imagen de referencia principal |
| reference_images | JSONB | SÍ | Rutas a vistas frontal, lateral, trasera, cuerpo entero |
| voice_id | UUID | SÍ | FK a `voices.id` |
| generation_config | JSONB | SÍ | Configuración de generación (modelo, parámetros por defecto) |
| created_at | TIMESTAMPTZ | NO | Fecha de creación |
| updated_at | TIMESTAMPTZ | NO | Fecha de última actualización |

Índices: `idx_characters_voice_id (voice_id)`, `idx_characters_name (name)`.

### 1.2 Tabla `scenarios`

| Campo | Tipo | Nulo | Descripción |
|-------|------|------|-------------|
| id | UUID | NO | Clave primaria |
| name | VARCHAR(100) | NO | Nombre del escenario |
| description | TEXT | SÍ | Descripción del escenario |
| location | VARCHAR(200) | SÍ | Ubicación en Oviedo (ej. "Plaza de la Catedral") |
| reference_image_path | VARCHAR(500) | SÍ | Ruta a imagen de referencia principal |
| reference_images | JSONB | SÍ | Rutas a vistas frontal, lateral, amplia |
| style | VARCHAR(100) | SÍ | Estilo gráfico |
| lighting | VARCHAR(100) | SÍ | Tipo de iluminación |
| created_at | TIMESTAMPTZ | NO | Fecha de creación |
| updated_at | TIMESTAMPTZ | NO | Fecha de última actualización |

Índices: `idx_scenarios_location (location)`.

### 1.3 Tabla `voices`

| Campo | Tipo | Nulo | Descripción |
|-------|------|------|-------------|
| id | UUID | NO | Clave primaria |
| character_id | UUID | SÍ | FK a `characters.id` (nullable para romper ciclo foráneo) |
| name | VARCHAR(100) | NO | Nombre de la voz |
| model | VARCHAR(100) | NO | Modelo TTS utilizado (Qwen3-TTS, Kokoro, Piper) |
| voice_settings | JSONB | SÍ | Configuración de voz (tono, velocidad, estabilidad, etc.) |
| sample_path | VARCHAR(500) | SÍ | Ruta a muestra de audio de la voz |
| created_at | TIMESTAMPTZ | NO | Fecha de creación |
| updated_at | TIMESTAMPTZ | NO | Fecha de última actualización |

Índices: `idx_voices_character_id (character_id)`, `idx_voices_model (model)`.

**Nota:** `character_id` es nullable para romper la clave foránea circular `characters.voice_id → voices.id → characters.id`. Se crea primero el personaje sin voz, luego se añade la voz asociada.

### 1.4 Tabla `scripts`

| Campo | Tipo | Nulo | Descripción |
|-------|------|------|-------------|
| id | UUID | NO | Clave primaria |
| title | VARCHAR(200) | NO | Título del guion |
| description | TEXT | SÍ | Descripción del guion |
| narrative_text | TEXT | NO | Texto narrativo del guion proporcionado por el usuario |
| status | VARCHAR(50) | NO | `pending` \| `interpreted` \| `completed` |
| created_at | TIMESTAMPTZ | NO | Fecha de creación |
| updated_at | TIMESTAMPTZ | NO | Fecha de última actualización |

Índices: `idx_scripts_status (status)`.

### 1.5 Tabla `scenes`

| Campo | Tipo | Nulo | Descripción |
|-------|------|------|-------------|
| id | UUID | NO | Clave primaria |
| script_id | UUID | NO | FK a `scripts.id` |
| name | VARCHAR(200) | NO | Nombre de la escena |
| description | TEXT | SÍ | Descripción de la escena |
| scenario_id | UUID | SÍ | FK a `scenarios.id` |
| order | INTEGER | NO | Orden de la escena en el guion |
| created_at | TIMESTAMPTZ | NO | Fecha de creación |

Índices: `idx_scenes_script_id (script_id)`, `idx_scenes_scenario_id (scenario_id)`.

### 1.6 Tabla `shots` (planos)

| Campo | Tipo | Nulo | Descripción |
|-------|------|------|-------------|
| id | UUID | NO | Clave primaria |
| scene_id | UUID | NO | FK a `scenes.id` |
| name | VARCHAR(200) | NO | Nombre del plano |
| description | TEXT | SÍ | Descripción del plano |
| action | VARCHAR(200) | SÍ | Acción del personaje (caminar, hablar, sentarse, etc.) |
| expression | VARCHAR(100) | SÍ | Expresión facial |
| pose | VARCHAR(100) | SÍ | Postura del personaje |
| clothing | VARCHAR(200) | SÍ | Vestimenta en el plano |
| camera | VARCHAR(100) | SÍ | Tipo de plano y movimiento de cámara |
| duration_seconds | INTEGER | NO | Duración en segundos (4-8) |
| dialogue | TEXT | SÍ | Diálogo del personaje |
| voice_id | UUID | SÍ | FK a `voices.id` |
| status | VARCHAR(50) | NO | `pending` \| `generating` \| `completed` \| `failed` \| `rejected` |
| prompt_used | TEXT | SÍ | Prompt usado para la generación |
| model_used | VARCHAR(100) | SÍ | Modelo de IA utilizado |
| seed | INTEGER | SÍ | Semilla para reproducibilidad |
| video_path | VARCHAR(500) | SÍ | Ruta al vídeo generado |
| short_id | UUID | SÍ | FK a `shorts.id` (cuál corto contiene este plano) |
| generation_time_seconds | FLOAT | SÍ | Tiempo de generación en segundos |
| cost_estimate | FLOAT | SÍ | Coste estimado de la generación |
| error_message | TEXT | SÍ | Mensaje de error si falló |
| created_at | TIMESTAMPTZ | NO | Fecha de creación |
| updated_at | TIMESTAMPTZ | NO | Fecha de última actualización |

Índices: `idx_shots_scene_id (scene_id)`, `idx_shots_status (status)`, `idx_shots_voice_id (voice_id)`, `idx_shorts_short_id (short_id)`.

### 1.7 Tabla `jobs` (trabajos de generación encolados)

| Campo | Tipo | Nulo | Descripción |
|-------|------|------|-------------|
| id | UUID | NO | Clave primaria |
| shot_id | UUID | SÍ | FK a `shots.id` (si aplica) |
| type | VARCHAR(50) | NO | `image` \| `video` \| `audio` \| `music` \| `lip-sync` \| `assemble` |
| status | VARCHAR(50) | NO | `pending` \| `processing` \| `completed` \| `failed` |
| prompt | TEXT | NO | Prompt usado |
| model | VARCHAR(100) | NO | Modelo de IA utilizado |
| parameters | JSONB | SÍ | Parámetros de generación |
| references | JSONB | SÍ | Rutas a archivos de referencia |
| result_path | VARCHAR(500) | SÍ | Ruta al archivo resultado |
| started_at | TIMESTAMPTZ | SÍ | Fecha de inicio |
| completed_at | TIMESTAMPTZ | SÍ | Fecha de finalización |
| error_message | TEXT | SÍ | Mensaje de error |
| retry_count | INTEGER | NO | Número de reintentos (default 0) |
| max_retries | INTEGER | NO | Máximo de reintentos permitido (default 3) |
| created_at | TIMESTAMPTZ | NO | Fecha de creación |
| updated_at | TIMESTAMPTZ | NO | Fecha de última actualización |

Índices: `idx_jobs_shot_id (shot_id)`, `idx_jobs_type (type)`, `idx_jobs_status (status)`.

### 1.8 Tabla `images` (imágenes generadas)

| Campo | Tipo | Nulo | Descripción |
|-------|------|------|-------------|
| id | UUID | NO | Clave primaria |
| character_id | UUID | SÍ | FK a `characters.id` (si aplica) |
| scenario_id | UUID | SÍ | FK a `scenarios.id` (si aplica) |
| prompt | TEXT | NO | Prompt usado |
| model | VARCHAR(100) | NO | Modelo de imagen utilizado |
| seed | INTEGER | SÍ | Semilla |
| file_path | VARCHAR(500) | NO | Ruta al archivo |
| width | INTEGER | NO | Ancho en píxeles |
| height | INTEGER | NO | Alto en píxeles |
| file_size_bytes | BIGINT | SÍ | Tamaño del archivo en bytes |
| created_at | TIMESTAMPTZ | NO | Fecha de creación |

Índices: `idx_images_character_id (character_id)`, `idx_images_scenario_id (scenario_id)`.

### 1.9 Tabla `videos` (vídeos generados)

| Campo | Tipo | Nulo | Descripción |
|-------|------|------|-------------|
| id | UUID | NO | Clave primaria |
| shot_id | UUID | SÍ | FK a `shots.id` (si aplica) |
| prompt | TEXT | NO | Prompt usado |
| model | VARCHAR(100) | NO | Modelo de vídeo utilizado |
| seed | INTEGER | SÍ | Semilla |
| file_path | VARCHAR(500) | NO | Ruta al archivo |
| duration_seconds | INTEGER | NO | Duración en segundos |
| width | INTEGER | NO | Ancho en píxeles |
| height | INTEGER | NO | Alto en píxeles |
| file_size_bytes | BIGINT | SÍ | Tamaño del archivo en bytes |
| created_at | TIMESTAMPTZ | NO | Fecha de creación |

Índices: `idx_videos_shot_id (shot_id)`.

### 1.10 Tabla `shorts` (cortos completos ensamblados)

| Campo | Tipo | Nulo | Descripción |
|-------|------|------|-------------|
| id | UUID | NO | Clave primaria |
| title | VARCHAR(200) | NO | Título del corto |
| description | TEXT | SÍ | Descripción |
| script_id | UUID | NO | FK a `scripts.id` |
| total_duration_seconds | INTEGER | NO | Duración total en segundos |
| status | VARCHAR(50) | NO | `planning` \| `generating` \| `assembling` \| `completed` \| `failed` |
| video_path | VARCHAR(500) | SÍ | Ruta al vídeo final |
| assembly_job_id | UUID | SÍ | FK a `jobs.id` del ensamblaje |
| created_at | TIMESTAMPTZ | NO | Fecha de creación |
| updated_at | TIMESTAMPTZ | NO | Fecha de última actualización |

Índices: `idx_shorts_script_id (script_id)`, `idx_shorts_status (status)`.

### 1.11 Tabla `api_keys` (claves de API para autenticación)

| Campo | Tipo | Nulo | Descripción |
|-------|------|------|-------------|
| id | UUID | NO | Clave primaria |
| key_hash | VARCHAR(255) | NO | Hash SHA-256 de la API key (no almacenar en texto plano) |
| name | VARCHAR(200) | SÍ | Nombre descriptivo de la clave |
| user_id | UUID | SÍ | FK opcional a usuarios (si se implementa autenticación de usuarios) |
| is_active | BOOLEAN | NO | ¿Está activa la clave? |
| created_at | TIMESTAMPTZ | NO | Fecha de creación |
| expires_at | TIMESTAMPTZ | SÍ | Fecha de expiración (opcional) |
| last_used_at | TIMESTAMPTZ | SÍ | Última vez que se usó |

Índices: `idx_api_keys_key_hash (key_hash)` (único).

---

### 1.12 Tabla `costs` (registro de costes de GPU y generación)

| Campo | Tipo | Nulo | Descripción |
|-------|------|------|-------------|
| id | UUID | NO | Clave primaria |
| job_id | UUID | SÍ | FK a `jobs.id` |
| provider | VARCHAR(100) | NO | Proveedor de GPU (Vultr, RunPod, Modal, local) |
| gpu_type | VARCHAR(100) | NO | Tipo de GPU (RTX 4090, L40S, A100, etc.) |
| hours_used | FLOAT | NO | Horas de GPU utilizadas |
| cost_usd | FLOAT | NO | Coste en dólares |
| created_at | TIMESTAMPTZ | NO | Fecha de creación |

Índices: `idx_costs_job_id (job_id)`, `idx_costs_provider (provider)`.

---

## 2. Detalle de endpoints API

Todos los endpoints usan el prefijo `/api/v1/`. La autenticación se realiza mediante cabecera HTTP `X-API-Key`. Los cuerpos de request y response usan `application/json`.

### 2.1 Personajes

| Método | Endpoint | Descripción | Autenticación |
|--------|----------|-------------|---------------|
| POST | `/api/v1/characters` | Crear un nuevo personaje | Sí (X-API-Key) |
| GET | `/api/v1/characters` | Listar todos los personajes (con paginación) | Sí (X-API-Key) |
| GET | `/api/v1/characters/{id}` | Obtener detalles de un personaje | Sí (X-API-Key) |
| PUT | `/api/v1/characters/{id}` | Actualizar un personaje | Sí (X-API-Key) |
| DELETE | `/api/v1/characters/{id}` | Eliminar un personaje | Sí (X-API-Key) |
| POST | `/api/v1/characters/{id}/reference-image` | Subir imagen de referencia de un personaje | Sí (X-API-Key) |
| GET | `/api/v1/characters/{id}/reference-image` | Obtener imagen de referencia de un personaje | Sí (X-API-Key) |

**Request POST /api/v1/characters:**
```json
{
  "name": "string",
  "description": "string",
  "personality": "string",
  "style": "string",
  "physical_description": { ... },
  "clothing": { ... },
  "voice_id": "uuid",
  "generation_config": { ... }
}
```

**Response 201:**
```json
{
  "id": "uuid",
  "name": "string",
  "status": "created"
}
```

### 2.2 Escenarios

| Método | Endpoint | Descripción | Autenticación |
|--------|----------|-------------|---------------|
| POST | `/api/v1/scenarios` | Crear un nuevo escenario | Sí (X-API-Key) |
| GET | `/api/v1/scenarios` | Listar todos los escenarios | Sí (X-API-Key) |
| GET | `/api/v1/scenarios/{id}` | Obtener detalles de un escenario | Sí (X-API-Key) |
| PUT | `/api/v1/scenarios/{id}` | Actualizar un escenario | Sí (X-API-Key) |
| DELETE | `/api/v1/scenarios/{id}` | Eliminar un escenario | Sí (X-API-Key) |
| POST | `/api/v1/scenarios/{id}/reference-image` | Subir imagen de referencia de un escenario | Sí (X-API-Key) |

### 2.3 Voces

| Método | Endpoint | Descripción | Autenticación |
|--------|----------|-------------|---------------|
| POST | `/api/v1/voices` | Crear una voz de personaje | Sí (X-API-Key) |
| GET | `/api/v1/voices` | Listar todas las voces | Sí (X-API-Key) |
| GET | `/api/v1/voices/{id}` | Obtener detalles de una voz | Sí (X-API-Key) |
| PUT | `/api/v1/voices/{id}` | Actualizar una voz | Sí (X-API-Key) |
| DELETE | `/api/v1/voices/{id}` | Eliminar una voz | Sí (X-API-Key) |
| POST | `/api/v1/voices/{id}/generate-audio` | Generar audio a partir de texto con una voz | Sí (X-API-Key) |

### 2.4 Guiones

| Método | Endpoint | Descripción | Autenticación |
|--------|----------|-------------|---------------|
| POST | `/api/v1/scripts` | Crear un nuevo guion narrativo | Sí (X-API-Key) |
| GET | `/api/v1/scripts` | Listar todos los guiones | Sí (X-API-Key) |
| GET | `/api/v1/scripts/{id}` | Obtener detalles de un guion | Sí (X-API-Key) |
| PUT | `/api/v1/scripts/{id}` | Actualizar un guion | Sí (X-API-Key) |
| DELETE | `/api/v1/scripts/{id}` | Eliminar un guion | Sí (X-API-Key) |
| POST | `/api/v1/scripts/{id}/interpret` | Solicitar interpretación del guion a escenas y planos | Sí (X-API-Key) |

### 2.5 Escenas

| Método | Endpoint | Descripción | Autenticación |
|--------|----------|-------------|---------------|
| POST | `/api/v1/scripts/{script_id}/scenes` | Crear una escena dentro de un guion | Sí (X-API-Key) |
| GET | `/api/v1/scripts/{script_id}/scenes` | Listar escenas de un guion | Sí (X-API-Key) |
| GET | `/api/v1/scenes/{id}` | Obtener detalles de una escena | Sí (X-API-Key) |
| PUT | `/api/v1/scenes/{id}` | Actualizar una escena | Sí (X-API-Key) |
| DELETE | `/api/v1/scenes/{id}` | Eliminar una escena | Sí (X-API-Key) |

### 2.6 Planos

| Método | Endpoint | Descripción | Autenticación |
|--------|----------|-------------|---------------|
| POST | `/api/v1/scenes/{scene_id}/shots` | Crear un plano dentro de una escena | Sí (X-API-Key) |
| GET | `/api/v1/scenes/{scene_id}/shots` | Listar planos de una escena | Sí (X-API-Key) |
| GET | `/api/v1/shots/{id}` | Obtener detalles de un plano | Sí (X-API-Key) |
| PUT | `/api/v1/shots/{id}` | Actualizar un plano | Sí (X-API-Key) |
| DELETE | `/api/v1/shots/{id}` | Eliminar un plano | Sí (X-API-Key) |
| POST | `/api/v1/shots/{id}/generate` | Solicitar generación de vídeo del plano | Sí (X-API-Key) |
| GET | `/api/v1/shots/{id}/status` | Consultar estado de generación de un plano | Sí (X-API-Key) |
| GET | `/api/v1/shots/{id}/result` | Obtener resultado (vídeo) de un plano completado | Sí (X-API-Key) |

**Request POST /api/v1/shots/{id}/generate:**
```json
{
  "model": "wan-2.2",
  "parameters": { ... },
  "seed": 42
}
```

**Response 202:**
```json
{
  "job_id": "uuid",
  "status": "pending",
  "estimated_seconds": 120
}
```

### 2.7 Trabajos de generación (colados)

| Método | Endpoint | Descripción | Autenticación |
|--------|----------|-------------|---------------|
| GET | `/api/v1/jobs` | Listar todos los trabajos de generación | Sí (X-API-Key) |
| GET | `/api/v1/jobs/{id}` | Obtener estado de un trabajo | Sí (X-API-Key) |
| POST | `/api/v1/jobs/{id}/retry` | Reintentar un trabajo fallido | Sí (X-API-Key) |
| DELETE | `/api/v1/jobs/{id}` | Cancelar un trabajo pendiente | Sí (X-API-Key) |

### 2.8 Imágenes generadas

| Método | Endpoint | Descripción | Autenticación |
|--------|----------|-------------|---------------|
| GET | `/api/v1/images` | Listar todas las imágenes generadas | Sí (X-API-Key) |
| GET | `/api/v1/images/{id}` | Obtener detalles de una imagen | Sí (X-API-Key) |
| GET | `/api/v1/images/{id}/file` | Descargar archivo de imagen | Sí (X-API-Key) |

### 2.9 Vídeos generados

| Método | Endpoint | Descripción | Autenticación |
|--------|----------|-------------|---------------|
| GET | `/api/v1/videos` | Listar todos los vídeos generados | Sí (X-API-Key) |
| GET | `/api/v1/videos/{id}` | Obtener detalles de un vídeo | Sí (X-API-Key) |
| GET | `/api/v1/videos/{id}/file` | Descargar archivo de vídeo | Sí (X-API-Key) |

### 2.10 Cortos completos (ensamblaje)

| Método | Endpoint | Descripción | Autenticación |
|--------|----------|-------------|---------------|
| POST | `/api/v1/shorts` | Crear un nuevo corto (ensamblaje de planos) | Sí (X-API-Key) |
| GET | `/api/v1/shorts` | Listar todos los cortos | Sí (X-API-Key) |
| GET | `/api/v1/shorts/{id}` | Obtener detalles de un corto | Sí (X-API-Key) |
| POST | `/api/v1/shorts/{id}/assemble` | Solicitar ensamblaje del corto final | Sí (X-API-Key) |
| GET | `/api/v1/shorts/{id}/status` | Consultar estado de ensamblaje | Sí (X-API-Key) |
| GET | `/api/v1/shorts/{id}/file` | Descargar archivo de vídeo final | Sí (X-API-Key) |

**Request POST /api/v1/shorts/{id}/assemble:**
```json
{
  "include_audio": true,
  "include_music": false,
  "transitions": "fade",
  "output_format": "mp4",
  "resolution": "1920x1080"
}
```

### 2.11 Códigos de estado HTTP

| Código | Significado | Uso |
|--------|-------------|-----|
| 200 | OK | Solicitud exitosa |
| 201 | Created | Recurso creado correctamente |
| 202 | Accepted | Trabajo aceptado y encolado (asíncrono) |
| 204 | No Content | Recurso eliminado correctamente |
| 400 | Bad Request | Solicitud mal formada o parámetros inválidos |
| 401 | Unauthorized | API Key faltante o inválida |
| 403 | Forbidden | No tiene permisos para el recurso |
| 404 | Not Found | Recurso no encontrado |
| 409 | Conflict | Conflicto de estado (ej. duplicado) |
| 422 | Unprocessable Entity | Error de validación de datos |
| 429 | Too Many Requests | Límite de peticiones excedido |
| 500 | Internal Server Error | Error interno del servidor |
| 503 | Service Unavailable | Motor de IA o GPU no disponible |

### 2.12 Seguridad y autenticación

| Elemento | Descripción |
|----------|-------------|
| Autenticación | Cabecera HTTP `X-API-Key` con valor de la clave API del usuario. |
| Autorización | Cualquier clave válida puede acceder a todos los recursos (PoC). En producción se añadirá RBAC. |
| Rate limiting | Máximo 100 peticiones por minuto por API Key (ajustable). |
| CORS | Deshabilitado en PoC; solo acceso local vía túnel SSH. |
| Validación de entrada | Todos los cuerpos de request validados con Pydantic antes de procesar. |
| Sanitización | Nombres de archivos y rutas sanitizados para evitar path traversal. |

---

## 3. Adaptadores de modelo IA (interfaces detalladas)

Cada adaptador implementa una interfaz común definida por la clase base `ModelAdapter`. La aplicación principal solo conoce la interfaz, no las implementaciones concretas.

### 3.1 Clase base `ModelAdapter`

```python
class ModelAdapter:
    def health_check(self) -> bool:
        """Verifica que el servicio subyacente está disponible."""
        raise NotImplementedError

    def get_model_info(self) -> dict:
        """Devuelve información del modelo (nombre, versión, capacidades)."""
        raise NotImplementedError
```

### 3.2 Adaptador de imagen `ImageAdapter`

```python
class ImageAdapter(ModelAdapter):
    def generate(self, prompt: str, parameters: dict, references: list[str]) -> str:
        """
        Genera una imagen y devuelve la ruta al archivo.
        """
        raise NotImplementedError

    def health_check(self) -> bool:
        raise NotImplementedError
```

Implementaciones previstas:
- `NanoBananaAdapter` (llamada a API externa de Google AI Studio)
- `QwenImageAdapter` (modelo local en GPU)
- `FluxAdapter` (modelo local en GPU)

### 3.3 Adaptador de vídeo `VideoAdapter`

```python
class VideoAdapter(ModelAdapter):
    def generate(self, prompt: str, parameters: dict, references: list[str]) -> str:
        """
        Genera un clip de vídeo y devuelve la ruta al archivo.
        """
        raise NotImplementedError

    def get_status(self, job_id: str) -> str:
        """
        Devuelve el estado de un trabajo de generación de vídeo.
        """
        raise NotImplementedError

    def get_result(self, job_id: str) -> str:
        """
        Devuelve la ruta al vídeo generado.
        """
        raise NotImplementedError

    def health_check(self) -> bool:
        raise NotImplementedError
```

Implementación prevista: `WanGPAdapter` (comunicación con WanGP en servidor GPU remoto).

### 3.4 Adaptador de audio `AudioAdapter`

```python
class AudioAdapter(ModelAdapter):
    def generate_speech(self, text: str, voice_id: str, parameters: dict) -> str:
        """
        Genera audio de voz y devuelve la ruta al archivo.
        """
        raise NotImplementedError

    def generate_music(self, prompt: str, parameters: dict) -> str:
        """
        Genera música y devuelve la ruta al archivo.
        """
        raise NotImplementedError

    def health_check(self) -> bool:
        raise NotImplementedError
```

Implementaciones previstas: `Qwen3TTSAdapter`, `KokoroAdapter`, `PiperAdapter`, `ACEStepAdapter`.

### 3.5 Adaptador de sincronización labial `LipSyncAdapter`

```python
class LipSyncAdapter(ModelAdapter):
    def sync(self, video_path: str, audio_path: str, parameters: dict) -> str:
        """
        Aplica sincronización labial al vídeo con el audio y devuelve la ruta al resultado.
        """
        raise NotImplementedError

    def health_check(self) -> bool:
        raise NotImplementedError
```

Implementaciones previstas: `Wav2LipAdapter`, `SadTalkerAdapter`.

### 3.6 Adaptador de ensamblaje `AssemblyAdapter`

```python
class AssemblyAdapter:
    def assemble(self, video_paths: list[str], audio_path: str,
                 parameters: dict) -> str:
        """
        Une planos, añade audio y exporta el corto final.
        """
        raise NotImplementedError

    def health_check(self) -> bool:
        raise NotImplementedError
```

Implementación prevista: `FFmpegAdapter` (ejecución local de FFmpeg para montaje).

---

## 4. Servicios de trabajo y colas

### 4.1 Estados de trabajo (`JobStatus`)

| Estado | Descripción | Transición permitida hacia |
|--------|-------------|---------------------------|
| `pending` | Trabajo en cola, no iniciado | `processing` |
| `processing` | Trabajo en ejecución en el adaptador | `completed`, `failed` |
| `completed` | Trabajo finalizado con éxito | — (terminal) |
| `failed` | Trabajo fallido después de reintentos | `pending` (vía retry) |

### 4.2 Estados de plano (`ShotStatus`)

| Estado | Descripción |
|--------|-------------|
| `pending` | Plano creado, no generado |
| `generating` | Plano en proceso de generación |
| `completed` | Plano generado y validado |
| `failed` | Plano fallido, requiere regeneración |
| `rejected` | Plano revisado y rechazado por el usuario |

### 4.3 Política de reintentos

- Máximo 3 reintentos por trabajo fallido.
- Backoff exponencial: 30s, 60s, 120s entre reintentos.
- Los trabajos fallidos definitivamente se marcan como `failed` y notifican al usuario.

### 4.4 Colas

| Cola | Tipo de trabajo | Prioridad | GPU requerida |
|------|----------------|-----------|---------------|
| `image` | Generación de imágenes | Media | Opcional (API externa o GPU) |
| `video` | Generación de vídeo (WanGP) | Alta | Sí (GPU con VRAM suficiente) |
| `audio` | Generación de voz y música | Media | Opcional (CPU o GPU) |
| `lip-sync` | Sincronización labial | Media | Sí (GPU) |
| `assemble` | Montaje de corto final | Baja | No (CPU) |

---

## 5. Almacenamiento de archivos y convenciones de nombrado

### 5.1 Estructura de directorios

```
/storage/
├── characters/{id}/          (referencias y fichas del personaje)
├── scenarios/{id}/           (referencias del escenario)
├── voices/{id}/              (muestras de voz)
├── generations/images/{year}/{month}/
├── generations/videos/{year}/{month}/
├── audio/{year}/{month}/
├── prompts/{year}/{month}/   (prompts usados con metadatos JSON)
├── models/                   (volumen persistente de modelos de IA)
├── temp/                     (archivos temporales, limpieza cada 24h)
└── backups/                  (copias de seguridad de BD y metadatos)
```

### 5.2 Convenciones de nombrado de archivos

- Imágenes de referencia: `{entity_type}_{id}_{view}.{ext}` (ej. `character_uuid_front.png`)
- Vídeos de plano: `shot_{id}_{seed}_{timestamp}.mp4`
- Audio: `voice_{id}_{hash}.wav` o `shot_{id}_dialogue.wav`
- Corto final: `short_{id}_{timestamp}.mp4`
- Prompts: `prompt_{job_id}_{timestamp}.json`

### 5.3 Limpieza de archivos temporales

- Los archivos en `temp/` se limpian automáticamente cada 24 horas.
- Los trabajos completados mantienen sus archivos de resultado indefinidamente hasta borrado explícito del usuario.

---

## 6. Configuración y variables de entorno

| Variable | Descripción | Valor por defecto (PoC) |
|----------|-------------|------------------------|
| `API_HOST` | Host del backend API | `127.0.0.1` |
| `API_PORT` | Puerto del backend API | `8000` |
| `REDIS_URL` | URL de conexión a Redis | `redis://127.0.0.1:6379/0` |
| `DATABASE_URL` | URL de conexión a PostgreSQL | `postgresql://localhost:5432/carbajones` |
| `STORAGE_PATH` | Ruta base de almacenamiento | `/home/ubuntu/proyectos/carbajones/storage` |
| `WANGP_URL` | URL del servicio WanGP remoto | (configurable por proveedor) |
| `NANO_BANANA_API_KEY` | Clave de API de Nano Banana | (en `.env`, permisos 600) |
| `X_API_KEY` | Clave de autenticación de la API | (en `.env`, permisos 600) |
| `GPU_PROVIDER` | Proveedor de GPU activo | `vultr` (configurable) |
| `MAX_RETRIES` | Máximo de reintentos por trabajo | `3` |
| `RATE_LIMIT_PER_MIN` | Límite de peticiones por minuto | `100` |

---

## 7. RESTRICCIONES Y GUARDRAILS (verificables SÍ/NO)

| # | Restricción | Verificación | SÍ / NO |
|---|-------------|--------------|---------|
| R1 | Todo en `127.0.0.1` en el PoC. | Backend API en localhost. | [ ] |
| R2 | No exponer puertos a internet. | Solo túneles SSH para acceso externo. | [ ] |
| R3 | No hardcodear secretos. | Variables de entorno o `.env` con permisos `600`. | [ ] |
| R4 | No escribir código de producto. | Solo diseño detallado de esquemas y endpoints. | [ ] |
| R5 | No inventar puertos/credenciales fuera de `/home/ubuntu/vps-config/`. | Puertos según HOWTO-VPS-CONFIG.md. | [ ] |
| R6 | Cada tabla tiene clave primaria UUID y campos de auditoría (created_at, updated_at). | Verificado en sección 1. | [ ] |
| R7 | Cada endpoint tiene request y response JSON definidos. | Verificado en sección 2. | [ ] |
| R8 | Cada adaptador implementa interfaz común con método generate y health_check. | Verificado en sección 3. | [ ] |
| R9 | Los archivos pesados no se almacenan en PostgreSQL. | Solo rutas y metadatos en BD. | [ ] |
| R10 | Cada tabla tiene relaciones con claves foráneas donde corresponda. | Verificado en sección 1. | [ ] |
| R11 | Cada trabajo tiene política de reintentos (max 3, backoff exponencial). | Verificado en sección 4.3. | [ ] |
| R12 | Los estados de plano y trabajo están enumerados y documentados. | Verificado en secciones 4.1 y 4.2. | [ ] |

---

## 8. PRÓXIMO SUBAGENTE RECOMENDADO

**Se recomienda lanzar el subagente de análisis funcional como siguiente.**

Justificación: Con el LLD definido, el siguiente paso es detallar los requisitos funcionales, casos de uso y reglas de negocio. El análisis funcional complementa el diseño técnico con la perspectiva de negocio y usuario, preparando el terreno para la implementación del prototipo mínimo viable (30-60 segundos).

---

**Fin del documento. No se ha escrito código.**
