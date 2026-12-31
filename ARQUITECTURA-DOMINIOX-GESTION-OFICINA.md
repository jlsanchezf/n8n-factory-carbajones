# ARQUITECTURA-DOMINIOX-GESTION-OFICINA.md — Proyecto carbajones

## Propósito y alcance

Este fichero define la arquitectura de oficina / motor Open Source del proyecto: componentes, flujos, integraciones, tablas de base de datos y cómo se conecta el backend con WanGP y otros motores de IA.

**Proyecto:** carbajones (PoC, micro, prospectivo, sin Taiga)  
**Dominio:** D5 — Arquitectura de oficina / motor Open Source  
**Estado:** diseño únicamente / no se escribe código  
**Fecha:** 30 de diciembre de 2026  
**Responsable:** Jefe de Proyecto (JP) del proyecto  
**VPS base:** `/home/ubuntu/vps-config/` (única fuente de verdad de puertos, servicios y credenciales)

---

## 1. Arquitectura de alto nivel

```
┌─────────────────┐      ┌──────────────────┐      ┌─────────────────┐
│   FRONTEND      │      │   BACKEND API    │      │   CLIENTE       │
│   (opcional)    │◄────►│   (FastAPI)      │◄────►│   (curl, script)│
│   (Fase 2+)     │      │   Puerto 8000    │      │                 │
└─────────────────┘      └─────────┬────────┘      └─────────────────┘
                                   │
                                   ▼
                          ┌──────────────────┐
                          │  GESTOR DE       │
                          │  TRABAJOS        │
                          │  (Celery/Redis)  │
                          └─────────┬────────┘
                                    │
                                    ▼
                          ┌──────────────────┐
                          │  ADAPTADORES     │
                          │  DE MODELO IA    │
                          │                  │
                          │  • Imagen        │
                          │  • Vídeo         │
                          │  • Audio         │
                          │  • Montaje       │
                          └─────────┬────────┘
                                    │
              ┌─────────────────────┼─────────────────────┐
              │                     │                     │
              ▼                     ▼                     ▼
                    ┌───────────┐ ┌───────────┐ ┌───────────┐
                    │   SDXL    │ │   Wan     │ │   TTS     │
                    │   Nano    │ │   2.2     │ │   Kokoro  │
                    │   Banana  │ │   WanGP   │ │   Piper   │
                    │   (API)   │ │   (GPU)   │ │   (local) │
                    └───────────┘ └───────────┘ └───────────┘
              │                     │                     │
              ▼                     ▼                     ▼
                    ┌─────────────────────────────┐
                    │       ALMACENAMIENTO        │
                    │  Personajes / Escenas /     │
                    │  Generaciones / Prompts     │
                    │  (sistema de archivos + S3) │
                    └─────────────────────────────┘
```

---

## 2. Componentes de la aplicación

### 2.1 Aplicación principal (Backend API)

**Responsabilidades:**
* Gestión de personajes, escenarios, guiones, escenas, planos.
* Gestión de trabajos de generación y colas.
* Recepción de peticiones REST y delegación al gestor de trabajos.
* Almacenamiento de metadatos en base de datos.
* Exposición de resultados (imágenes, vídeos) para descarga.

**Tecnología:** Python + FastAPI + SQLAlchemy + SQLite (PoC) / PostgreSQL (producción).

**Puertos:** 127.0.0.1:8000 (localhost solo en PoC).

### 2.2 Gestor de trabajos (Job Manager)

**Responsabilidades:**
* Recibir solicitudes de generación desde la API.
* Encolar trabajos en Redis.
* Asignar trabajos a adaptadores de modelo según tipo (imagen, vídeo, audio, montaje).
* Monitorear estado de trabajos (pending, processing, completed, failed).
* Gestionar reintentos y timeouts.

**Tecnología:** Celery + Redis (o Dramatiq como alternativa ligera).

### 2.3 Adaptadores de modelos IA

Cada adaptador implementa una interfaz común:

