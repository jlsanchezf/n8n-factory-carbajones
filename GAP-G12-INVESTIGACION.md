# GAP G12 — Investigación: Portabilidad del entorno entre proveedores GPU (Vultr, RunPod, Modal, servidor propio)

**Proyecto:** carbajones (PoC, micro, prospectivo, sin Taiga)  
**Gap:** G12 — No se ha probado la portabilidad del entorno entre proveedores GPU (Vultr, RunPod, servidor propio). El proyecto exige independencia de proveedor de infraestructura.  
**Objetivo del proyecto:** Generar cortos animados de 90 segundos con IA, movimiento real de personajes, voces sincronizadas y cámara.  
**Principio fundamental:** La aplicación, los datos, los prompts, los modelos y los activos deben mantenerse independientes del proveedor de infraestructura (Vultr, RunPod, Modal u otro). Los proveedores externos son únicamente infraestructura de ejecución.  
**Requisito:** Debe poder trasladarse a otro proveedor GPU o servidor propio sin reconstruir el proyecto.  
**Autor:** Subagente experto en infraestructura GPU cloud y arquitectura de sistemas portables  
**Fecha:** 31 de diciembre de 2026  
**Estado:** Documentación de investigación. No se ha escrito código de producto.

---

## 1. Contexto del GAP

El gap G12 plantea que, aunque la arquitectura del proyecto declara el principio de independencia de proveedores (ver HLD.md, LLD.md, GOBERNANZA-ESCALABILIDAD.md y ALCANCE-REQUISITOS.md MH9/NS2), **nunca se ha probado efectivamente trasladar el entorno de un proveedor GPU a otro** (Vultr, RunPod, servidor propio, o Modal). El cliente exige que la independencia de proveedor no sea solo una intención de diseño, sino una propiedad verificable del sistema.

Este documento investiga:
1. Qué elementos son necesarios para que un sistema de generación de IA sea portable entre proveedores GPU.
2. Qué componentes de la arquitectura de carbajones son portables y cuáles podrían acoplarse a un proveedor específico.
3. Qué herramientas (Docker, Kubernetes, Terraform, Ansible) facilitan la portabilidad entre proveedores GPU.
4. Qué costo tiene cambiar de proveedor GPU una vez desplegado el sistema.
5. Si es viable mantener la independencia de proveedor para un proyecto de generación de vídeo con IA.

---

## 2. Elementos necesarios para que un sistema de generación de IA sea portable entre proveedores GPU

Para que un entorno de generación de IA (especialmente vídeo con modelos pesados como Wan 2.2) sea portable entre Vultr, RunPod, un servidor propio o Modal, deben cumplirse los siguientes elementos:

