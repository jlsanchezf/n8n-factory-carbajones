# HLD.md — High Level Design — Proyecto carbajones

## Propósito y alcance

Este fichero define la arquitectura de alto nivel del sistema de generación de cortos animados con IA. Describe componentes, flujos, integraciones y separación de responsabilidades. No se escribe código de producto, solo diseño de arquitectura.

**Título:** High Level Design — Plataforma de Producción Automatizada de Cortos Animados con IA  
**Proyecto:** carbajones (PoC, micro, prospectivo, sin Taiga)  
**Dominio:** Ciclo (a) — Visión expertos — HLD  
**Estado:** diseño únicamente / no se escribe código  
**Fecha:** 31 de diciembre de 2026  
**Responsable:** Jefe de Proyecto (JP) del proyecto  
**VPS base:** `/home/ubuntu/vps-config/` (única fuente de verdad de puertos, servicios y credenciales)

---

## 1. Visión general de la arquitectura

El sistema se divide en seis capas lógicas separadas, con flujo unidireccional de peticiones y resultados:

```
┌─────────────────────────────────────────────────────────────────────┐
│                    CAPA DE PRESENTACIÓN                             │
│  (CLI, API REST, futura interfaz web) — Puerto 4100 en 127.0.0.1   │
└─────────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────────┐
│                    CAPA DE APLICACIÓN                               │
│  Backend API (FastAPI + Python) — Personajes, escenarios,           │
│  guiones, escenas, planos, trabajos, cortos, voces                  │
└─────────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────────┐
│                    CAPA DE ORQUESTACIÓN                             │
│  Gestor de trabajos (Celery/Redis o Dramatiq) — Colas, estados,     │
│  reintentos, seguimiento, priorización de GPU                       │
└─────────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────────┐
│                    CAPA DE ADAPTADORES DE IA                        │
│  ImageAdapter · VideoAdapter · AudioAdapter · MusicAdapter ·        │
│  LipSyncAdapter · AssemblyAdapter (interfaz común, reemplazables)   │
└─────────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────────┐
│                    CAPA DE INFRAESTRUCTURA                          │
│  Servidores GPU (Vultr/RunPod/Modal/local) · WanGP ·                │
│  Almacenamiento persistente · Modelos · Referencias                 │
└─────────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────────┐
│                    CAPA DE POSTPRODUCCIÓN                           │
│  Montaje de planos · Sincronización audio · Música · Exportación    │
│  (FFmpeg) · Entrega del corto final                                 │
└─────────────────────────────────────────────────────────────────────┘
```

Principios arquitectónicos:
- **Independencia de proveedores:** La aplicación principal no depende directamente de ningún proveedor de GPU ni de ningún modelo de IA. WanGP, Vultr, RunPod y modelos locales son infraestructura de ejecución tras una capa de adaptadores.
- **Portabilidad:** Todo el entorno es reproducible mediante Docker y Docker Compose. Los datos y activos se almacenan fuera de la instancia GPU.
- **Modularidad:** Cada componente tiene una responsabilidad única y clara. Los adaptadores de modelo son intercambiables sin modificar el resto del sistema.
- **Asincronía:** Las generaciones de IA son trabajos encolados y procesados de forma asíncrona; el cliente consulta el progreso vía API.

---

## 2. Componentes principales

### 2.1 Aplicación principal (Backend API)

**Responsabilidades:**
- CRUD de personajes, escenarios, voces, guiones, escenas, planos y cortos.
- Recepción de peticiones REST y delegación al gestor de trabajos.
- Almacenamiento de metadatos en base de datos (PostgreSQL).
- Exposición de resultados para descarga y consulta de estado.
- Gestión de configuraciones y prompts por generación.

**Tecnología:** Python + FastAPI + SQLAlchemy + PostgreSQL (PoC) / PostgreSQL (producción).  
**Puerto:** 127.0.0.1:4100 (solo localhost en PoC).  
**Despliegue:** Contenedor Docker independiente.

### 2.2 Gestor de trabajos

