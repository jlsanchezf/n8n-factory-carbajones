# GAP-G13-INVESTIGACION.md — Vultr API para Generación de Imágenes con IA

## Propósito y alcance

Este documento documenta la investigación sobre Vultr API y su uso para generación de imágenes con IA, como parte del proyecto carbajones.

**Proyecto:** carbajones (PoC, micro, prospectivo, sin Taiga)  
**Dominio:** G13 — Vultr API para generación de imágenes con IA  
**Estado:** diseño únicamente / no se escribe código  
**Fecha:** 31 de diciembre de 2026  
**Responsable:** Jefe de Proyecto (JP) del proyecto  
**VPS base:** `/home/ubuntu/vps-config/` (única fuente de verdad de puertos, servicios y credenciales)

---

## 1. Resumen de Vultr como proveedor de GPU para IA

Vultr es un proveedor de infraestructura en la nube (cloud GPU) que ofrece instancias GPU dedicadas para cargas de trabajo de IA, machine learning, y generación de imágenes.

### 1.1 Servicios disponibles

| Servicio | Descripción | Uso en carbajones |
|----------|-------------|-------------------|
| Vultr Cloud GPU | Instancias GPU dedicadas (NVIDIA A100, H100, L40S, etc.) | Generación de imágenes con Stable Diffusion XL, Nano Banana, Flux |
| Vultr Bare Metal | Servidores dedicados físicos | Cargas de trabajo intensivas de GPU sin virtualización |
| Vultr Kubernetes | Kubernetes gestionado | Orquestación de cargas de trabajo de IA |
| Vultr Object Storage | Almacenamiento de objetos S3-compatible | Almacenamiento de imágenes generadas, modelos, checkpoints |
| Vultr Kubernetes Engine | Kubernetes gestionado | Orquestación de flujos de trabajo de IA |

### 1.2 Modelos de GPU disponibles

| GPU | Memoria VRAM | Uso recomendado | Costo aproximado (hora) |
|-----|--------------|-----------------|-------------------------|
| NVIDIA A100 | 40-80 GB | Training y inferencia de modelos grandes | Alta |
| NVIDIA H100 | 80 GB | Entrenamiento de modelos grandes, LLM | Muy alta |
| NVIDIA L40S | 48 GB | Inferencia de IA, generación de imágenes | Media-alta |
| NVIDIA RTX A6000 | 48 GB | Renderizado, generación de imágenes | Media |
| NVIDIA A40 | 48 GB | Inferencia, generación de imágenes | Media |

---

## 2. API de Vultr para generación de imágenes

### 2.1 Endpoints principales

Vultr ofrece una API REST que permite gestionar instancias GPU, almacenamiento, y red. Para generación de imágenes con IA, los endpoints relevantes son:

| Endpoint | Método | Descripción |
|----------|--------|-------------|
| `/v2/instances` | POST | Crear una instancia GPU (instancia de cómputo) |
| `GET /v1/instances` | GET | Listar instancias existentes |
| `GET /v1/instances/{id}` | GET | Obtener detalles de una instancia específica |
| `DELETE /v1/instances/{id}` | DELETE | Eliminar una instancia (detener y liberar recursos) |
| `POST /v1/objects` | POST | Crear un bucket de almacenamiento de objetos |
| `GET /v1/objects/{bucket}` | GET | Listar objetos en un bucket |
| `PUT /v1/objects/{bucket}/{key}` | PUT | Subir un archivo (imagen generada) |
| `GET /v1/objects/{bucket}/{key}` | GET | Descargar un archivo (imagen generada) |

### 2.2 Autenticación

La API de Vultr utiliza autenticación por token de API (API Key). El token se debe incluir en el encabezado `Authorization` como `Bearer <token>`.

### 2.3 Ejemplo de creación de instancia GPU para generación de imágenes

```bash
curl -X POST "https://api.vultr.com/v2/instances" \
  -H "Authorization: Bearer TU_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "region": "ewr",
    "plan": "gpu-a100-48gb",
    "os_id": 397,
    "label": "stable-diffusion-xl",
    "enable_private_networking": true,
    "backups": false,
    "ipv6": false
  }'
```

### 2.3 Ejemplo de generación de imágenes (flujo completo)

1. Crear instancia GPU en Vultr (POST `/v1/instances`)
2. Esperar a que la instancia esté activa (estado `active`)
2. Conectar vía SSH para configurar el entorno (Python, PyTorch, Stable Diffusion XL)
3. Ejecutar la generación de imágenes en la instancia GPU
4. Subir las imágenes generadas a Vultr Object Storage (PUT `/v1/objects/{bucket}/{key}`)
5. Eliminar la instancia cuando no se necesite (DELETE `/v1/instances/{id}`) para ahorrar costes

---

## 3. Ventajas y desventajas de Vultr para generación de imágenes