| # | Elemento necesario | Qué garantiza | Por qué es crítico para portabilidad |
|---|--------------------|---------------|--------------------------------------|
| E1 | **Contenedores Docker** de la aplicación, workers y adaptadores | La misma imagen de contenedor se ejecuta en cualquier host con Docker + NVIDIA Container Toolkit | Elimina problemas de "funciona en mi máquina" y de dependencias del sistema operativo del proveedor |
| E2 | **Capa de adaptadores de modelo** (interfaz común) entre la aplicación y el motor de IA | La aplicación principal no llama directamente a SDKs de proveedores ni a APIs propietarias sin abstracción | Evita vendor lock-in en el código; cambiar de proveedor solo requiere cambiar la implementación del adaptador y la URL de conexión |
| E3 | **Configuración 100 % por variables de entorno / `.env`** | Puertos, URLs, claves, tipos de GPU, rutas de almacenamiento son configurables sin tocar el código | Permite reconfigurar el sistema para otro proveedor solo editando el `.env` |
| E4 | **Almacenamiento separado del cómputo** (volúmenes persistentes o S3-compatible) | Modelos, checkpoints, LoRA, referencias, prompts, generaciones y metadatos viven fuera de la instancia GPU | Los datos viajan con el proyecto; al cambiar de proveedor solo hay que montar/restaurar el volumen, no reconstruir nada |
| E5 | **Comunicación por API HTTP/REST genérica** (no SDK propietario) | El backend se habla con el servidor GPU mediante `WANGI_URL` y peticiones HTTP estándares | Cualquier proveedor que exponga una HTTP endpoint es usable; no depende de librerías específicas de Vultr/RunPod/Modal |
| E6 | **Infraestructura como código (IaC)** reproducible | Scripts de Terraform/Ansible/install.sh que despliegan CUDA, Docker, contenedores y redes en cualquier VM | El nuevo proveedor se despliega ejecutando los mismos scripts, sin configuración manual a mano |
| E7 | **Base de datos portable** (SQLite en PoC, PostgreSQL con migraciones Alembic en producción) | El esquema y los datos se exportan/importan sin reescribir la capa de datos | El historial de trabajos, personajes y cortos se conserva al mudar de proveedor |
| E8 | **Denominador común de hardware**: CUDA / NVIDIA | Todas las instancias GPU objetivo usan GPUs NVIDIA con CUDA | Vultr, RunPod y la mayoría de servidores propios ofrecen NVIDIA. Modal también, pero bajo su propio modelo serverless (ver sección 3) |
| E9 | **Imagen de contenedor con CUDA pinned pero portable** (ej. `nvidia/cuda:12.x-base-ubuntu22.04`) | El contenedor lleva el runtime de CUDA necesario sin depender de la imagen de máquina del proveedor | El entorno de ejecución es idéntico en Vultr, RunPod o servidor propio |
| E10 | **Procedimiento de migración documentado y probado** | Pasos: exportar BD, empaquetar volúmenes, levantar IaC en destino, repoint de `WANGI_URL`, health checks, prueba de generación | Sin una prueba real, la portabilidad sigue siendo una afirmación no verificada (esto es exactamente el gap G12) |

**Conclusión de esta sección:** La portabilidad no es una propiedad del hardware, sino de la arquitectura (adaptadores + contenedores + configuración externa + datos separados) y de contar con un procedimiento de migración probado.

---

## 3. Componentes de la arquitectura de carbajones: ¿portables o acoplados a proveedor?

La arquitectura ya define capas separadas (presentación, aplicación, orquestación, adaptadores de IA, infraestructura, postproducción) y el servidor GPU está excluido del `docker-compose.yml` para preservar la independencia (ver ANALISIS_TECNICO.md sección 6). El análisis por componente es:

### 3.1 Componentes portables (bajo acoplamiento)

| Componente | Tecnología | Grado de portabilidad | Observaciones |
|------------|------------|----------------------|---------------|
| Backend API (FastAPI + Python) | Python 3.11, FastAPI, SQLAlchemy, Pydantic | **Alta** | Código puro Python, sin dependencias de proveedor. Se ejecuta en cualquier contenedor Linux. |
| Capa de adaptadores de IA (`ModelAdapter` base + implementaciones) | Python, interfaces comunes | **Alta** | Diseñados para ser intercambiables. La aplicación solo conoce la interfaz, no el proveedor subyacente. |
| Gestor de trabajos (Celery + Redis) | Celery, Redis | **Alta** | Estándar de Python, proveedor-agnóstico. Redis corre en contenedor aparte. |
| Ensamblaje y postproducción (FFmpeg) | FFmpeg, CPU local | **Alta** | FFmpeg es portable y no requiere GPU. |
| Base de datos | SQLite (PoC) / PostgreSQL (producción) + Alembic | **Alta** | Esquema definido; export/import de datos sencillo. |
| Prompts, personajes, escenarios, voces, guiones, metadatos | JSON / archivos de texto / rutas en filesystem | **Alta** | Propiedad del proyecto, independientes del proveedor (principio de propiedad de activos). |
| Almacenamiento de archivos (`/storage`) | Directorio local o S3-compatible (MinIO) | **Alta** | Volúmenes montados; se mueven con el proyecto. |
| Dockerfile + docker-compose.yml | Docker, Docker Compose | **Alta** | Misma definición de servicios en cualquier host con Docker. |
| Variables de entorno (`.env`) | python-dotenv, pydantic-settings | **Alta** | Toda la configuración de proveedor vive aquí (URL de WanGP, tipo de GPU, claves). |
| CLI de gestión | Python `cli.py` | **Alta** | Sin dependencia de proveedor. |

### 3.2 Componentes semi-portables (acoplamiento leve, configurable)