**Responsabilidades:**
- Encolar trabajos en Redis según tipo (imagen, vídeo, audio, música, lip-sync, montaje).
- Asignar trabajos al adaptador correspondiente.
- Monitorear estados, gestionar reintentos y priorizar según cola.
- Registrar tiempos de generación y costes asociados.

**Tecnología:** Celery + Redis (o Dramatiq como alternativa ligera).  
**Puerto:** Redis en 127.0.0.1:6379.

### 2.3 Adaptadores de modelo IA

Cada adaptador implementa una interfaz común y es reemplazable:

| Adaptador | Modelo inicial | Tipo de ejecución | Ubicación |
|-----------|---------------|-------------------|-----------|
| ImageAdapter | Nano Banana (API) / Qwen-Image / FLUX | API externa o GPU local | GPU local o API remota |
| VideoAdapter | Wan 2.2 vía WanGP | Servidor GPU remoto | Servidor GPU (Vultr/RunPod/local) |
| AudioAdapter | Qwen3-TTS / Kokoro / Piper | GPU o CPU local | GPU o CPU |
| MusicAdapter | ACE-Step | GPU local | GPU |
| LipSyncAdapter | Wav2Lip / SadTalker | GPU local | GPU |
| AssemblyAdapter | FFmpeg | CPU local | CPU local (backend) |

**Interfaz común:**
```
generate(prompt: str, parameters: dict, references: list[str]) -> result_path: str
health_check() -> bool
```

### 2.4 Adaptador de WanGP

> [!WARNING] Verificar si WanGP tiene API REST o solo CLI para integración. Definir cómo se envían prompts y referencias.


**Responsabilidades:**
- Conectar con instancia de WanGP en servidor GPU remoto.
- Enviar prompts, parámetros e imágenes de referencia.
- Consultar estado de trabajos y recuperar vídeos generados.
- Gestionar errores y reintentos de conexión.

**Desacoplamiento:** La aplicación principal no importa librerías de WanGP directamente. El `VideoAdapter` es una capa de abstracción reemplazable por otro motor de vídeo en el futuro.

---

## 3. Flujo de datos

```
CLIENTE → BACKEND API → GESTOR DE TRABAJOS → COLA REDIS → ADAPTADOR IA
                                                │
                                                ▼
                                          SERVIDOR GPU (WanGP)
                                                │
                                                ▼
                                        RESULTADO (vídeo/imagen/audio)
                                                │
                                                ▼
                                        ALMACENAMIENTO (volumen persistente)
                                                │
                                                ▼
                                        BACKEND API (actualiza metadatos)
                                                │
                                                ▼
                                            CLIENTE (descarga resultado)
```

El cliente consulta el progreso vía `GET /api/v1/jobs/{id}` y descarga resultados vía `GET /api/v1/shots/{id}/result` o `GET /api/v1/shorts/{id}/file`. Toda la comunicación ocurre sobre `127.0.0.1` en el PoC, accesible únicamente mediante túnel SSH desde fuera.

---

## 4. Almacenamiento

```
/storage/
├── characters/       (referencias, fichas, vistas frontal/lateral/trasera)
├── scenarios/        (referencias de escenarios de Oviedo)
├── voices/           (muestras de voz y configuraciones TTS)
├── generations/
│   ├── images/       (imágenes generadas, organizadas por año/mes)
│   └── videos/       (planos y cortos generados)
├── audio/            (diálogos, narración, música, efectos)
├── prompts/          (prompts usados por generación, con metadatos)
├── models/           (modelos descargados, volumen persistente independiente)
├── temp/             (archivos temporales, limpieza periódica)
└── backups/          (copias de seguridad de BD y activos)
```

Los archivos pesados no se almacenan en PostgreSQL: solo rutas y metadatos. Los archivos residen en filesystem local o almacenamiento compatible con S3 a medio plazo.

---

## 5. Flujo de una generación de plano

