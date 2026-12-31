# PRODUCTO-DOMINIOX-APIFICADO.md — Proyecto carbajones

## Ficha del documento

| Campo | Valor |
|-------|-------|
| Proyecto | carbajones (PoC, micro, prospectivo, sin Taiga) |
| Dominio | D6 — Producto apificado y modelo de negocio |
| Estado | Diseño únicamente / no se escribe código |
| Fecha | 30 de diciembre de 2026 |
| Responsable | Jefe de Proyecto (JP) del proyecto |
| VPS base | `/home/ubuntu/vps-config/` (única fuente de verdad de puertos, servicios y credenciales) |
| Fuente de requisitos | `PROMPT_MAESTRO.md` en la raíz del proyecto |

---

## 1. Propósito y alcance del producto

### 1.1 Nombre del producto

**carbajones** — Plataforma de producción automatizada de cortos animados con IA.

### 1.2 Descripción del producto

Plataforma que permite generar cortos animados de aproximadamente 90 segundos, ambientados en la ciudad real de Oviedo (Asturias), con personajes recurrentes de estilo cartoon, movimiento real (personajes caminando, hablando, gesticulando e interactuando con el entorno), voces sincronizadas y movimientos de cámara. El usuario describe lo que sucede de forma narrativa y el sistema construye automáticamente los planos, genera las imágenes y los vídeos, sintetiza las voces y monta el corto final.

La plataforma no genera presentaciones de imágenes estáticas ni cómics animados: el objetivo es producir movimiento real de personajes y cámara.

### 1.3 Propuesta de valor

| Elemento | Descripción |
|----------|-------------|
| Identidad visual consistente | Personajes que mantienen su apariencia entre generaciones gracias a imágenes de referencia y posibles LoRA. |
| Escenarios reales de Oviedo | Localizaciones reconocibles de la ciudad (Plaza de la Catedral, Campo San Francisco, Calle Gascona, etc.), no ciudades ficticias genéricas. |
| Movimiento real | Vídeos animados, no presentaciones de imágenes estáticas. |
| Voces sincronizadas | Diálogos con voces de personajes y sincronización labial. |
| Independiente de proveedores | Funciona con diferentes proveedores de GPU y modelos de IA sin reescribir la aplicación. |
| Automatización de guiones | El usuario describe narrativamente; el sistema construye los planos automáticamente. |

### 1.4 Alcance (estado actual: diseño únicamente)

**Incluye en esta fase:**
- Definición del producto, propuesta de valor y públicos objetivo.
- Modelo de precios estimado y estructura de costes (fijo vs variable).
- Definición de entornos (desarrollo, pruebas, producción).
- Despliegue con Docker y Docker Compose (servicios separados).
- Procedimiento de migración entre proveedores de GPU sin modificar la aplicación.
- Elementos personalizables en marca blanca.
- Restricciones y guardrails verificables SÍ/NO.

**No incluye en esta fase:**
- Código de producto (backend, frontend, adaptadores de modelos, workers, etc.).
- Instalación o configuración de modelos de IA (Wan 2.2, WanGP, Qwen-Image, FLUX, etc.).
- Despliegue real en servidores GPU alquilados.
- Integración con Taiga (el proyecto es micro y no usa Taiga como fuente de verdad durante la prospección).

---

## 2. Público objetivo (segmentos y necesidades)

| Segmento | Descripción | Necesidad principal |
|----------|-------------|---------------------|
| Productores de contenido independientes | Creadores de contenido para YouTube, TikTok, Instagram. | Producir cortos animados rápidamente sin equipo de animación tradicional. |
| Agencias de comunicación | Agencias locales y regionales. | Contenido animado para campañas públicas o corporativas ambientadas en Oviedo. |
| Instituciones culturales | Museos, ayuntamientos, centros culturales de Oviedo. | Difusión cultural mediante cortos animados sobre la ciudad. |
| Educadores y formadores | Profesores, formadores, academias. | Material audiovisual educativo con personajes recurrentes y estilo consistente. |

---

## 3. Modelo de precios (estimado)

| Concepto | Precio estimado | Notas |
|----------|-----------------|-------|
| Coste por imagen generada | 0,02 – 0,05 € | Depende del modelo (Nano Banana vía API, Qwen-Image, FLUX). |
| Coste por plano de vídeo (4–8 segundos) | 0,10 – 0,30 € | Depende del modelo de vídeo (Wan 2.2) y GPU utilizada. |
| Coste por minuto de audio (TTS) | 0,01 – 0,05 € | Depende del modelo de voz (Kokoro, Piper, Qwen3-TTS). |
| Coste por corto terminado (90 segundos) | 3,00 – 8,00 € | Incluye imágenes, planos de vídeo, audio y montaje final. |
| Coste de GPU mensual (alquiler) | 100 – 300 € | Depende del uso y del proveedor (Vultr, RunPod, otros). |
| Suscripción mensual plataforma (futuro) | 29 – 99 € | Incluye X cortos mensuales, almacenamiento y soporte. |

Los precios son estimaciones de fase de diseño y deberán validarse con mediciones reales del prototipo antes de cualquier comercialización.

---

## 4. Estructura de costes (fijo vs variable)

| Componente | Coste fijo | Coste variable |
|------------|------------|----------------|
| Infraestructura GPU | 0 € (uso bajo demanda) | Por hora de GPU utilizada |
| Almacenamiento persistente (modelos y activos) | 10 – 30 €/mes | Según volumen de activos almacenados |
| API externas (Google AI Studio / Nano Banana) | 0 € (cuota gratuita limitada) | Por llamada excedente de cuota |
| Dominio y certificado SSL | 15 – 50 €/año | Si se expone a internet en producción |
| Mantenimiento y actualizaciones | 0 € (autogestionado) | Tiempo del operador |

