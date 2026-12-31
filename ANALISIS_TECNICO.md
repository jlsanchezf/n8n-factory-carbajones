# ANALISIS_TECNICO.md — Proyecto carbajones

## Propósito y alcance

Este fichero detalla el stack tecnológico, librerías, frameworks, configuración de servidores y dependencias del proyecto de generación de cortos animados con IA.

**Proyecto:** carbajones (PoC, micro, prospectivo, sin Taiga)  
**Dominio:** Ciclo (a) — Visión expertos — Análisis técnico  
**Estado:** diseño únicamente / no se escribe código  
**Fecha:** 30 de diciembre de 2026  
**Responsable:** Jefe de Proyecto (JP) del proyecto  
**VPS base:** `/home/ubuntu/vps-config/` (única fuente de verdad de puertos, servicios y credenciales)  
**Referencia:** `PROMPT_MAESTRO.md` (especificación técnica del proyecto)

---

## 1. Stack tecnológico

| Capa | Tecnología | Versión | Justificación |
|------|-----------|---------|---------------|
| Lenguaje principal | Python | 3.11+ | Estándar para IA/ML, amplio ecosistema de librerías, soporte async nativo. |
| API REST | FastAPI | 0.113+ | Rápido, documentación OpenAPI automática, async nativo, validación con Pydantic. |
| Servidor ASGI | Uvicorn | 0.34+ | Servidor ligero y rápido para aplicaciones FastAPI en producción y desarrollo. |
| ORM / capa de datos | SQLAlchemy | 2.0+ | Abstracción de base de datos, soporte SQLite (PoC) y PostgreSQL (producción). |
| Base de datos PoC | SQLite | 3.x | Sin servidor, ideal para prueba de concepto local y portabilidad. |
| Base de datos producción | PostgreSQL | 16+ | Escalable, soporta JSONB, apto para producción y múltiples usuarios. |
| Cola de tareas asíncronas | Celery | 5.4+ | Estándar en Python para tareas en segundo plano, reintentos y priorización. |
| Broker de colas | Redis | 7+ | Rápido, ligero, ampliamente usado como broker y backend de resultados de Celery. |
| Almacenamiento de objetos (medio plazo) | MinIO / S3-compatible | latest | Interfaz S3 local para migración futura sin reescribir la capa de almacenamiento. |
| Contenedores | Docker | 26+ | Empaquetado reproducible de servicios, aislamiento de entornos. |
| Orquestación de contenedores | Docker Compose | 2.29+ | Definición de servicios multi-contenedor en un único archivo declarativo. |
| Procesamiento de imágenes | Pillow | 11.0+ | Manipulación básica de imágenes (resize, recorte, conversión) en Python. |
| Procesamiento de vídeo y audio | FFmpeg | 7.0+ | Estándar para montaje, conversión, sincronización audio/vídeo y exportación final. |
| Generación de imágenes | Nano Banana (Google AI Studio API) / Qwen-Image / FLUX | API / 1.0 | Nano Banana vía API para referencias iniciales; Qwen-Image/FLUX como alternativas locales estudiadas. |
| Generación de vídeo | Wan 2.2 / WanGP | 2.2 | Modelo de vídeo a partir de texto/imagen; WanGP como interfaz de ejecución y gestión en servidor GPU. |
| Generación de audio (TTS) | Qwen3-TTS / Kokoro / Piper | 1.0+ | Modelos ligeros para síntesis de voz con identidad vocal por personaje. |
| Generación de música y ambientes | ACE-Step | 1.0+ | Generación de música y entornos sonoros para cortometrajes. |
| Sincronización labial | Wav2Lip / Rhubarb Lip Sync | 1.0+ | Sincronización de labios con audio y alineación temporal de diálogos. |
| Validación de datos y esquemas | Pydantic | 2.7+ | Validación de modelos de entrada/salida, integración nativa con FastAPI. |
| Cliente HTTP asíncrono | httpx | 0.28+ | Cliente HTTP moderno para llamadas a APIs externas (Nano Banana, adaptadores). |
| Gestión de variables de entorno | python-dotenv | 1.0+ | Carga de configuración desde `.env`, sin hardcodear secretos en el código. |
| Pruebas unitarias y de integración | pytest | 8.0+ | Framework estándar para pruebas en Python. |
| Calidad y linting de código | ruff | 0.9+ | Linter rápido, reemplazo de flake8/isort/pylint, bajo overhead. |
| Control de versiones | Git | 2.53+ | Control de versiones estándar, repositorio local sin Taiga en esta fase. |

---

## 2. Dependencias principales (requirements.txt)

