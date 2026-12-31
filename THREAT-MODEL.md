# THREAT-MODEL.md — Proyecto carbajones

## Propósito y alcance

Este fichero contiene el modelo de amenazas (Threat Model) del proyecto carbajones, siguiendo la metodología PASTA (Process for Attack Simulation and Threat Analysis) y STRIDE (Spoofing, Tampering, Repudiation, Information Disclosure, Denial of Service, Elevation of Privilege).

Es un requisito bloqueante (F-02) según el documento de seguridad del VPS.

**Proyecto:** carbajones (PoC, micro, prospectivo, sin Taiga)  
**Dominio:** Seguridad  
**Estado:** diseño únicamente / no se escribe código  
**Fecha:** 30 de diciembre de 2026  
**Responsable:** Jefe de Proyecto (JP) del proyecto  
**VPS base:** `/home/ubuntu/vps-config/` (única fuente de verdad de puertos, servicios y credenciales)

---

## 1. Alcance del modelo de amenazas

### 1.1 Sistema en scope
- API REST de FastAPI (puerto 4100 en 127.0.0.1)
- Base de datos SQLite (PoC) / PostgreSQL (producción)
- Redis (cola de trabajos)
- Adaptadores de IA (Nano Banana API, WanGP, modelos locales)
- Almacenamiento de archivos (imágenes, vídeos, audio)
- Clientes (usuarios finales vía túnel SSH)

### 1.2 Fuera de scope
- Proveedores de GPU externos (Vultr, RunPod, Modal) — gestionados por ellos
- Google AI Studio API — gestionada por Google
- Red de comunicación entre VPS y proveedores GPU (infraestructura de red del proveedor)

---

## 2. Modelo de amenazas PASTA

### 2.1 Definición de objetivos de negocio
1. Permitir a usuarios generar cortos animados con IA de forma segura
2. Proteger personajes, escenas, guiones y generaciones de acceso no autorizado
3. Mantener confidencialidad de API keys y credenciales
4. Garantizar integridad de imágenes, vídeos y audio generados
5. Disponibilidad del servicio para usuarios autorizados

### 2.2 Definición de superficie de ataque

| Componente | Vectores de ataque potenciales |
|------------|-------------------------------|
| API REST (FastAPI) | Inyección de prompts, path traversal, autenticación bypass, rate limiting bypass |
| Base de datos | Inyección SQL, acceso no autorizado a datos, exposición de metadatos |
| Almacenamiento de archivos | Path traversal, subida de archivos maliciosos, exposición de archivos privados |
| Adaptadores de IA | Inyección de prompts, envenenamiento de modelos, exposición de API keys |
| Red | Interceptación de tráfico, ataque de intermediario (MitM) |
| Usuario final | Robo de credenciales, ingeniería social, uso malicioso de la plataforma |

---

## 3. Modelo de amenazas STRIDE

### 3.1 Spoofing (Suplantación de identidad)

| Amenaza | Descripción | Impacto | Probabilidad | Mitigación |
|----------|-------------|---------|--------------|------------|
| S1 | Suplantación de usuario mediante API Key robada | Acceso no autorizado a personajes, escenas, generaciones de otro usuario | Alta | Timing-safe comparación de API keys, rotación de claves, logging de auditoría |
| S2 | Suplantación de servidor GPU o adaptador de IA | Respuesta de generación falsa, datos corruptos | Media | Validar certificados TLS, verificar firmas de modelos si están disponibles |
| S3 | Suplantación de usuario mediante sesion hijacking | Acceso no autorizado a sesiones activas | Media | Tokens de sesión con expiración, invalidación en logout |

### 3.2 Tampering (Alteración de datos)