---

## 5. Entornos (desarrollo, pruebas, producción)

| Entorno | Propósito | Ubicación | Acceso |
|---------|-----------|-----------|--------|
| Desarrollo | Pruebas de funcionalidad y comportamiento | VPS local, `127.0.0.1` | Túnel SSH únicamente |
| Pruebas | Validación de integración y calidad | VPS de pruebas o cloud | Túnel SSH únicamente |
| Producción | Servicio disponible para usuarios | Servidor GPU alquilado (Vultr, RunPod o equivalente) | Túnel SSH o proxy inverso con autenticación |

Durante el PoC todo queda en `127.0.0.1`. Nada se expone a internet sin túnel SSH, VPN o proxy inverso con autenticación.

---

## 6. Despliegue con Docker y Docker Compose (servicios separados)

El despliegue se realiza mediante Docker Compose separando los servicios en contenedores independientes. El servidor GPU externo no forma parte del Docker Compose; se conecta mediante API como adaptador de modelo.

Servicios definidos en el `docker-compose.yml` de despliegue (configuración de despliegue, no código de producto):

- **api**: FastAPI (puerto 8000) — API REST principal.
- **redis**: Cola de trabajos (puerto 6379).
- **db**: PostgreSQL (puerto 5432) — metadatos, personajes, escenarios, guiones, trabajos.
- **worker**: Celery worker para procesamiento de trabajos de generación.
- **storage**: Almacenamiento de archivos (volumen persistente con personajes, escenarios, referencias y resultados).

El servidor GPU (WanGP y modelos de IA) se ejecuta fuera del compose y se conecta a través de la interfaz de adaptador de modelo, de modo que la aplicación principal no depende de un proveedor concreto.

Levantar y detener servicios:

```bash
docker compose up -d        # levanta todos los servicios
docker compose down         # detiene y elimina contenedores
docker compose logs -f      # sigue los logs de todos los servicios
```

Las variables de entorno (API keys, URLs de servicios, rutas de modelos, configuración GPU, directorios de almacenamiento) se externalizan en ficheros `.env` con permisos `600`, nunca se commitean en Git.

---

## 7. Migración entre proveedores GPU (pasos para cambiar sin modificar la aplicación)

| Paso | Acción |
|------|--------|
| 1 | Apagar servicios en el proveedor actual (sin destruir volúmenes persistentes ni datos del proyecto). |
| 2 | Montar el volumen persistente con modelos y activos en el nuevo proveedor. |
| 3 | Levantar los contenedores Docker en el nuevo proveedor. |
| 4 | Actualizar variables de entorno (`WANGP_URL`, `MODELS_PATH`, `STORAGE_PATH`, etc.). |
| 5 | Verificar que los modelos están disponibles y los activos son accesibles. |
| 6 | Reanudar trabajos pendientes, cuando sea posible. |

La aplicación principal no requiere cambios de código para cambiar de proveedor GPU: el adaptador de modelo abstrae la conexión y los activos se almacenan independientemente de la instancia GPU.

---

## 8. Marca blanca (elementos personalizables)

| Elemento | Personalizable | Cómo |
|----------|---------------|------|
| Logotipo y colores | Sí | Mediante variables de entorno y archivos CSS/plantillas. |
| Dominio | Sí | Mediante configuración de DNS y proxy inverso. |
| Texto legal y condiciones | Sí | Mediante archivos de configuración externos. |
| Modelos de IA disponibles | Sí | Mediante activación/desactivación de adaptadores de modelo. |
| Idioma de la interfaz | Sí | Español por defecto, sustituible mediante configuración. |
| Escenarios de referencia | Sí | Oviedo por defecto; sustituible por otras localizaciones. |

---

## 9. RESTRICCIONES Y GUARDRAILS (tabla SÍ/NO)

| # | Restricción | Verificación | SÍ / NO |
|---|-------------|--------------|---------|
| R1 | Todo en `127.0.0.1` en el PoC. | API accesible solo vía túnel SSH. | [ ] |
| R2 | No exponer puertos a internet. | Solo túneles SSH para acceso externo. | [ ] |
| R3 | No hardcodear secretos. | API keys en `.env` con permisos `600`. | [ ] |
| R4 | No escribir código de producto. | Solo definición de producto, modelo de negocio y despliegue. | [ ] |
| R5 | No inventar precios sin justificación. | Costes basados en estimaciones realistas de GPU y API. | [ ] |
| R6 | Proyecto micro: sin Taiga. | Gestión de tareas en `TODO.md`. | [ ] |
| R7 | El modelo de negocio debe ser sostenible a 90 cortos mensuales. | Coste por corto medido y validado en prototipo. | [ ] |
| R8 | El despliegue debe ser reproducible con Docker Compose. | Documentado y probado en entorno limpio. | [ ] |
| R9 | El servidor GPU es intercambiable sin modificar la aplicación. | Adaptador de modelo abstrae la conexión. | [ ] |
| R10 | Modelos y activos independientes del proveedor. | Almacenamiento persistente separado de la instancia GPU. | [ ] |

---

## 10. PRÓXIMO SUBAGENTE RECOMENDADO

**Se recomienda lanzar el subagente de inteligencia de mercado (Fase 7) como siguiente.**

Justificación: Con el producto y el modelo de negocio definidos, el siguiente paso lógico es analizar el mercado: indicadores, módulos vendibles, competencia y oportunidades. Esto valida si la propuesta tiene viabilidad comercial antes de pasar a tendencias de otros sectores y al análisis de gaps.

---

**Fin del documento. No se ha escrito código de producto.**