| Adaptador | Responsabilidad | Modelo recomendado | Ubicación de ejecución |
|-----------|----------------|--------------------|------------------------|
| ImageAdapter | Generar imágenes de personajes y escenas | Nano Banana (API), SDXL, Qwen-Image, FLUX | API externa o GPU local |
| VideoAdapter | Generar planos animados de 4-8 segundos | Wan 2.2 vía WanGP | Servidor GPU remoto |
| AudioAdapter | Generar voces y efectos de audio | Qwen3-TTS, Kokoro, Piper | GPU o CPU local |
| MusicAdapter | Generar música y ambientes | ACE-Step | GPU o CPU local |
| LipSyncAdapter | Sincronizar labios con audio | Wav2Lip, SadTalker | GPU local |
| AssemblyAdapter | Unir planos, añadir audio, exportar corto | FFmpeg | CPU local |

**Regla:** Cada adaptador expone una interfaz común:
```python
generate(prompt: str, parameters: dict, references: list[str]) -> result_path: str
```

### 2.4 Adaptador de WanGP

**Responsabilidades específicas:**
* Conectar con instancia de WanGP en servidor GPU remoto.
* Enviar prompts, parámetros e imágenes de referencia.
* Consultar estado de trabajos de generación de vídeo.
* Recuperar vídeos generados.
* Gestionar errores y reintentos.

**Integración:** HTTP REST o CLI de WanGP (pendiente de verificar endpoints reales antes de implementar).

**Desacoplamiento:** La aplicación principal no depende directamente de WanGP. Si se cambia a otro motor de vídeo, solo se reemplaza el `VideoAdapter`.

---

## 3. Flujo de comunicación

```
CLIENTE (curl / script / frontend)
        │
        ▼
BACKEND API (FastAPI, puerto 8000)
        │
        ▼
GESTOR DE TRABAJOS (Celery + Redis)
        │
        ▼
COLA DE PROCESAMIENTO (Redis)
        │
        ▼
ADAPTADOR DE MODELO IA (según tipo)
        │
        ▼
SERVIDOR GPU / WANGP (remoto)
        │
        ▼
RESULTADO (vídeo / imagen / audio)
        │
        ▼
ALMACENAMIENTO (sistema de archivos + S3)
        │
        ▼
BACKEND API (actualiza metadatos y notifica)
        │
        ▼
CLIENTE (descarga resultado)
```

El usuario puede consultar el progreso de cada generación a través de `GET /api/v1/jobs/{id}` y acceder a los resultados a través de `GET /api/v1/shots/{id}/result` o `GET /api/v1/shorts/{id}/file`.

---

## 4. Modelo de datos (resumen de tablas)

| Tabla | Descripción | Clave primaria |
|-------|-------------|----------------|
| `characters` | Información de personajes (ficha física, ropa, estilo, referencias) | `id` (UUID) |
| `scenarios` | Información de escenarios (localización, referencias, estilo) | `id` (UUID) |
| `scripts` | Guiones narrativos (texto, estado) | `id` (UUID) |
| `scenes` | Escenas dentro de un guion (orden, escenario asociado) | `id` (UUID) |
| `shots` | Planos dentro de una escena (acción, cámara, duración, estado) | `id` (UUID) |
| `jobs` | Trabajos de generación (tipo, estado, prompt, modelo, resultado) | `id` (UUID) |
| `voices` | Voces de personajes (modelo, configuración) | `id` (UUID) |
| `images` | Imágenes generadas (ruta, prompt, modelo, semilla) | `id` (UUID) |
| `videos` | Vídeos generados (ruta, prompt, modelo, semilla, duración) | `id` (UUID) |
| `shorts` | Cortos completos (ensamblaje de planos, video final) | `id` (UUID) |
| `generation_configs` | Configuraciones de generación por modelo y tipo | `id` (UUID) |

**Nota:** Los archivos pesados (vídeos, imágenes, modelos) no se almacenan directamente en PostgreSQL. Se guardan rutas y metadatos en la base de datos; los archivos residen en sistema de archivos o almacenamiento compatible con S3.