| Componente | Tecnología | Grado de portabilidad | Observaciones |
|------------|------------|----------------------|---------------|
| `VideoAdapter` / `WanGPAdapter` | Comunicación con WanGP en servidor GPU remoto | **Media-Alta** | La lógica del adaptador es portable, pero la URL de endpoint (`WANGI_URL`), la autenticación y el formato de petición/respuesta de WanGP dependen de cómo WanGP se exponga en cada proveedor. Cambiar de proveedor puede exigir ajustar el adaptador si WanGP se ofrece como servicio gestionado con API distinta en cada uno. |
| Pesos de modelos (Wan 2.2, Qwen-Image, FLUX, etc.) | Hugging Face, volumes persistentes | **Media** | Los modelos son portable en principio, pero son decenas de GB. Descargarlos de nuevo en cada proveedor implica tiempo y ancho de banda. Algunas versiones cuantificadas o LoRAs pueden estar ligadas a una herramienta de cuantificación específica. |
| Tipo de GPU objetivo (`GPU_TYPE` env var) | RTX 4090, A100, L40S, H100 | **Media** | Configurable por variable de entorno, pero no todos los proveedores ofrecen los mismos modelos de GPU. Puede requerir ajustar parámetros de cuantificación/offloading según VRAM disponible. |

### 3.3 Componentes con riesgo de acoplamiento a proveedor (atención requerida)

| Componente | Tecnología | Riesgo de acoplamiento | Observaciones |
|------------|------------|------------------------|---------------|
| **Modal** | Plataforma serverless de Modal (decoradores `@app.function`, `modal.Image`, `modal.App`) | **Alto** | Modal no es "solo infraestructura": es una plataforma con su propio modelo de programación y SDK propietario. Ejecutar carbajones en Modal exigiría reescribir puntos de entrada (workers, API) a la API de Modal. Esto viola el principio de independencia si Modal se elige como proveedor destino sin una capa de abstracción adicional. |
| APIs gestionadas de vídeo (fal.ai, Replicate, Alibaba Model Studio) | HTTP API propietaria por proveedor | **Medio-Alto** | Fáciles de usar pero cada una tiene endpoint, formato de payload y autenticación distintos. Requieren adaptador dedicado por proveedor y generan lock-in de API. |
| SDKs directos de proveedor (vultr-sdk, runpod-python, modal client) | Librerías oficiales de proveedor | **Alto (si se usan en la app)** | Deben quedar fuera de la aplicación principal. Solo permitidos dentro de scripts de IaC o de despliegue, nunca en el código de negocio o adaptadores de modelo. |
| Redes, SSH keys, firewall, VPC por proveedor | UFW, security groups de cada cloud | **Medio** | Asunto operativo gestionado por IaC (Terraform/Ansible), no por la aplicación. No afecta a la portabilidad del código, pero sí al procedimiento de despliegue. |

**Conclusión de esta sección:** La arquitectura de carbajones está bien diseñada para la portabilidad (adaptadores, contenedores, configuración por `.env`, servidor GPU separado). Los únicos puntos de atención son: (a) el adaptador de vídeo/WanGP, que puede necesitar ajustes menores al cambiar de proveedor si WanGP se expone de forma distinta; y (b) **Modal**, que por ser plataforma serverless propietaria no es directamente portable sin adaptación adicional.

---

## 4. Herramientas que facilitan la portabilidad entre proveedores GPU

### Docker
- **Qué hace:** Empaqueta la aplicación, workers, dependencias Python, FFmpeg y runtime CUDA en una imagen inmutable.
- **Aporte a la portabilidad:** La misma imagen `carbajones-api` y `carbajones-worker` corre en Vultr, RunPod o un servidor propio sin cambios de código. Es la base mínima indispensable.
- **Nivel de esfuerzo:** Bajo. Ya definido en ANALISIS_TECNICO.md (Dockerfile y docker-compose.yml).
- **Adecuación para carbajones:** Muy alta. Es el estándar para este tipo de PoC micro.

### Docker Compose
- **Qué hace:** Define servicios multicontenedor (API, Redis, worker) en un único archivo declarativo y los levanta con `docker compose up`.
- **Aporte a la portabilidad:** Todo el entorno de gestión se reproduce con un comando en cualquier host Linux con Docker.
- **Nivel de esfuerzo:** Bajo.
- **Adecuación para carbajones:** Alta para despliegue single-node en VM (Vultr, RunPod, servidor propio). No gestiona el servidor GPU remoto (WanGP), que se despliega aparte por diseño.