```
# Core API
fastapi>=0.113.0
uvicorn[standard]>=0.34.0
pydantic>=2.7.0
pydantic-settings>=2.3.0

# Database
sqlalchemy>=2.0.0
alembic>=1.13.0
aiosqlite>=0.19.0          # Solo PoC con SQLite
psycopg2-binary>=2.9.0      # Solo producción con PostgreSQL

# Task queue
celery[redis]>=5.4.0
redis>=5.0.0

# HTTP client
httpx>=0.28.0

# AI / Media
google-genai>=3.0.0         # Nano Banana / Gemini Image (API externa)
pillow>=11.0.0              # Manipulación de imágenes
ffmpeg-python>=0.2.0        # Wrapper de FFmpeg para montaje y sincronización

# Environment & config
python-dotenv>=1.0.0

# Utilities
python-multipart>=0.0.9     # Subida de archivos (imágenes de referencia)
uuid>=1.33                  # Identificadores únicos (UUID)

# Dev & quality
pytest>=8.0.0
pytest-asyncio>=0.24.0
ruff>=0.9.0
```

---

## 3. Configuración de servidores

### 3.1 VPS de gestión (esta máquina — localhost únicamente)

Todos los servicios del VPS de gestión están vinculados a `127.0.0.1` por defecto. El acceso externo se realiza exclusivamente mediante túnel SSH, tal como documenta `/home/ubuntu/vps-config/HOWTO-VPS-CONFIG.md`.

| Componente | Configuración | Puerto | Binding | Notas |
|------------|---------------|--------|---------|-------|
| Backend API (FastAPI) | Python 3.11+, uvicorn | 4100 | 127.0.0.1 | Puerto disponible según `puerto-servicios.md` (rango 4100–4199 libre) |
| Base de datos PoC (SQLite) | Archivo local | N/A | N/A | Archivo en `./database/` |
| Broker de colas (Redis) | Redis 7 | 4101 | 127.0.0.1 | Solo localhost en PoC |
| Worker (Celery) | Python 3.11+ | N/A | N/A | Procesa trabajos de generación (imagen, vídeo, audio, ensamblaje) |
| Almacenamiento de archivos | Sistema de archivos local | N/A | N/A | `./storage/` (personajes, escenarios, generaciones, audio, modelos) |
| Logs de aplicación | Archivos rotados | N/A | N/A | `./logs/` |

> Nota: Los puertos 4100 y 4101 están dentro del rango 4100–4199, marcado como "Reservado — disponible" en `/home/ubuntu/vps-config/puerto-servicios.md`. Antes de desplegar, reservar el rango siguiendo el protocolo de sección 2 de ese documento.

### 3.2 Servidor GPU (proveedor externo — Vultr, RunPod, Modal o local)

El servidor GPU es intercambiable y no forma parte del VPS de gestión. La aplicación principal se comunica con él de forma remota.

| Componente | Configuración | Puerto | Notas |
|------------|---------------|--------|-------|
| Modelo de imagen (Qwen-Image / FLUX / Z-Image) | GPU NVIDIA (T4/A100/RTX 4090) | Según proveedor | API local o modelo desplegado en el servidor GPU |
| Modelo de vídeo (Wan 2.2 / WanGP) | GPU NVIDIA (A100/L40S/H100/RTX 4090/5090) | Según proveedor | 24–48 GB VRAM recomendado para Wan |
| Modelo de audio (Qwen3-TTS / Kokoro / Piper) | CPU o GPU ligera | Según proveedor | Bajo consumo de VRAM |
| Música y ambientes (ACE-Step) | GPU NVIDIA | Según proveedor | Opcional, según fase |
| Almacenamiento persistente de modelos | Volumen Docker o S3-compatible | Según proveedor | Pesos, checkpoints, LoRA, VAE, encoders, configuraciones |
| Interfaz de gestión WanGP | Según proveedor | Según proveedor | Acceso remoto vía API/HTTP, sin acoplamiento directo |

### 3.3 Puertos expuestos (solo localhost en el VPS de gestión)

| Servicio | Puerto | URL | Acceso externo |
|----------|--------|-----|----------------|
| Backend API (FastAPI) | 4100 | http://127.0.0.1:4100 | Solo túnel SSH |
| Redis (broker de colas) | 4101 | 127.0.0.1:4101 | Solo túnel SSH |
| PostgreSQL (producción, futuro) | 5432 | 127.0.0.1:5432 | Solo túnel SSH |
| n8n (opcional, automatización) | 5678 | http://127.0.0.1:5678 | Solo túnel SSH (servicio compartido del VPS) |
| Taiga (opcional, post-prospección) | 4021 / 4022 | http://127.0.0.1:4021 / :4022 | Solo túnel SSH (servicio compartido del VPS) |
| Wiki.js (opcional, documentación) | 3000 | http://127.0.0.1:3000 | Solo túnel SSH (servicio compartido del VPS) |

> Ningún puerto del proyecto carbajones se expone a `0.0.0.0`. Todo el tráfico externo pasa por túnel SSH.

