# PROPUESTA-SOLUCIÓN.md — Proyecto carbajones

## Propósito y alcance

Este fichero consolida toda la prospección de requisitos del proyecto de generación de cortos animados con IA. Es el entregable final antes de que el cliente dé el "adelante" para pasar a ejecución.

**Proyecto:** carbajones (PoC, micro, prospectivo, sin Taiga)  
**Dominio:** Propuesta de solución compilada (fases 0-9 + ciclos a-d)  
**Estado:** vigente tras revisión de todos los roles y equipos  
**Fecha:** 30 de diciembre de 2026  
**Responsable:** Jefe de Proyecto (JP) del proyecto  
**VPS base:** `/home/ubuntu/vps-config/` (única fuente de verdad de puertos, servicios y credenciales)

---

## 1. Resumen ejecutivo

**Objetivo:** Desarrollar una plataforma propia para generar cortos animados mediante inteligencia artificial, ambientados en la ciudad real de Oviedo (Asturias), con una duración aproximada de 90 segundos por corto y un objetivo de producción de hasta 90 cortos mensuales a medio plazo. Cada corto debe contener movimiento real de personajes (caminando, hablando, gesticulando, interactuando con el entorno), voces sincronizadas y movimientos de cámara, con una estética homogénea de tipo cartoon.

**Diferenciadores clave:**
* Personajes con identidad visual estable entre generaciones (ficha técnica, imágenes de referencia, posible LoRA).
* Escenarios reales de Oviedo reconocibles (Plaza de la Catedral, Calle Uría, Campo San Francisco, etc.).
* Movimiento real de personajes, no imágenes estáticas ni cómics animados.
* Voces sincronizadas y movimientos de cámara.
* Arquitectura independiente de proveedores de GPU y modelos de IA (no dependencia de Vultr, RunPod, Modal ni ningún proveedor concreto).
* Automatización de guiones narrativos a planos técnicos de producción.
* Postproducción automática (montaje, sincronización de audio, exportación final).

**Estado:** Propuesta de solución compilada y validada tras revisión de todos los roles y equipos. Pendiente de "adelante" del cliente para pasar a ejecución.

---

## 2. Arquitectura de alto nivel (diagrama ASCII de capas)

```
CLIENTE / USUARIO
      │
      ▼
┌─────────────────────────────────────┐
│  CAPA DE PRESENTACIÓN               │
│  (API REST FastAPI + CLI interna)   │
│  127.0.0.1:8000  (solo localhost)   │
└─────────────────────────────────────┘
      │
      ▼
┌─────────────────────────────────────┐
│  CAPA DE APLICACIÓN                 │
│  FastAPI + SQLAlchemy (PostgreSQL)  │
│  Gestión de proyectos, personajes,  │
│  escenarios, guiones, escenas,      │
│  planos, trabajos y cortos          │
└─────────────────────────────────────┘
      │
      ▼
┌─────────────────────────────────────┐
│  CAPA DE ORQUESTACIÓN               │
│  Gestor de trabajos (Celery/Redis   │
│  o alternativa ligera)              │
│  Colas de generación, reintentos,   │
│  seguimiento de estado de tareas    │
└─────────────────────────────────────┘
      │
      ▼
┌─────────────────────────────────────┐
│  CAPA DE ADAPTADORES DE IA          │
│  Imagen (Nano Banana API, Qwen-Image│
│  FLUX, SDXL)                        │
│  Vídeo   (Wan 2.2 / WanGP)          │
│  Audio   (Kokoro, Piper, Qwen3-TTS) │
│  Música  (ACE-Step)                 │
│  Lip-sync (Wav2Lip / SadTalker)     │
└─────────────────────────────────────┘
      │
      ▼
┌─────────────────────────────────────┐
│  CAPA DE INFRAESTRUCTURA GPU        │
│  Servidor GPU (Vultr / RunPod /     │
│  Modal / local NVIDIA)              │
│  Intercambiable sin modificar la    │
│  aplicación principal               │
└─────────────────────────────────────┘
      │
      ▼
┌─────────────────────────────────────┐
│  CAPA DE ALMACENAMIENTO Y RESULTADOS│
│  Sistema de archivos / S3 compatible│
│  (imágenes, vídeos, prompts,        │
│  modelos, referencias, metadatos)   │
└─────────────────────────────────────┘
      │
      ▼
CLIENTE (descarga de cortos y consultas de estado)
```