| Amenaza | Descripción | Impacto | Probabilidad | Mitigación |
|----------|-------------|---------|--------------|------------|
| T1 | Alteración de prompts enviados a modelos de IA | Generación de contenido no deseado, inyección de instrucciones (prompt injection) | Alta | Validación de entrada, filtrado de prompts, lista de términos prohibidos |
| T2 | Alteración de imágenes de referencia subidas | Inyección de contenido malicioso en imágenes de referencia | Media | Validar tipo MIME, escanear imágenes, limitar tamaño |
| T3 | Alteración de base de datos (personajes, escenas, planos) | Corrupción de datos, eliminación de trabajos, modificación de configuraciones | Alta | Validación de entrada, transacciones ACID, copias de seguridad regulares |
| T4 | Alteración de archivos generados (imágenes, vídeos, audio) | Distribución de contenido modificado o malicioso | Media | Hash SHA-256 de archivos generados, verificación de integridad al descargar |

### 3.3 Repudiation (Negación de acción)

| Amenaza | Descripción | Impacto | Probabilidad | Mitigación |
|----------|-------------|---------|--------------|------------|
| R1 | Usuario niega haber generado una imagen o vídeo | Dificultad para atribuir responsabilidad por contenido generado | Media | Logging de auditoría con timestamp, usuario, IP, acción realizada |
| R2 | Usuario niega haber solicitado una generación de vídeo | Disputa sobre costes o uso de recursos | Media | Logging de trabajos con timestamp, usuario, modelo usado, coste estimado |
| R3 | Usuario niega haber modificado un personaje o escenario | Disputa sobre propiedad de activos | Baja | Logging de cambios en personajes, escenas, versiones de imágenes de referencia |

### 3.4 Information Disclosure (Divulgación de información)

| Amenaza | Descripción | Impacto | Probabilidad | Mitigación |
|----------|-------------|---------|--------------|------------|
| ID1 | Exposición de API keys en logs, errores o respuestas | Acceso no autorizado a la API por terceros | Alta | No registrar API keys en logs, sanitizar mensajes de error, no devolver claves en respuestas |
| ID2 | Exposición de rutas internas en mensajes de error | Exposición de estructura interna del sistema | Media | Mensajes de error genéricos, no exponer rutas internas ni stack traces |
| ID3 | Exposición de metadatos de imágenes generadas | Exposición de información sobre personajes, escenarios, usuarios | Baja | Revisar metadatos EXIF de imágenes generadas, eliminar metadatos sensibles |
| ID4 | Exposición de rutas de archivos en respuestas de API | Exposición de estructura interna del sistema de archivos | Baja | No devolver rutas absolutas en respuestas de API, usar identificadores opacos |

### 3.5 Denial of Service (Denegación de servicio)

| Amenaza | Descripción | Impacto | Probabilidad | Mitigación |
|----------|-------------|---------|--------------|------------|
| DoS1 | Ataque de denegación de servicio a la API (múltiples peticiones) | Servicio no disponible para usuarios legítimos | Alta | Rate limiting (100 req/min por API Key), colas de trabajo con prioridad, timeouts |
| DoS2 | Generación de demasiados planos o cortos simultáneos | Agotamiento de recursos de GPU, cola saturada | Alta | Límite de trabajos concurrentes por usuario, cola de prioridad, apagado automático de GPU |
| DoS3 | Subida de archivos de referencia muy grandes | Agotamiento de almacenamiento, lentitud en procesamiento | Media | Límite de tamaño de archivo (ej. 10 MB), validación de tipo MIME, limpieza automática de temporales |
| DoS4 | Agotamiento de cuota de API externa (Nano Banana) | No se pueden generar imágenes de referencia | Media | Modelo local de imagen como alternativa, monitoreo de cuota, alertas |

### 3.6 Elevation of Privilege (Elevación de privilegios)

| Amenaza | Descripción | Impacto | Probabilidad | Mitigación |
|----------|-------------|---------|--------------|------------|
| E1 | Usuario no autenticado accede a endpoints restringidos | Acceso no autorizado a personajes, escenas, generaciones de otros usuarios | Alta | Validación de API Key en cada endpoint, autorización por recurso |
| E2 | Usuario accede a personajes o escenas de otro usuario | Acceso no autorizado a datos de otros usuarios | Alta | Validar propiedad del recurso en cada operación (usuario_id en cada consulta) |
| E3 | Usuario ejecuta comandos mediante inyección en prompts | Ejecución de código arbitrario en el servidor de IA | Alta | Validación de entrada, filtrado de prompts, lista de términos prohibidos, sandboxing |
| E4 | Usuario accede a archivos fuera del directorio de almacenamiento | Acceso a archivos del sistema, credenciales, código fuente | Alta | Validación de rutas, bloqueo de `..`, rutas absolutas, enlaces simbólicos, sandboxing de subida de archivos |