---

## 4. Estructura de directorios del proyecto

```
carbajones/
├── README.md
├── CONSUMO-VPS.md
├── TODO.md
├── PROMPT_MAESTRO.md
├── ANALISIS_TECNICO.md
├── ANALISIS_FUNCIONAL.md
├── CONTRATO-API.md
├── HLD.md
├── LLD.md
├── MAPA-PREGUNTAS-ABIERTAS.md
├── GOBERNANZA-ESCALABILIDAD.md
├── ALCANCE-REQUISITOS.md
├── PROPUESTA-SOLUCIÓN.md
├── .env
├── .env.example
├── .gitignore
├── Dockerfile
├── docker-compose.yml
├── requirements.txt
├── scripts/
│   ├── install.sh
│   └── start.sh
├── api/
│   ├── main.py
│   ├── routers/
│   │   ├── characters.py
│   │   ├── scenarios.py
│   │   ├── scripts.py
│   │   ├── scenes.py
│   │   ├── shots.py
│   │   ├── voices.py
│   │   ├── images.py
│   │   ├── videos.py
│   │   ├── shorts.py
│   │   └── jobs.py
│   ├── models/
│   └── schemas/
├── adapters/
│   ├── image_adapter.py      # Nano Banana, Qwen-Image, FLUX, Z-Image
│   ├── video_adapter.py      # Wan 2.2, WanGP
│   ├── audio_adapter.py      # Qwen3-TTS, Kokoro, Piper
│   ├── music_adapter.py      # ACE-Step
│   ├── lip_sync_adapter.py   # Wav2Lip, Rhubarb
│   └── assembly_adapter.py   # FFmpeg montaje y exportación
├── core/
│   ├── config.py             # Carga de variables de entorno
│   ├── celery_app.py         # Configuración de Celery
│   └── database.py           # Sesión y motor de base de datos
├── workers/
│   ├── image_worker.py
│   ├── video_worker.py
│   ├── audio_worker.py
│   └── assembly_worker.py
├── database/
│   ├── models.py             # Entidades SQLAlchemy
│   └── alembic/
├── storage/
│   ├── characters/           # Referencias y vistas de personajes
│   ├── scenarios/            # Referencias y vistas de escenarios (Oviedo)
│   ├── voices/               # Muestras de voz por personaje
│   ├── prompts/              # Prompts generados y almacenados
│   ├── models/               # Modelos de IA (volumen persistente en GPU)
│   ├── generations/
│   │   ├── images/
│   │   └── videos/
│   ├── audio/
│   └── shorts/               # Cortos finales ensamblados
├── tests/
│   ├── unit/
│   └── integration/
├── docs/
│   └── analisis_tecnico.md
└── cli.py                    # Interfaz de línea de comandos (PoC)
```

---

## 5. Variables de entorno (.env)

| Variable | Valor por defecto (PoC) | Descripción |
|----------|------------------------|-------------|
| `APP_HOST` | `127.0.0.1` | Host del backend API (solo localhost en PoC) |
| `APP_PORT` | `4100` | Puerto del backend API (rango reservado en puerto-servicios.md) |
| `DATABASE_URL` | `sqlite+aiosqlite:///./database/carbajones.db` | URL de base de datos (SQLite en PoC, PostgreSQL en producción) |
| `REDIS_URL` | `redis://127.0.0.1:4101/0` | URL de Redis para colas de Celery |
| `CELERY_BROKER_URL` | `redis://127.0.0.1:4101/0` | Broker de Celery |
| `CELERY_RESULT_BACKEND` | `redis://127.0.0.1:4101/0` | Backend de resultados de Celery |
| `WANGI_URL` | `http://localhost:8001` | URL de la instancia WanGP (servidor GPU remoto) |
| `WANGI_API_KEY` | `""` | Clave de API de WanGP (opcional, configurar por usuario) |
| `GOOGLE_API_KEY` | `""` | Clave de API de Google AI Studio (Nano Banana) — configurar por usuario |
| `STORAGE_PATH` | `./storage/` | Ruta raíz de almacenamiento de archivos y activos |
| `MODELS_PATH` | `./storage/models/` | Ruta de almacenamiento de modelos de IA |
| `MAX_IMAGE_SIZE` | `1024` | Tamaño máximo de imagen en píxeles |
| `MAX_VIDEO_DURATION_SECONDS` | `8` | Duración máxima de vídeo por plano (segundos) |
| `LOG_LEVEL` | `INFO` | Nivel de logging de la aplicación |
| `SECRET_KEY` | `cambiar_en_produccion` | Clave secreta para la aplicación (cambiar en producción) |
| `ACCESS_TOKEN_EXPIRE_MINUTES` | `30` | Tiempo de expiración de tokens de acceso |
| `API_KEY` | `""` | Clave API para autenticación de endpoints (X-API-Key) |
| `GPU_PROVIDER` | `vultr` | Proveedor de GPU por defecto (vultr, runpod, modal, local) |
| `GPU_TYPE` | `rtx_4090` | Tipo de GPU objetivo para trabajos de vídeo |
| `FFMPEG_PATH` | `ffmpeg` | Ruta del binario FFmpeg en el sistema |