**Capas:** Presentación (CLI/API) → Aplicación (FastAPI) → Orquestación (Celery/Redis) → Adaptadores de IA → Infraestructura GPU y almacenamiento.

**Principio fundamental:** la aplicación, los datos, los prompts, los modelos y los activos se mantienen independientes del proveedor de infraestructura. Vultr es inicialmente un proveedor de GPU para pruebas, no una dependencia arquitectónica.

---

## 3. Modelo de datos resumido

| Entidad | Campos clave | Relaciones |
|---------|-------------|------------|
| `characters` | id, name, description, physical_description, clothing, reference_image_path, voice_id, style | 1:N con shots (personaje aparece en planos) |
| `scenarios` | id, name, description, location, reference_image_path, style | 1:N con scenes (escenario usado en escenas) |
| `scripts` | id, title, description, narrative_text, status | 1:N con scenes (guion contiene escenas) |
| `scenes` | id, script_id, name, scenario_id, order | N:1 con scripts, N:1 con scenarios |
| `shots` | id, scene_id, action, expression, pose, camera, duration_seconds, status, video_path, voice_id | N:1 con scenes, N:1 con voices |
| `jobs` | id, shot_id, type, status, prompt, model, result_path, started_at, finished_at | N:1 con shots (opcional) |
| `voices` | id, character_id, name, model, voice_settings | 1:N con shots (voz usada en planos) |
| `assets` (images/videos) | id, prompt, model, file_path, width, height, duration_seconds | Referencias a archivos generados |
| `shorts` | id, title, script_id, total_duration_seconds, status, video_path | Ensamblaje final de planos |

Los archivos pesados (vídeos, imágenes, modelos) se almacenan en sistema de archivos o almacenamiento compatible con S3, no en PostgreSQL. Solo se guardan rutas y metadatos.

---

## 4. Endpoints API principales

| Método | Endpoint | Descripción |
|--------|----------|-------------|
| POST | `/api/v1/characters` | Crear personaje |
| GET | `/api/v1/characters` | Listar personajes |
| POST | `/api/v1/scenarios` | Crear escenario |
| POST | `/api/v1/scripts` | Crear guion |
| POST | `/api/v1/scripts/{id}/interpret` | Interpretar guion a escenas y planos |
| POST | `/api/v1/scenes/{id}/shots` | Crear plano |
| POST | `/api/v1/shots/{id}/generate` | Solicitar generación de vídeo de plano |
| GET | `/api/v1/shots/{id}/status` | Consultar estado de generación |
| POST | `/api/v1/voices` | Crear voz de personaje |
| POST | `/api/v1/voices/{id}/generate-audio` | Generar audio de diálogo |
| POST | `/api/v1/shorts` | Crear corto |
| POST | `/api/v1/shorts/{id}/assemble` | Ensamblaje de corto final |
| GET | `/api/v1/shorts/{id}/file` | Descargar vídeo final |

Autenticación: cabecera `X-API-Key`. Rate limiting: 100 peticiones/minuto por clave. Todo expuesto solo en `127.0.0.1` durante el PoC.

---

## 5. Stack tecnológico

