# TODO.md — Proyecto carbajones: Generación de Cortos Animados con IA

## Fase 0 — Configuración y documentación (COMPLETADO)
- [x] README.md — Propósito del proyecto, qué automatiza, quién es el responsable
- [x] CONSUMO-VPS.md — Índice rápido de consumo de recursos del VPS
- [x] TODO.md — Lista de tareas con checkboxes, siempre actualizada
- [x] README.md en cada carpeta de documentación
- [x] .env.example — Plantilla de variables de entorno
- [x] Dockerfile — Despliegue en contenedores
- [ ] docker-compose.yml — Orquestación de servicios

## Fase 1 — Arquitectura y diseño (COMPLETADO)
- [x] HLD.md — High Level Design (arquitectura de alto nivel)
- [x] LLD.md — Low Level Design (diseño detallado de clases y BD)
- [x] ANALISIS_FUNCIONAL.md — Requisitos funcionales y casos de uso
- [x] ANALISIS_TECNICO.md — Stack tecnológico y configuración de servidores
- [x] CLIENTE-API.md — Contrato de API REST (endpoints, esquemas JSON)

## Fase 2 — Implementación del backend (EN PROGRESO)
- [x] api/main.py — Aplicación FastAPI principal
- [x] api/routers/__init__.py — Paquete de routers
- [x] api/routers/characters.py — Endpoints de personajes
- [x] api/routers/scenes.py — Endpoints de escenas
- [x] api/routers/shots.py — Endpoints de planos
- [x] api/routers/generations.py — Endpoints de generaciones
- [x] api/routers/voices.py — Endpoints de voces
- [x] api/routers/images.py — Endpoints de imágenes generadas
- [x] api/routers/videos.py — Endpoints de vídeos generados
- [x] api/routers/scripts.py — Endpoints de guiones
- [x] api/routers/jobs.py — Endpoints de trabajos de generación
- [ ] api/routers/__init__.py — Inicializador del paquete routers
- [x] database/database.py — Configuración de base de datos (SQLAlchemy async)
- [x] database/models.py — Modelos SQLAlchemy (Character, Scene, Script, Shot, Job, Image, Video, Short, Voice, Cost, APIKey)
- [x] database/init.sql — Script de inicialización de base de datos
- [x] scripts/generate_db_schema.py — Script para crear tablas
- [x] cli.py — Interfaz de línea de comandos (create-character, list-characters, init-db)
- [x] start.py — Script de arranque del servidor API
- [ ] .env.example — Variables de entorno de ejemplo
- [ ] scripts/verify_setup.py — Script de verificación de configuración
- [ ] scripts/security-scan.sh — Script de escaneo de seguridad

## Fase 2 — Configuración y despliegue (EN PROGRESO)
- [ ] .env — Archivo de variables de entorno (NO commitear)
- [ ] .env.example — Plantilla de variables de entorno
- [x] Dockerfile — Imagen Docker para la API
- [x] docker-compose.yml — Orquestación de contenedores (api + redis)
- [ ] scripts/deploy.sh — Script de despliegue automático
- [ ] scripts/backup.sh — Script de copia de seguridad

## Fase 3 — Pruebas y validación (PENDIENTE)
- [ ] scripts/security-scan.sh — Ejecutar Semgrep, Gitleaks, Trivy, Nuclei
- [ ] scripts/test_api.sh — Pruebas de integración de la API
- [ ] scripts/test_generation.sh — Pruebas de generación de imágenes/vídeos
- [ ] scripts/test_audio.sh — Pruebas de generación de audio (TTS)
- [ ] scripts/test_montaje.sh — Pruebas de montaje de corto final

## Fase 4 — Documentación y despliegue (PENDIENTE)
- [ ] Wiki.js — Subir documentación a Wiki.js (proyectos/carbajones/toma-requisitos/)
- [ ] scripts/deploy_production.sh — Script de despliegue en producción
- [ ] scripts/monitor.sh — Script de monitoreo de servicios
- [ ] scripts/backup.sh — Script de copia de seguridad

## Pendientes críticos (pendientes de decisión del cliente)
- [ ] Definir puerto definitivo de la API (4100 vs 8000)
- [ ] Definir base de datos para el PoC (SQLite vs PostgreSQL)
- [ ] Verificar integración con WanGP (API REST vs CLI)
- [ ] Verificar licencias de modelos de IA (SDXL, Wan 2.2, Qwen3-TTS, etc.)
- [ ] Definir criterios de calidad de "plano aceptable"
- [ ] Definir mecanismo de validación de identidad de personaje

## Comentarios
- El proyecto está en fase de implementación inicial
- Todos los documentos de documentación están completos
- Los archivos de código base están creados
- Faltan los scripts de prueba y despliegue
- Falta verificar licencias de modelos de IA
- Falta ejecutar herramientas de seguridad (Semgrep, Gitleaks, Trivy, Nuclei)