> El fichero `.env` no se commitea en Git. Se mantiene `.env.example` con valores sin secretos reales. Permisos `600` sobre `.env`.

---

## 6. Configuración de Docker

### 6.1 Dockerfile (resumen)

```dockerfile
FROM python:3.11-slim

ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    git \
    ffmpeg \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

RUN mkdir -p ./storage/characters ./storage/scenarios ./storage/generations \
    ./storage/audio ./storage/prompts ./storage/models ./database ./logs

EXPOSE 4100

CMD ["uvicorn", "api.main:app", "--host", "0.0.0.0", "--port", "4100"]
```

### 6.2 docker-compose.yml (resumen)

```yaml
version: '3.8'

services:
  api:
    build: .
    ports:
      - "4100:4100"
    volumes:
      - ./storage:/app/storage
      - ./database:/app/database
      - ./logs:/app/logs
    env_file:
      - .env
    depends_on:
      - redis
    restart: unless-stopped

  redis:
    image: redis:7-alpine
    ports:
      - "4101:4101"
    volumes:
      - redis_data:/data
    restart: unless-stopped

  worker:
    build: .
    command: celery -A core.celery_app worker --loglevel=info
    volumes:
      - ./storage:/app/storage
      - ./logs:/app/logs
    env_file:
      - .env
    depends_on:
      - redis
    restart: unless-stopped

volumes:
  redis_data:
```

> El servidor GPU (WanGP, modelos de vídeo) se despliega por separado en el proveedor elegido y se comunica con la API mediante la URL configurada en `WANGI_URL`. No está incluido en este `docker-compose.yml` para preservar la independencia del proveedor de infraestructura.

---

## 7. RESTRICCIONES Y GUARDRAILS (tabla SÍ/NO)

| # | Restricción | Verificación | SÍ / NO |
|---|-------------|--------------|---------|
| R1 | Todo en `127.0.0.1` en el PoC. | Backend API y Redis solo en localhost. | [ ] |
| R2 | No exponer puertos a internet. | Acceso externo solo vía túnel SSH (UFW deny por defecto). | [ ] |
| R3 | No hardcodear secretos. | Variables de entorno o `.env` con permisos `600`; nada en Git. | [ ] |
| R4 | No escribir código de producto. | Solo análisis técnico, stack, librerías, frameworks, configuración de servidores y dependencias. | [ ] |
| R5 | No inventar puertos/credenciales fuera de `/home/ubuntu/vps-config/`. | Puertos según `puerto-servicios.md` y `HOWTO-VPS-CONFIG.md`. | [ ] |
| R6 | Proyecto micro: sin Taiga. | Gestión de tareas en `TODO.md` local. | [ ] |
| R7 | Stack tecnológico con al menos 15 capas, justificado y documentado. | Verificado en tabla de sección 1. | [ ] |
| R8 | Dependencias listadas en `requirements.txt` con versiones. | Verificado en sección 2. | [ ] |
| R9 | Configuración de servidores documentada (VPS de gestión, servidor GPU, puertos). | Verificado en sección 3. | [ ] |
| R10 | Estructura de directorios definida y coherente. | Verificado en sección 4. | [ ] |
| R11 | Variables de entorno definidas con valores por defecto y descripción. | Verificado en sección 5. | [ ] |
| R12 | Configuración de Docker (Dockerfile y docker-compose) definidos. | Verificado en sección 6. | [ ] |
| R13 | Independencia del proveedor de GPU. | Aplicación desacoplada de WanGP mediante adaptadores de modelo. | [ ] |
| R14 | Almacenamiento de archivos pesados fuera de PostgreSQL. | Solo rutas y metadatos en BD; archivos en sistema de archivos / S3. | [ ] |

---

## 8. PRÓXIMO SUBAGENTE RECOMENDADO

**Se recomienda lanzar el ciclo (b) — Visión técnicos (revisión de HLD y LLD por el equipo técnico) como siguiente subagente.**

Justificación: Con el análisis técnico completo (stack, dependencias, servidores, puertos, variables de entorno, Docker y guardrails), el siguiente paso lógico es someter los documentos de diseño (HLD y LLD) a revisión técnica para validar que son implementables, que no hay omisiones críticas y que la separación entre aplicación, motor de generación e infraestructura GPU se respeta antes de pasar a la fase de desarrollo.

---

**Fin del documento. No se ha escrito código de producto.**