| Ventaja | Descripción |
|---------|-------------|
| GPUs de alta gama | Acceso a GPUs A100, H100, L40S con alta VRAM |
| Precio competitivo | Precios competitivos comparado con otros proveedores |
| Almacenamiento de objetos | Vultr Object Storage para guardar imágenes generadas |
| Instancias bajo demanda | Pago por uso, sin compromisos a largo plazo |
| API REST completa | Control total sobre instancias y almacenamiento |

| Desventaja | Descripción |
|------------|-------------|
| No es especializada en IA | A diferencia de plataformas especializadas en IA, Vultr es un proveedor general de cloud |
| Requiere configuración manual | Es necesario configurar el entorno de IA manualmente (Python, PyTorch, modelos) |
| No hay modelos preinstalados | A diferencia de plataformas especializadas, no hay modelos preinstalados |

---

## 4. Comparación con otros proveedores

| Proveedor | GPU disponibles | Modelo de precios | Almacenamiento | API REST | Ideal para |
|-----------|-----------------|-------------------|----------------|----------|------------|
| Vultr | A100, H100, L40S, RTX A6000 | Por hora, bajo demanda | Object Storage (S3-compatible) | Sí | Producción general |
| RunPod | A100, H100, RTX 4090 | Por hora, bajo demanda | Volúmenes persistentes | Sí | IA especializada |
| RunPod | A100, H100, RTX 4090 | Por hora, bajo demanda | Volúmenes persistentes | Sí | IA especializada |
| Modal | A100, H100 | Por segundo, serverless | Almacenamiento persistente | Sí | Desarrollo rápido |
| VPS local | Depende del hardware | Mensual/fijo | Almacenamiento local | No | Control total |

---

## 5. Recomendación para carbajones

### 5.1 Arquitectura recomendada

Para el proyecto carbajones, se recomienda una arquitectura híbrida:

1. **Servidor principal (VPS local o Vultr small instance):** Ejecuta la API REST de carbajones, la base de datos SQLite/PostgreSQL, y la lógica de negocio.
2. **Servidores GPU en Vultr (bajo demanda):** Se arrancan cuando se necesitan generar imágenes o vídeos, y se apagan cuando no se usan para ahorrar costes.
3. **Vultr Object Storage:** Almacena las imágenes generadas, los modelos y las referencias de personajes.
4. **Cola de trabajos (Celery/Redis):** Gestiona la cola de generación y distribuye el trabajo entre la instancia local y los servidores GPU en Vultr.

### 2. Flujo de trabajo con Vultr

1. El usuario solicita la generación de una imagen a través de la API de carbajones.
2. El backend de carbajones crea un trabajo en la cola (Redis).
3. El sistema verifica si hay un servidor GPU disponible en Vultr; si no, lo arranca.
4. El `VideoAdapter` o `ImageAdapter` envía el prompt y referencias al servidor GPU en Vultr.
5. Vultr genera la imagen y la guarda en Vultr Object Storage.
6. El servidor de carbajones descarga la imagen de Vultr Object Storage y la guarda en su almacenamiento local.
7. Si ya no se necesitan más generaciones, el servidor GPU en Vultr se apaga para ahorrar costes.

---

## 4. Riesgos y mitigaciones

| Riesgo | Descripción | Mitigación |
|--------|-------------|------------|
| Coste de GPU cloud | Las GPUs de alta gama (A100, H100) son caras por hora | Apagar instancias cuando no se usen, usar instancias más pequeñas para tareas simples |
| Latencia de red | La transferencia de imágenes grandes entre Vultr y el servidor principal puede ser lenta | Usar Vultr Object Storage en la misma región que el servidor GPU |
| Dependencia de proveedor externo | Dependencia de Vultr para el servicio de GPU | Tener un proveedor alternativo (RunPod, servidor propio) como respaldo |
| Seguridad de datos | Las imágenes generadas se almacenan en servidores externos | Usar cifrado en tránsito y en reposo, limitar acceso a los buckets de almacenamiento |

---

## 4. Próximo subagente recomendado

**DevOps / Cloud Architect** para implementar la integración con Vultr API y configurar el almacenamiento persistente en Vultr Object Storage.

---

## 5. Referencias

- [Vultr Cloud GPU](https://vultr.com/products/cloud-gpu)
- [Vultr API Documentation](https://www.vultr.com/api/)
- [Stable Diffusion XL on Vultr Cloud GPU](https://docs.vultr.com/ai-generated-images-with-stable-diffusion-xl-and-vultr-cloud-gpu)
- [Vultr Cloud GPU: NVIDIA and AMD GPUs for AI and HPC Workloads](https://docs.vultr.com/product-overviews/cloud-gpu)
- [Vultr CLI Generate Images](https://api.vultrinference.com/docs/reference/create-image)

---

**Fin del documento. No se ha escrito código de producto.**