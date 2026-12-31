# CORRECCIONES-ARQUITECTURA.md — Proyecto carbajones

## Propósito y alcance

Este documento corrige los problemas encontrados en los ciclos de revisión (b) y (c) de la metodología de prospección. Corrige los problemas identificados en HLD.md, LLD.md, ANALISIS_FUNCIONAL.md y ANALISIS_TECNICO.md.

**Proyecto:** carbajones (PoC, micro, prospectivo, sin Taiga)  
**Dominio:** Corrección de arquitectura y diseño  
**Estado:** diseño únicamente / no se escribe código  
**Fecha:** 30 de diciembre de 2026  
**Responsable:** Jefe de Proyecto (JP) del proyecto  
**VPS base:** `/home/ubuntu/vps-config/` (única fuente de verdad de puertos, servicios y credenciales)

---

## 1. Correcciones críticas (bloqueantes para implementación)

### 1.1 Puerto de la API — CORREGIR

| Problema | Estado actual | Corrección |
|----------|---------------|------------|
| HLD y LLD dicen puerto 8000 | Puerto 8000 ya usado por Taiga back en el VPS | **Cambiar a 4100** (rango reservado en HOWTO-VPS-CONFIG.md) |
| Redis en puerto 6379 | Puerto 6379 ya usado por Redis de Taiga | **Cambiar a 4101** (rango reservado en HOWTO-VPS-CONFIG.md) |
| Dockerfile expone 0.0.0.0 | `CMD ["uvicorn", "api.main:app", "--host", "0.0.0.0", ...]` | Cambiar a `--host 127.0.0.1` |

**Acción:** Actualizar HLD.md, LLD.md, ANALISIS_TECNICO.md, PROPUESTA-SOLUCION.md, Dockerfile, docker-compose.yml, .env para usar puertos 4100 (API) y 4101 (Redis).

### 1.2 Base de datos para el PoC — CORREGIR

| Problema | Estado actual | Corrección |
|----------|---------------|------------|
| HLD dice SQLite, LLD dice JSONB (solo PostgreSQL), ANALISIS_TECNICO dice ambos | Inconsistencia entre documentos | **Definir SQLite para el PoC, PostgreSQL para producción** |
| Puerto de base de datos no definido | DATABASE_URL apunta a `localhost:5432` pero no hay PostgreSQL en ese puerto en el VPS | **Usar SQLite para el PoC local** (archivo en `./database/characters.db`). Para producción, usar PostgreSQL en puerto 4020 (Taiga) o puerto dedicado asignado por el VPS admin |

**Acción:** 
- ANALISIS_TECNICO.md: especificar claramente SQLite para PoC, PostgreSQL para producción
- HLD.md y LLD.md: ajustar para soportar ambos (SQLite como default en .env)
- .env.example y .env: `DATABASE_URL=sqlite+aiosqlite:///./database/characters.db` para PoC

### 1.3 Interfaz de adaptadores de modelo — CORREGIR

| Problema | Estado actual | Corrección |
|----------|---------------|------------|
| HLD dice interfaz común `generate(prompt, parameters, references) -> str` | LLD no la implementa: `AudioAdapter` usa `generate_speech`/`generate_music`, `VideoAdapter` añade `get_status`/`get_result`, `AssemblyAdapter` no hereda de `ModelAdapter` | **Unificar la interfaz. Opción A: todos los adaptadores implementan `generate(prompt, parameters, references) -> str` con parámetros específicos dentro del dict `parameters`. Opción B: declarar explícitamente que cada adaptador tiene su propia interfaz tipada.** |
| `VideoAdapter` tiene `get_status()`/`get_result()` no definidos en la interfaz base | No está claro si es polling o webhook | **Definir: polling cada 5 segundos, timeout 300 segundos, máximo 60 intentos** |

**Acción:** Actualizar LLD.md para que todos los adaptadores implementen la misma interfaz base o documentar explícitamente las diferencias.

### 1.4 Tabla de API keys / autenticación — CREAR

| Problema | Estado actual | Corrección |
|----------|---------------|------------|
| No existe tabla de API keys | La API usa `X-API-Key` pero no hay tabla que almacene claves ni relación usuario-recurso | **Crear tabla `api_keys` con columnas: id, key_hash, name, user_id, created_at, expires_at, is_active** |

**Acción:** Añadir tabla `api_keys` al modelo de datos en LLD.md y ANALISIS_TECNICO.md.

### 1.5 Relación shorts → shots — CREAR

| Problema | Estado actual | Corrección |
|----------|---------------|------------|
| No hay relación entre cortos y planos | `shots` no tiene `short_id`, `shorts` no tiene lista de planos | **Añadir tabla intermedia `short_shots` (short_id, shot_id, order) o campo `short_id` en `shots`** |

**Acción:** Añadir relación en LLD.md y ANALISIS_TECNICO.md.

### 1.6 Dockerfile — CORREGIR

| Problema | Estado actual | Corrección |
|----------|---------------|------------|
| `CMD ["uvicorn", "api.main:app", "--host", "0.0.0.0", "--port", "8000"]` | Expone a todas las interfaces, puerto 8000 (conflicto con Taiga) | **Cambiar a `--host 127.0.0.1 --port 4100`**, usuario no-root, imágenes pinnadas, sin secretos en la imagen |

**Acción:** Actualizar Dockerfile y docker-compose.yml.

### 1.7 Esquemas de endpoint incompletos — CORREGIR

| Problema | Estado actual | Corrección |
|----------|---------------|------------|
| Solo 3 de 14 endpoints tienen esquema JSON de request/response | Falta definición de request/response para el resto | **Crear esquemas JSON completos para todos los endpoints en CONTRATO-API.md** |

**Acción:** Completar esquemas JSON en CONTRATO-API.md.

---

## 2. Correcciones de documentación

### 2.1 Documentos a actualizar

| Archivo | Cambios necesarios |
|---------|-----------------|
| HLD.md | Puerto 4100, interfaz de adaptadores unificada, flujo de generación con audio/lip-sync, relación shorts→shots, docker-compose actualizado |
| LLD.md | Interfaz de adaptadores común, tabla api_keys, tabla short_shots, esquemas JSON completos, relaciones foráneas corregidas |
| ANALISIS_TECNICO.md | Puerto 4100, SQLite para PoC, modelos de IA con versiones fijas, estrategia de descarga de pesos |
| PROPUESTA-SOLUCIÓN.md | Puerto 4100, costes actualizados si es necesario |
| README.md | Puerto 4100, instrucciones de arranque actualizadas |
| Dockerfile | Usuario no-root, binding a 127.0.0.1, imágenes pinnadas |
| docker-compose.yml | Puertos 4100:4100 y 4101:4101, volúmenes persistentes |

---

## 3. Próximos pasos tras correcciones

Una vez aplicadas las correcciones anteriores, lanzar nuevamente los ciclos de revisión:
- Ciclo (b) — Visión técnicos
- Ciclo (c) — Visión desarrollo  
- Ciclo (d) — Visión arquitectura/QA/legal/seguridad

---

**Fin del documento. No se ha escrito código de producto.**