### Kubernetes (K8s)
- **Qué hace:** Orquestación de contenedores a escala multinodo, con programación de GPU mediante device plugins de NVIDIA.
- **Aporte a la portabilidad:** Abstrae la infraestructura subyacente; en teoría se puede mover de un cloud a otro si ambos son Kubernetes.
- **Nivel de esfuerzo:** Muy alto. Complejidad operativa desproporcionada para un proyecto micro/prospectivo con presupuesto GPU de 200 €/mes.
- **Adecuación para carbajones:** Baja/desaconsejada en esta fase. Sobreingeniería. Solo justificable si el proyecto escala a decenas de nodos GPU, lo cual no es el caso actual.

### Terraform
- **Qué hace:** Aprovisiona infraestructura (instancias GPU, volúmenes, redes, SSH keys, firewalls) mediante HCL, con proveedores para Vultr, RunPod, Hetzner, AWS, etc.
- **Aporte a la portabilidad:** Permite levantar el mismo entorno de cómputo en distintos proveedores ejecutando los mismos módulos (con ajustes de recursos específicos de cada proveedor).
- **Nivel de esfuerzo:** Medio. Requiere mantener módulos por proveedor porque los recursos (tipos de instancia, nombres de GPU) difieren.
- **Adecuación para carbajones:** Alta como complemento de Docker para despliegue en VMs de Vultr, RunPod o servidores propios. No aplica a Modal (plataforma serverless, no VM).

### Ansible
- **Qué hace:** Gestión de configuración: instala CUDA, Docker, NVIDIA Container Toolkit, clona el repositorio, levanta contenedores, aplica `.env`.
- **Aporte a la portabilidad:** Funciona sobre cualquier máquina Linux (VM de Vultr, RunPod o servidor propio) sin depender de APIs de cloud específicas más allá del SSH inicial.
- **Nivel de esfuerzo:** Medio-bajo.
- **Adecuación para carbajones:** Alta para la fase de configuración post-aprovisionamiento, especialmente en servidores propios o VMs donde Terraform no llega dentro del SO.

### Resumen comparativo

| Herramienta | Alcance | Portabilidad entre Vultr / RunPod / propio | Portabilidad hacia Modal | Complejidad para carbajones | Recomendación |
|-------------|---------|-------------------------------------------|--------------------------|----------------------------|---------------|
| Docker | Carga de trabajo | Alta | Alta (si se corre en contenedor, no en serverless nativo) | Baja | Obligatorio |
| Docker Compose | Orquestación single-node | Alta | Baja (Modal no usa compose estándar) | Baja | Obligatorio para gestión |
| Kubernetes | Orquestación multinodo | Alta (entre K8s) | Baja | Muy alta | Descartar en esta fase |
| Terraform | Infraestructura (VMs/redes) | Alta (módulos por proveedor) | N/A (no es VM) | Medio | Recomendado para despliegue |
| Ansible | Configuración SO + contenedores | Alta | N/A | Medio | Recomendado para configuración |

**Conclusión de esta sección:** La combinación **Terraform (aprovisionamiento) + Ansible (configuración) + Docker + Docker Compose (carga de trabajo)** ofrece el mayor grado de portabilidad entre Vultr, RunPod y servidores propios. Modal queda fuera de este conjunto por ser plataforma serverless propietaria; usarla requeriría una ruta de despliegue separada y rompería la independencia pura salvo que se envuelva bajo una capa de abstracción adicional.

---

## 5. Costo de cambiar de proveedor GPU una vez desplegado el sistema

El costo de migración tiene tres dimensiones: monetaria, de tiempo/operativa y de riesgo técnico.

### 5.1 Costo monetario directo