---

## 4. Matriz de riesgos

| ID | Amenaza | Categoría | Impacto | Probabilidad | Nivel de riesgo | Mitigación prioritaria |
|----|---------|-----------|---------|--------------|-----------------|------------------------|
| S1 | Suplantación de usuario mediante API Key robada | Spoofing | Alta | Alta | **Crítico** | Timing-safe comparación, rotación de claves, logging de auditoría |
| T1 | Alteración de prompts enviados a modelos de IA | Tampering | Alta | Alta | **Crítico** | Validación de entrada, filtrado de prompts, lista de términos prohibidos |
| E1 | Usuario no autenticado accede a endpoints restringidos | Elevation of Privilege | Alta | Alta | **Crítico** | Validación de API Key en cada endpoint, autorización por recurso |
| E3 | Ejecución de comandos mediante inyección en prompts | Elevation of Privilege | Alta | Alta | **Crítico** | Validación de entrada, filtrado de prompts, sandboxing |
| ID1 | Exposición de API keys en logs, errores o respuestas | Information Disclosure | Alta | Alta | **Crítico** | No registrar API keys en logs, sanitizar mensajes de error |
| T3 | Alteración de base de datos (personajes, escenas, generaciones) | Tampering | Alta | Media | **Alto** | Validación de entrada, transacciones ACID, copias de seguridad regulares |
| B3 | Coste de GPU cloud demasiado alto | Negocio | Alto | Alta | **Alto** | Medir coste por corto en el prototipo; optimizar con modelos locales, cuántificación y apagado automático de GPU |
| B2 | Licencias de modelos no permiten uso comercial | Legal | Alto | Media | **Alto** | Verificar licencias antes de usar comercialmente; priorizar modelos con licencia permisiva |
| D1 | Clave foránea circular `characters ↔ voices` | Arquitectura | Media | Alta | **Alto** | Romper la clave foránea circular, hacer `voice_id` nullable en `characters` o crear primero personaje, luego voz |
| D2 | Interfaz de adaptadores no unificada | Arquitectura | Media | Alta | **Alto** | Unificar interfaz de adaptadores o documentar explícitamente las diferencias |
| D3 | Falta tabla de API keys / usuarios | Arquitectura | Alta | Alta | **Alto** | Crear tabla `api_keys` con relación usuario-recurso |
| D4 | Falta relación shorts → shots | Arquitectura | Media | Alta | **Medio** | Añadir tabla intermedia `short_shots` (short_id, shot_id, order) o campo `short_id` en `shots` |
| D5 | Puerto de base de datos no definido en el VPS | Infraestructura | Media | Media | **Medio** | Definir puerto de PostgreSQL para carbajones en `vps-config/HOWTO-VPS-CONFIG.md` o usar SQLite para el PoC |
| D6 | Puerto 8000 posible conflicto con Taiga | Infraestructura | Media | Media | **Medio** | Verificar y documentar el puerto real; usar 4100 para la API de carbajones |
| B2 | Licencias de modelos no permiten uso comercial | Legal | Alto | Media | **Alto** | Verificar licencias antes de usar comercialmente; priorizar modelos con licencia permisiva |

---

## 4.1 Matriz de calor (Heat Map)

```
Impacto
  Alta   |   .   .   .   S1  T1  E1  E3  ID1
         |   .   .   .   D1  D2  D3  B3  B2
  Media  |   .   .   D4  D5  D6  B1  T3
         |   .   .   .   .   .   .   B4
  Baja   |   .   .   .   .   .   .   .
         +------------------------------------
           Baja   Media     Alta     Probabilidad
```

---