---

## 5. Almacenamiento y organización de archivos

```
/home/ubuntu/proyectos/carbajones/storage/
├── characters/
│   ├── {character_id}/
│   │   ├── reference.png
│   │   ├── reference_front.png
│   │   ├── reference_profile.png
│   │   ├── reference_full_body.png
│   │   ├── description.json
│   │   └── lora/ (opcional, fase posterior)
│   └── ...
├── scenarios/
│   ├── {scenario_id}/
│   │   ├── reference.png
│   │   ├── reference_front.png
│   │   ├── reference_side.png
│   │   ├── reference_wide.png
│   │   └── description.json
│   └── ...
├── generations/
│   ├── images/
│   │   ├── 2026/
│   │   │   ├── 12/
│   │   │   │   └── image_001.png
│   │   └── ...
│   └── videos/
│       ├── 2026/
│   │   │   ├── 12/
│   │   │   │   └── video_001.mp4
│   │   └── ...
├── generations/
│   └── shorts/
│       ├── 2026/
│   │   │   ├── 12/
│   │   │   │   └── short_001.mp4
│   │   └── ...
├── audio/
│   ├── voices/
│   │   └── {voice_id}/
│   │       ├── dialogue_001.wav
│   │       └── ...
│   ├── music/
│   │   └── ...
│   └── sfx/
│       └── ...
├── prompts/
│   └── {shot_id}/
│       └── prompt.txt
├── models/
│   └── (almacenamiento persistente de modelos descargados)
│       ├── sd_xl_base_1.0/
│       ├── wan_2_2/
│       └── kokoro/
└── temp/
    └── (archivos temporales de trabajo, se limpian periódicamente)
```

---

## 6. Integración con WanGP

### 6.1 Arquitectura de conexión

La aplicación principal se conecta a WanGP a través del `VideoAdapter`. El adaptador:

1. Recibe una solicitud de generación de vídeo con prompt, imágenes de referencia y parámetros.
2. Serializa la solicitud en formato compatible con WanGP (pendiente de verificar formato exacto).
3. Envía la solicitud a la instancia de WanGP en el servidor GPU remoto vía HTTP o CLI.
4. Recibe un ID de trabajo y consulta periódicamente el estado.
5. Cuando el trabajo completa, descarga el vídeo generado y lo almacena en `/storage/generations/videos/`.
6. Actualiza el estado del trabajo en la base de datos y notifica al backend.

### 6.2 Desacoplamiento

* La aplicación principal **no importa directamente** librerías de WanGP.
* El `VideoAdapter` es una capa de abstracción que puede reemplazarse por otro motor de vídeo (Kling, Sora, etc.) sin modificar el resto del sistema.
* La configuración de conexión a WanGP (URL, puerto, autenticación) vive en variables de entorno o `.env`.

### 6.3 Pendiente de verificación

* Investigar las interfaces disponibles de WanGP (API REST, HTTP, CLI).
* Verificar si WanGP soporta envío de imágenes de referencia (image-to-video).
* Verificar parámetros soportados (duración, resolución, semilla, estilo).
* No presupongos endpoints sin verificarlos.

---

## 7. Infraestructura GPU

### 7.1 Proveedores soportados

| Proveedor | GPU disponible | Uso previsto | Notas |
|-----------|---------------|--------------|-------|
| Vultr | RTX 4090, A100 | Pruebas iniciales (créditos promocionales) | Opción inicial |
| RunPod | RTX 4090, A100, H100 | Pruebas y producción ligera | Opción alternativa |
| Modal | A100, H100 | Producción escalable | Opción alternativa |
| Servidor propio | GPU NVIDIA local | Producción a medio plazo | Opción a largo plazo |

### 7.2 Perfiles de ejecución