| Concepto | Descripción | Coste estimado (orden de magnitud) |
|----------|-------------|------------------------------------|
| Egreso de datos (data egress) | Descargar modelos, checkpoints, LoRAs, generaciones y referencias del proveedor origen para subirlos al destino. Wan 2.2 + pesos asociados pueden ocupar decenas de GB. | De 0 € (proveedores sin cargo por egress) a varios €/TB. Para carbajones (< 100 GB activos), despreciable a moderado. |
| Diferencia de precio GPU/hora | RTX 4090 en Vultr ~0,38–0,89 €/h; RunPod varía; servidor propio = capex + electricidad. | Variable; puede ahorrar o encarecer según el proveedor destino. |
| Almacenamiento persistente | Volúmenes de modelos y activos en el nuevo proveedor. | ~1–10 €/mes según GB (presupuesto: 100 GB). |
| Tiempo de ingeniería | Horas-hombre para reconfigurar, probar y validar. | El coste más relevante en un equipo reducido. |

### 5.2 Costo de tiempo y operativa (sistema bien diseñado, como carbajones)

Si se respetan los principios de arquitectura actuales (adaptadores, Docker, `.env`, datos separados):

1. Exportar volcados de BD (SQLite/PostgreSQL) y empaquetar `/storage` — minutos.
2. Aprovisionar VM en el nuevo proveedor con Terraform/Ansible — 15–60 min.
3. Instalar CUDA + Docker + NVIDIA Container Toolkit — 10–30 min (Automatizable con Ansible).
4. Levantar contenedores con `docker compose up` y el `.env` del nuevo proveedor — minutos.
5. Restaurar BD y volúmenes — minutos (depende del tamaño de `/storage`).
6. Re-point de `WANGI_URL` y claves en `.env` — minutos.
7. Health checks + prueba de generación de un corto completo — 30–120 min.

**Tiempo total estimado:** entre **2 y 6 horas** para un sistema bien arquitectado y con procedimiento documentado. Puede extenderse a **1–2 días** si hay que ajustar el `VideoAdapter` por diferencias en la API de WanGP del nuevo proveedor, o descargar de nuevo modelos de decenas de GB.

### 5.3 Costo si el sistema está acoplado al proveedor

Si el código usa SDKs directos de Vultr/RunPod/Modal, o si los modelos y datos viven solo en la instancia sin volumen separable:

- Reescritura de adaptadores y puntos de entrada: días a semanas.
- Re-descarga y re-cuantificación de modelos: horas a días.
- Riesgo de datos huérfanos o perdidos: alto.

**Conclusión de esta sección:** Para carbajones, con la arquitectura actual, el costo de cambiar de proveedor es **bajo a moderado** (horas, no semanas), siempre que no se introduzcan SDKs propietarios en la aplicación y se mantengan datos y modelos fuera de la instancia GPU. El mayor costo real es el tiempo de validación y el posible ajuste del `VideoAdapter` si la API de WanGP varía entre proveedores.

---

## 6. Viabilidad de mantener la independencia de proveedor para generación de vídeo con IA

**SÍ es viable**, pero con condiciones y matices importantes:

### 6.1 Factores a favor de la viabilidad en carbajones

1. **Arquitectura ya diseñada para ello:** capas separadas, adaptadores de modelo intercambiables, servidor GPU separado de la gestión, configuración por `.env`, Docker definido (ver HLD/LLD/ANALISIS_TECNICO). El proyecto parte de una base sólida, no de un monolito acoplado.
2. **NVIDIA CUDA como denominador común:** Vultr, RunPod y servidores propios ofrecen GPUs NVIDIA con CUDA, lo que permite usar la misma imagen de contenedor. Los modelos (Wan 2.2, Qwen-Image, FLUX, TTS) son en su mayoría ejecutables sobre CUDA sin cambios de código.
3. **Volumen de trabajo moderado:** presupuesto GPU de 200 €/mes y cortos de 90 segundos. No hay necesidad de escalar a decenas de nodos, lo que hace innecesario Kubernetes y justifica un enfoque simple de VM + Docker.
4. **Propiedad de activos declarada:** prompts, personajes, escenarios, referencias y generaciones son propiedad del proyecto y se almacenan fuera del proveedor (principio de gobernanza).

### 6.2 Límites y condiciones (donde la independencia se debilita)