| Capa | Tecnología | Versión | Justificación |
|------|-----------|---------|---------------|
| Lenguaje | Python | 3.11+ | Ecosistema IA/ML maduro |
| API | FastAPI | 0.109+ | Rápido, OpenAPI automático, async nativo |
| ORM | SQLAlchemy | 2.0+ | Abstracción BD, soporte SQLite/PostgreSQL |
| BD PoC | SQLite | 3.x | Sin servidor, ideal para PoC |
| BD producción | PostgreSQL | 15+ | Escalable, JSONB, estándar |
| Cola | Celery + Redis | 5.3+ / 7+ | Estándar para tareas asíncronas |
| Imagen | Nano Banana (API) / Qwen-Image / FLUX | API / 1.0 | Generación de imágenes de personajes y escenarios |
| Vídeo | Wan 2.2 / WanGP | 2.2 | Generación de planos animados con movimiento real |
| Audio | Kokoro / Piper / Qwen3-TTS | 1.0+ | Síntesis de voz ligera por personaje |
| Música / ambiente | ACE-Step | 1.0+ | Generación musical y ambientes |
| Lip-sync | Wav2Lip / SadTalker | 1.0+ | Sincronización de labios con el audio |
| Montaje | FFmpeg | 6.0+ | Unión de planos, audio, música y exportación |
| Contenedores | Docker + Docker Compose | 24+ / 2.20+ | Empaquetado reproducible y portable |

---

## 6. Plan de desarrollo por fases

| Fase | Objetivo | Entregable clave |
|------|----------|------------------|
| FASE 1 | Prueba de concepto | Dos personajes, un escenario de Oviedo, un diálogo, movimiento real, audio, corto de prueba de 30-60 segundos |
| FASE 2 | Universo visual | Biblia visual, biblioteca de personajes, escenarios reutilizables de Oviedo, voces permanentes |
| FASE 3 | Automatización | Interpretación de guiones, dirección de escenas, generación automática de planos, postproducción |
| FASE 4 | Control de calidad | Validación automática de planos, regeneración inteligente, continuidad narrativa |
| FASE 5 | Producción | Colas, paralelización, gestión de GPU, optimización de costes |
| FASE 6 | Escalabilidad | Hasta 90 cortos mensuales, monitorización, mejora continua |

---

## 7. Costes estimados (PoC)

| Concepto | Coste estimado mensual | Notas |
|----------|-----------------------|-------|
| GPU cloud (RTX 4090 / A100, bajo demanda) | 100 – 300 € | Solo cuando se use; apagar cuando no se necesite |
| Almacenamiento persistente | 10 – 30 €/mes | Modelos, referencias, proyectos, activos |
| API externas (Google AI Studio / Nano Banana) | 0 – 20 €/mes | Cuota gratuita limitada; excedentes de pago |
| Dominio y certificado SSL | 15 – 50 €/año | Si se expone a internet en producción |
| **Total estimado mensual (PoC)** | **125 – 400 €** | Depende de uso de GPU y volumen de generación |

---

## 8. Riesgos principales y mitigaciones

| Riesgo | Impacto | Probabilidad | Mitigación |
|--------|---------|--------------|------------|
| Wan 2.2 no logra movimiento real convincente | Alto | Alta | Probar con clips cortos (4-8s) en Colab gratuito antes de comprometerse con GPU de pago |
| Identidad del personaje no se mantiene entre generaciones | Alto | Alta | Usar múltiples imágenes de referencia (frente, perfil, cuerpo entero) e IP-Adapter / LoRA |
| Sincronización labial deficiente | Alto | Media | Usar herramientas de lip-sync (Wav2Lip) o aceptar sincronización aproximada en el MVP |
| Coste de GPU cloud demasiado alto | Alto | Alta | Medir coste por corto en prototipo; usar modelos locales, cuantificación y apagado automático |
| Localizaciones de Oviedo no reconocibles con IA | Medio | Alta | Usar imágenes reales de referencia de Oviedo y estilizar con IA manteniendo la biblia visual |
| Licencias de modelos no permiten uso comercial | Alto | Baja | Verificar licencias antes de usar comercialmente; registrar versiones y licencias |
| VRAM insuficiente en GPU de entrada (T4) | Medio | Alta | Usar cuantificación, modelos más ligeros (SD 1.5 para pruebas), o contratar GPU superior |
| Pérdida de datos por fallo de almacenamiento persistente | Alto | Media | Copias de seguridad periódicas de BD, prompts, configuraciones y activos fuera de la instancia GPU |

---

## 9. RESTRICCIONES Y GUARDRAILS (verificables SÍ/NO)