1. El cliente envía un guion narrativo vía `POST /api/v1/scripts`.
2. El director de escena IA interpreta el guion y crea escenas y planos (4-8 segundos cada uno).
3. Para cada plano, el backend crea un trabajo de generación de vídeo y lo encola.
4. El `VideoAdapter` envía el prompt y referencias a WanGP en el servidor GPU.
5. WanGP genera el clip animado de 4-8 segundos con movimiento real.
6. El backend almacena el vídeo y actualiza el estado del plano (generando → completado/rechazado).
7. El cliente revisa el plano; si está aprobado, pasa al siguiente. Si se rechaza, se regenera inteligentemente.
8. Cuando todos los planos de un corto están listos, el `AssemblyAdapter` une los planos, añade audio y exporta el corto final (~90 segundos).

---

## 6. Integración con WanGP y servidores GPU

- WanGP se ejecuta como servicio independiente en un servidor GPU externo (Vultr, RunPod, Modal o servidor local con GPU NVIDIA).
- La aplicación principal se ejecuta en una máquina independiente y se comunica con el servidor GPU de forma remota (HTTP/API).
- Los modelos, checkpoints, LoRA y configuraciones se almacenan en volumen persistente independiente de la instancia GPU.
- El sistema permite cambiar de proveedor GPU sin modificar la aplicación principal.
- Nunca se instala el entorno de desarrollo completo dentro del servidor GPU.

---

## 7. Seguridad y acceso

- Todos los servicios web están en `127.0.0.1`. Nada se expone a internet directamente.
- Acceso externo únicamente mediante túnel SSH con clave privada.
- Autenticación de la API mediante cabecera `X-API-Key`.
- Rate limiting: máximo 100 peticiones por minuto por API Key (ajustable).
- CORS deshabilitado en PoC; solo acceso local.
- Validación de entrada con Pydantic antes de procesar.
- Sanitización de nombres de archivo y rutas para evitar path traversal.
- Secretos en variables de entorno o ficheros `.env` con permisos `600`.

---

## 8. RESTRICCIONES Y GUARDRAILS (verificables SÍ/NO)

| # | Restricción | Verificación | SÍ / NO |
|---|-------------|--------------|---------|
| R1 | Todo en `127.0.0.1` en el PoC. | Backend API en localhost. | [ ] |
| R2 | No exponer puertos a internet. | Solo túneles SSH para acceso externo. | [ ] |
| R3 | No hardcodear secretos. | Variables de entorno o `.env` con permisos `600`. | [ ] |
| R4 | No escribir código de producto. | Solo arquitectura y diseño. | [ ] |
| R5 | No inventar puertos/credenciales fuera de `/home/ubuntu/vps-config/`. | Puertos según HOWTO-VPS-CONFIG.md. | [ ] |
| R6 | Arquitectura modular con adaptadores de modelo intercambiables. | Cada adaptador implementa interfaz común. | [ ] |
| R7 | La aplicación principal no depende directamente de WanGP. | Capa de adaptador intermedia. | [ ] |
| R8 | Almacenamiento persistente de modelos independiente de la instancia GPU. | Volumen persistente o almacenamiento S3. | [ ] |
| R9 | Archivos pesados no se almacenan en PostgreSQL. | Rutas y metadatos en BD; archivos en filesystem/S3. | [ ] |
| R10 | Cada componente tiene responsabilidades claras y no se superponen. | Verificado en sección 2. | [ ] |
| R11 | Separación entre aplicación, motor de generación y proveedor de infraestructura. | Tres capas distintas en el diagrama. | [ ] |
| R12 | Generación asíncrona con colas de trabajos. | Gestor de trabajos + Redis. | [ ] |

---

## 9. PRÓXIMO SUBAGENTE RECOMENDADO

**Se recomienda lanzar el subagente de diseño detallado (LLD) como siguiente.**

Justificación: Con el HLD definido, el siguiente paso lógico es detallar las clases, funciones, esquemas de base de datos detallados y APIs endpoint por endpoint. El LLD permite que el equipo de desarrollo implemente sin ambigüedades.

---

**Fin del documento. No se ha escrito código.**