| Condición | Implicación |
|-----------|-------------|
| **Modal es plataforma, no solo infraestructura** | Usar Modal como proveedor obliga a adoptar su modelo de programación serverless (`modal.App`, `@app.function`, `modal.Image`). Esto rompe la independencia pura a menos que se añada una capa de abstracción adicional. Recomendado: tratar Modal como objetivo de despliegue separado, no como proveedor interchangeable directo. |
| **Data gravity de modelos de vídeo** | Wan 2.2 y modelos asociados ocupan decenas de GB. Cuanto más tiempo se esté en un proveedor, más datos (generaciones, checkpoints, LoRAs) se acumulan allí, encareciendo la salida. Mitigación: versionar y respaldar modelos/activos en un repositorio propio (S3-compatible o servidor propio) independiente del proveedor de cómputo. |
| **API gestionadas de vídeo (fal.ai, Replicate, Alibaba)** | Son el camino más fácil pero generan lock-in de API (endpoints, payloads, autenticación distintos por proveedor). Requieren adaptador dedicado por proveedor. Recomendado para pruebas rápidas, no para producción si se valora la independencia. |
| **WanGP como dependencia externa** | Si WanGP solo se ofrece como servicio gestionado con API distinta por proveedor, el `VideoAdapter` debe ser reimplementado o parametrizado por proveedor. Mitigación: autoalojar WanGP en la instancia GPU (contenedor propio) para que el contrato de API sea siempre el mismo independientemente del proveedor de infraestructura. |
| **NVIDIA-exclusivo** | La arquitectura asume CUDA/NVIDIA. Cambiar a proveedores con GPUs AMD, Intel o TPUs (Google Cloud TPU) exigiría reescribir el stack de inferencia. Esto es aceptable mientras el universo de proveedores objetivo sea NVIDIA-based (Vultr, RunPod, servidores propios con NVIDIA). |

### 6.3 Veredicto de viabilidad

Es **viable y recomendable** mantener la independencia de proveedor para carbajones, dado que:
- Es un proyecto micro/prospectivo con presupuesto reducido (200 €/mes GPU).
- La arquitectura ya incorpora los patrones correctos (adaptadores, contenedores, configuración externa).
- No hay requisitos de escala que justifiquen atarse a una plataforma gestionada (Modal, Kubernetes multicloud).

La condición indispensable es **probar la portabilidad** (desplegar el mismo entorno en dos proveedores distintos, por ejemplo Vultr y un servidor propio o RunPod, y ejecutar un corto completo en cada uno). Hasta que esa prueba se realice, la independencia de proveedor es una intención no verificada —que es exactamente lo que denuncia el gap G12.

---

## 7. Hallazgos (Sí/No con justificación)

| # | Hallazgo | Sí/No | Justificación |
|---|----------|-------|---------------|
| 1 | Un sistema de generación de IA puede ser portable entre proveedores GPU si separa la aplicación del cómputo mediante contenedores, adaptadores de modelo, configuración por variables de entorno y almacenamiento de datos fuera de la instancia GPU. | Sí | Estándar de la industria (12-factor apps, contenedores, infraestructura como código). La arquitectura de carbajones ya contempla estos patrones en HLD, LLD y ANALISIS_TECNICO. |
| 2 | Los componentes de carbajones son mayoritariamente portables: backend API, adaptadores, Celery+Redis, FFmpeg, base de datos, Docker Compose, `.env` y `/storage`. | Sí | Verificado en sección 3. Ninguno depende directamente de SDKs de Vultr, RunPod o Modal en el código de producto (diseño actual). |
| 3 | El `VideoAdapter`/WanGP y los tipos de GPU presentan acoplamiento leve configurable; Modal y las APIs gestionadas de vídeo presentan acoplamiento fuerte si se usan sin abstracción. | Parcial | El adaptador de vídeo puede necesitar ajustes al cambiar de proveedor si la API de WanGP varía. Modal requiere reescritura de puntos de entrada por ser plataforma serverless propietaria. |
| 4 | Docker + Docker Compose son suficientes para portar la carga de trabajo entre Vultr, RunPod y servidores propios; Terraform y Ansible añaden portabilidad de infraestructura y configuración; Kubernetes es sobreingeniería para esta fase. | Sí | Coherente con el perfil micro/prospectivo y presupuesto de 200 €/mes GPU de carbajones. |
| 5 | El costo de cambiar de proveedor una vez desplegado es bajo a moderado (horas, no semanas) si se respetan los principios de arquitectura actuales; se vuelve alto si hay SDKs propietarios en la aplicación o datos atrapados en la instancia. | Sí | Basado en el procedimiento de migración estimado (sección 5) y en la arquitectura ya desacoplada. |
| 6 | Es viable mantener la independencia de proveedor para un proyecto de generación de vídeo con IA como carbajones, condicionado a: (a) no usar Modal sin capa de abstracción, (b) autoalojar o estandarizar WanGP, (c) respaldar modelos y activos fuera del proveedor de cómputo, y (d) probar la migración efectivamente. | Sí | Veredicto de la sección 6. La independencia es técnicamente factible y económicamente sensata para el escala del proyecto. |
| 7 | El gap G12 (portabilidad no probada) sigue abierto: declarar independencia en la arquitectura no equivale a haberla verificado. | Sí | El proyecto nunca ha desplegado el mismo entorno en dos proveedores GPU distintos ni ejecutado un corto completo tras una migración. |