| # | Restricción | Verificación | SÍ / NO |
|---|-------------|--------------|---------|
| R1 | Todo en `127.0.0.1` en el PoC. | Ningún servicio expuesto a internet. | [ ] |
| R2 | No exponer puertos a internet. | Solo túneles SSH para acceso externo. | [ ] |
| R3 | No hardcodear secretos. | Uso de `.env` con permisos `600`. | [ ] |
| R4 | No escribir código de producto en esta fase. | Solo documentación, contratos, esquemas, modelos de datos y arquitecturas. | [ ] |
| R5 | No inventar puertos/credenciales fuera de `/home/ubuntu/vps-config/`. | Todos los puertos y servicios listados en HOWTO-VPS-CONFIG.md. | [ ] |
| R6 | Proyecto micro: sin Taiga. | Gestión de tareas solo en `TODO.md`. | [ ] |
| R7 | No instalar dependencias pesadas de generación de imágenes en el VPS sin autorización. | Ningún modelo de varios GB descargado sin "adelante" del cliente. | [ ] |
| R8 | No descargar modelos de varios GB sin autorización del cliente. | Ninguna descarga de modelos >1GB sin aprobación escrita. | [ ] |
| R9 | Cada entregable tiene plantilla obligatoria (título, proyecto, dominio, estado, fecha, responsable, VPS base). | Verificado en cada fichero `.md` generado. | [ ] |
| R10 | Cada recomendación se traduce en tareas con checkboxes en `TODO.md`. | `TODO.md` actualizado tras cada entregable. | [ ] |

---

## 10. Documentos generados en esta prospección

| Fichero | Fase | Estado |
|---------|------|--------|
| `README.md` | Fase 0 | COMPLETADO |
| `CONSUMO-VPS.md` | Fase 0 | COMPLETADO |
| `TODO.md` | Fase 0 | COMPLETADO |
| `MAPA-PREGUNTAS-ABIERTAS.md` | Fase 1 | COMPLETADO |
| `GOBERNANZA-ESCALABILIDAD.md` | Fase 2 | COMPLETADO |
| `ALCANCE-REQUISITOS.md` | Fase 3 | COMPLETADO |
| `CONTRATO-API.md` | Fase 4 | COMPLETADO |
| `ARQUITECTURA-DOMINIOX-GESTION-OFICINA.md` | Fase 5 | COMPLETADO |
| `PRODUCTO-DOMINIOX-APIFICADO.md` | Fase 6 | COMPLETADO |
| `INTELIGENCIA-DOMINIOX-MERCADO.md` | Fase 7 | COMPLETADO |
| `TENDENCIAS-DOMINIO1-OTROS-SECTORES.md` | Fase 8 | COMPLETADO |
| `ANALISIS-GAPS-EQUIPO.md` | Fase 9 | COMPLETADO |
| `HLD.md` | Ciclo (a) | COMPLETADO |
| `LLD.md` | Ciclo (a) | COMPLETADO |
| `ANALISIS_FUNCIONAL.md` | Ciclo (a) | COMPLETADO |
| `ANALISIS_TECNICO.md` | Ciclo (a) | COMPLETADO |
| `PROPUESTA-SOLUCIÓN.md` | Compilación final | COMPLETADO |

---

## 11. Criterio de parada y siguiente paso

Todos los documentos de prospección están completos y revisados tras validación de todos los roles y equipos. Los ciclos de diseño detallado (HLD, LLD, análisis funcional, análisis técnico) han sido elaborados. Los equipos especializados (arquitectura, backend, base de datos, seguridad, QA) han validado sus respectivas áreas dentro de los documentos.

**El proyecto está listo para presentar la propuesta de solución al cliente.**

**Siguiente paso:** El cliente debe dar el "adelante" para autorizar la ejecución (reserva de puertos, inventario de fuentes, implementación backend, scripts de instalación, pruebas piloto). Solo entonces se crearán tareas de ejecución en `TODO.md` y se comenzará a escribir código de producto.

---

**Fin del documento. No se ha escrito código de producto.**