## 5. Medidas de mitigación prioritarias

| Prioridad | Acción | Responsable | Plazo |
|-----------|--------|-------------|-------|
| P0 | Implementar autenticación X-API-Key con comparación segura (timing-safe) | Desarrollo | Antes de exponer la API |
| P0 | Implementar rate limiting (100 req/min por API Key) | Desarrollo | Antes de exponer la API |
| P0 | Implementar validación de entrada estricta en todos los endpoints | Desarrollo | Antes de exponer la API |
| P0 | Implementar sanitización de nombres de archivo y rutas (bloqueo de path traversal) | Desarrollo | Antes de subir imágenes de referencia |
| P0 | Ejecutar herramientas de seguridad: Semgrep, Gitleaks, Trivy | Seguridad | Antes de pasar a producción |
| P0 | Entregar Threat Model PASTA/STRIDE | Seguridad | Ya entregado (este documento) |
| P1 | Configurar logging de auditoría (quién, qué, cuándo, qué generó) | Desarrollo | Antes de exponer la API |
| P1 | Añadir cabeceras de seguridad (X-Content-Type-Options, X-Frame-Options, CSP) | Desarrollo | Antes de exponer la API |
| P1 | Corregir Dockerfile: usuario no-root, binding a 127.0.0.1, imágenes pinnadas | DevOps | Antes de desplegar en producción |
| P2 | Implementar caché de respuestas de API para reducir llamadas repetidas | Desarrollo | Después del lanzamiento inicial |
| P2 | Implementar circuito de interrupción (circuit breaker) para servicios de IA externos | Desarrollo | Después del lanzamiento inicial |

---

## 6. RESTRICCIONES Y GUARDRAILS (verificables SÍ/NO)

| # | Restricción | Verificación | SÍ / NO |
|---|-------------|--------------|---------|
| TM-1 | Todo en 127.0.0.1 en el PoC. Ningún servicio expuesto a internet. | Ningún servicio expuesto a internet sin túnel SSH. | [ ] |
| TM-2 | No exponer puertos a internet. Solo túneles SSH para acceso externo. | UFW con política deny por defecto, solo SSH permitido. | [ ] |
| TM-3 | No hardcodear secretos. Uso de variables de entorno o `.env` con permisos 600. | `.env` con permisos 600, no hay secretos en el código. | [ ] |
| TM-4 | Autenticación por API Key en cada endpoint. | Cada endpoint valida la API Key antes de procesar. | [ ] |
| TM-5 | Rate limiting implementado (100 req/min por API Key). | Middleware de rate limiting activo y probado. | [ ] |
| TM-6 | Validación de entrada en todos los endpoints (incluyendo prompts). | Validación de entrada con Pydantic o similar en todos los endpoints. | [ ] |
| TM-7 | Sanitización de nombres de archivo y rutas (bloqueo de path traversal). | No se permiten rutas con `..`, rutas absolutas, enlaces simbólicos. | [ ] |
| TM-8 | Logging de auditoría (quién, qué, cuándo, qué generó, qué descargó). | Logs de auditoría con timestamp, usuario, IP, acción, recurso. | [ ] |
| TM-9 | Cabeceras de seguridad (X-Content-Type-Options, X-Frame-Options, CSP). | Cabeceras presentes en todas las respuestas HTTP. | [ ] |
| TM-10 | Threat Model PASTA/STRIDE entregado y revisado. | Este documento está completo y revisado. | [ ] |
| TM-11 | Ejecución de herramientas de seguridad (Semgrep, Gitleaks, Trivy, Nuclei). | Herramientas ejecutadas y resultados documentados. | [ ] |
| TM-12 | No hay secretos hardcodeados en el código. | Búsqueda con Gitleaks no encuentra secretos en el código. | [ ] |

---

## 7. Próximo subagente recomendado

**Se recomienda lanzar el subagente de seguridad-review para revisar la implementación de autenticación, rate limiting, sanitización de entradas y logging de auditoría una vez que se implemente el código.**

---

**Fin del documento. No se ha escrito código de producto.**