---

## 8. Recomendación

**PROCEDER — con condiciones.**

La brecha G12 no es un bloqueante arquitectónico, sino un **bloqueante de validación**: la arquitectura ya está diseñada para la independencia de proveedor, pero nunca se ha probado el traslado efectivo entre proveedores GPU.

Pasos inmediatos recomendados:

1. **Mantener el diseño actual:** adaptadores de modelo, servidor GPU separado, configuración por `.env`, Docker + Docker Compose, datos fuera de la instancia. No introducir SDKs de proveedor (vultr-sdk, runpod-python, modal client) en la aplicación ni en los adaptadores.
2. **Estandarizar el despliegue de WanGP:** autoalojar WanGP en contenedor dentro de la instancia GPU para que el contrato de API (`WANGI_URL`) sea idéntico en Vultr, RunPod o servidor propio. Evitar depender de WanGP como servicio gestionado con API distinta por proveedor.
3. **Definir e ejecutar una prueba de portabilidad:** desplegar el mismo entorno (API + worker + Redis + contenedores) en dos proveedores distintos (por ejemplo, una VM de Vultr y un servidor propio, o RunPod), restaurar BD y `/storage`, re-point de `WANGI_URL`, y generar un corto completo (90 segundos, ~18 clips) en cada uno. Documentar tiempos y problemas.
4. **Tratar Modal con cautela:** si se considera Modal, hacerlo como ruta de despliegue separada con una capa de abstracción adicional, no como proveedor interchangeable directo bajo el mismo código.
5. **Versionar y respaldar modelos y activos:** guardar pesos de Wan 2.2, LoRAs, prompts y referencias en un repositorio propio (S3-compatible o servidor propio) independiente del proveedor de cómputo, para reducir data gravity.
6. **Cerrar el gap G12 solo tras la prueba exitosa:** considerar el gap resuelto únicamente cuando exista evidencia documental de que el entorno se trasladó de un proveedor a otro sin reconstruir el proyecto.

Alternativa no recomendada: atarse a una API gestionada de vídeo (fal.ai, Replicate, Alibaba) como motor principal, ya que ofrecería la menor fricción operativa a cambio del mayor lock-in y contradice el principio fundamental del proyecto.

---

## 9. Riesgos