| Perfil | GPU recomendada | Modelos | Uso |
|--------|----------------|---------|-----|
| Imagen | RTX 4090 (24 GB VRAM) | SDXL, Qwen-Image, FLUX | Generación de imágenes de personajes y escenarios |
| Vídeo | A100 (40 GB VRAM) o L40S (48 GB) | Wan 2.2, WanGP | Generación de planos animados |
| Audio | CPU o GPU ligera | Kokoro, Piper, Qwen3-TTS | Generación de voces y efectos |
| Completo | A100 o H100 | Todos los modelos | Entorno completo para trabajar sin cambiar |

### 7.3 Persistencia de modelos

* Los modelos se descargan una vez y se almacenan en volumen persistente.
* Al arrancar una nueva instancia GPU, se monta el volumen persistente con los modelos ya descargados.
* No se vuelven a descargar modelos a menos que sea necesario actualizarlos.

---

## 8. Configuración y variables de entorno

| Variable | Descripción | Valor por defecto (PoC) |
|----------|-------------|------------------------|
| `APP_HOST` | Host del backend API | `127.0.0.1` |
| `APP_PORT` | Puerto del backend API | `8000` |
| `DATABASE_URL` | URL de base de datos | `sqlite+aiosqlite:///./database/characters.db` |
| `REDIS_URL` | URL de Redis para colas | `redis://localhost:6379/0` |
| `WANGI_URL` | URL de la instancia WanGP | `http://localhost:8001` (ajustar) |
| `WANGI_API_KEY` | Clave de API de WanGP | `""` (opcional) |
| `GOOGLE_API_KEY` | Clave de API de Google AI Studio | `""` (configurar por usuario) |
| `STORAGE_PATH` | Ruta de almacenamiento de archivos | `./storage/` |
| `MODELS_PATH` | Ruta de almacenamiento de modelos | `./storage/models/` |
| `MAX_IMAGE_SIZE` | Tamaño máximo de imagen | `1024` |
| `MAX_VIDEO_DURATION_SECONDS` | Duración máxima de vídeo por plano | `8` |
| `LOG_LEVEL` | Nivel de logging | `INFO` |

---

## 9. RESTRICCIONES Y GUARDRAILS (verificables SÍ/NO)

| # | Restricción | Verificación | SÍ / NO |
|---|-------------|--------------|---------|
| R1 | Todo en `127.0.0.1` en el PoC. | Backend API en localhost. | [ ] |
| R2 | No exponer puertos a internet. | Solo túneles SSH. | [ ] |
| R3 | No hardcodear secretos. | Variables de entorno o `.env` con permisos `600`. | [ ] |
| R4 | No escribir código de producto. | Solo arquitectura y diseño. | [ ] |
| R5 | No inventar puertos/credenciales fuera de `/home/ubuntu/vps-config/`. | Puertos según HOWTO-VPS-CONFIG.md. | [ ] |
| R6 | Proyecto micro: sin Taiga. | Gestión en `TODO.md`. | [ ] |
| R7 | Arquitectura modular con adaptadores de modelo intercambiables. | Cada adaptador implementa interfaz común. | [ ] |
| R8 | Almacenamiento persistente de modelos independiente de la instancia GPU. | Volumen persistente o almacenamiento S3. | [ ] |
| R9 | La aplicación principal no depende directamente de WanGP. | Capa de adaptador intermedia. | [ ] |
| R10 | Archivos pesados no se almacenan en PostgreSQL. | Rutas y metadatos en BD; archivos en filesystem/S3. | [ ] |

---

## 8. PRÓXIMO SUBAGENTE RECOMENDADO

**Se recomienda lanzar el subagente de producto apificado y modelo de negocio (Fase 6) como siguiente.**

Justificación: Con la arquitectura definida, el siguiente paso es definir el producto apificado y el modelo de negocio: precios, despliegue, marca blanca, y cómo se monetiza o se gestiona el acceso a la plataforma. Esto cierra la perspectiva de negocio antes de pasar a inteligencia de mercado y tendencias.

---

**Fin del documento. No se ha escrito código.**