| Riesgo | Descripción | Impacto | Probabilidad | Mitigación |
|--------|-------------|---------|--------------|------------|
| R1 | Lock-in por Modal/serverless | Usar Modal obliga a reescribir puntos de entrada (workers, API) con su SDK propietario, rompiendo la independencia. | Alto | Media | No usar Modal como proveedor directo; si se usa, envolver bajo capa de abstracción adicional y mantener la ruta Docker como ruta principal. |
| R2 | Data gravity de modelos y activos | Decenas de GB de modelos (Wan 2.2) y generaciones acumuladas encarecen y complican la salida de un proveedor. | Medio | Alta | Respaldo y versionado de modelos/activos en repositorio propio independiente del proveedor de cómputo. |
| R3 | API de WanGP variable por proveedor | Si WanGP se ofrece como servicio gestionado con API distinta en cada proveedor, el `VideoAdapter` requiere ajustes en cada migración. | Medio | Media | Autoalojar WanGP en contenedor en la instancia GPU; mantener el contrato HTTP estable. |
| R4 | Dependencia de NVIDIA/CUDA | La arquitectura asume GPUs NVIDIA; moverse a proveedores con AMD/Intel/TPU exige reescribir el stack de inferencia. | Medio | Baja | Limitar el universo de proveedores objetivo a NVIDIA-based (Vultr, RunPod, servidores propios con NVIDIA). |
| R5 | Coste de egress y transferencia | Mover modelos y generaciones entre proveedores puede tener coste de ancho de banda y tiempo de descarga/subida. | Bajo | Media | Mantener el volumen de activos bajo control (< 100 GB) y preferir proveedores sin cargo por egress. |
| R6 | Portabilidad no probada (gap G12 abierto) | Declarar independencia sin haberla verificado da falsa seguridad; una migración real puede revelar acoplamientos ocultos. | Medio | Alta | Ejecutar la prueba de portabilidad descrita en la sección 8 antes de dar el gap como cerrado. |
| R7 | Desajuste de VRAM y cuantificación | Diferentes proveedores ofrecen distintos modelos de GPU (RTX 4090 vs A100 vs L40S); los parámetros de cuantificación/offloading pueden requerir reajuste. | Bajo | Media | Parametrizar tipo de GPU y cuantificación por `.env`; validar en cada proveedor destino durante la prueba de portabilidad. |

---

## 10. Próximo subagente recomendado

**Subagente: DevOps / Cloud Architect especializado en infraestructura GPU y portabilidad (infraestructura como código, contenedores, despliegue en Vultr/RunPod/servidor propio).**

Justificación: Tras confirmar que la arquitectura de carbajones es técnicamente apta para la independencia de proveedor, el siguiente paso es materializar y probar esa portabilidad. Este subagente debe:

1. Diseñar los scripts de aprovisionamiento (Terraform) y configuración (Ansible) para levantar una VM con GPU, CUDA, Docker y NVIDIA Container Toolkit en Vultr y/o RunPod.
2. Ejecutar la prueba de portabilidad: desplegar el mismo entorno Docker Compose en dos proveedores GPU distintos, restaurar BD y `/storage`, re-point de `WANGI_URL`, y generar un corto completo en cada uno.
3. Documentar el procedimiento de migración paso a paso y los tiempos reales (costo de cambio de proveedor).
4. Validar que no hay SDKs de proveedor filtrados en la aplicación ni en los adaptadores (auditoría de acoplamiento).
5. Emitir un veredicto SÍ/NO sobre si el gap G12 queda cerrado, y si no, lista de acoplamientos residuales a corregir.

Este subagente debe ejecutarse **antes** de cualquier decisión de contratación de GPU a escala o de elección de proveedor definitivo, y su resultado debe traducirse en tareas con checkbox en el `TODO.md` del proyecto.

---

## 11. Fuentes consultadas

- HLD.md, LLD.md, ANALISIS_TECNICO.md, GOBERNANZA-ESCALABILIDAD.md, ALCANCE-REQUISITOS.md, MAPA-PREGUNTAS-ABIERTAS.md, PROMPT_MAESTRO.md — Proyecto carbajones (architectura, gobernanza, stack, requerimientos de independencia de proveedor).
- ANALISIS-GAPS-EQUIPO.md — Definición del gap G12 y su clasificación (Medio/Media).
- GAP-G1-INVESTIGACION.md, GAP-G11-INVESTIGACION.md — Formato y contexto de los GAP del proyecto.
- Docker documentation: imágenes `nvidia/cuda`, NVIDIA Container Toolkit, Docker Compose multi-servicio.
- Terraform: proveedores Vultr, RunPod, Hetzner para aprovisionamiento de instancias GPU.
- Ansible: gestión de configuración sobre VMs Linux (CUDA, Docker, contenedores).
- 12-Factor App methodology: configuración por variables de entorno, separación de código/configuración/infraestructura, servicios como procesos adjuntos.
- NVIDIA CUDA y contenedores: denominador común de cómputo GPU entre Vultr, RunPod y servidores propios con NVIDIA.
- Documentación de Modal: plataforma serverless con modelo de programación propietario (`modal.App`, `@app.function`).

---

**Fin del documento. No se ha escrito código de producto.**
