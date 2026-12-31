# 🚀 Paso 1: Configurar VPS en Vultr

## Objetivo

Crear una instancia en Vultr con GPU NVIDIA L40S para ejecutar modelos de generación de imágenes de código abierto (SDXL 1.0) de forma local, sin depender de APIs de pago como Google AI Studio.

## ¿Por qué modelo local y no API de Google AI?

El presupuesto del POC son los **250 € de bienvenida de Vultr**. Usar la API de Google AI Studio (Nano Banana) consumiría la cuota gratuita rápidamente y su coste por imagen no encaja en ese presupuesto. Desplegando **SDXL 1.0 en una L40S de 48 GB** generamos las imágenes base de los personajes (Lucas y los demás) de forma ilimitada, pagando solo el alquiler de la GPU las horas que la usamos.

## ¿Es persistente? ¿Se puede apagar y levantar después?

**Sí.** En Vultr Cloud GPU puedes apagar la instancia cuando no la uses y levantarla después sin perder nada:

| Qué ocurre al apagar | Qué se mantiene en el disco |
|----------------------|----------------------------|
| Dejas de pagar por la GPU (ahorras coste horario) | Modelo SDXL 1.0 descargado (~7 GB) |
| La instancia se detiene | Entorno virtual con dependencias (`venv`) |
| Puede cambiar la IP pública (si no es IP fija) | Scripts, `.env`, directorios de trabajo |
| | Imágenes ya generadas en `images/output/` |
| | LoRAs entrenadas, referencias, IP-Adapter |

**Al volver a encender:**
1. Conectas por SSH (con la IP nueva si cambió).
2. Activas el entorno virtual: `source venv/bin/activate`.
3. Ya está listo para generar. **No hay que reinstalar nada ni volver a descargar modelos.**

> ⚠️ Mientras la instancia está apagada solo pagas el almacenamiento del disco (unos pocos dólares al mes). La GPU solo se paga las horas que está encendida.

## Requisitos del servidor

| Componente | Recomendado | Por qué |
|------------|-------------|---------|
| **GPU** | NVIDIA L40S (48 GB VRAM) | Sobrada para SDXL 1.0, IP-Adapter, LoRA y generación de personajes cartoon |
| **vCPUs** | 16-32 | Suficiente para preparar datos y lanzar tareas |
| **RAM** | 64 GB | Para cargar modelos grandes y entrenar LoRAs |
| **Disco** | 200-500 GB SSD NVMe | SDXL pesa ~7 GB; LoRAs, imágenes de salida y modelos de referencia ocupan espacio |
| **Sistema operativo** | Ubuntu 22.04 LTS o 24.04 LTS | Estándar, fácil de usar, buena compatibilidad con CUDA |

> **Nota:** No dejes la GPU encendida todo el día. Úsala solo cuando vayas a generar imágenes o entrenar LoRAs y apágala cuando termines.

## Pasos

### 1. Crear cuenta en Vultr

https://vultr.com

### 2. Ir a Cloud GPU

https://vultr.com/products/cloud-gpu/

### 3. Crear instancia

- Región: la más cercana a tu ubicación
- Sistema operativo: Ubuntu 22.04 LTS o 24.04 LTS
- GPU: NVIDIA L40S (48 GB) o A40 (48 GB) si L40S no está disponible
- Disco: 200-500 GB SSD NVMe
- Nombre: `carbajones-ia-01`

### 4. Conectar por SSH

```bash
ssh -i /ruta/a/tu/clave-privada -L 5678:127.0.0.1:5678 ubuntu@<IP-de-tu-VPS>
```

### 5. Instalar dependencias en el VPS

```bash
# Actualizar sistema
sudo apt update && sudo apt upgrade -y

# Instalar Python, pip y herramientas
sudo apt install -y python3 python3-pip python3-venv git curl wget build-essential

# Crear entorno virtual
python3 -m venv venv
source venv/bin/activate

# Instalar dependencias base
pip install --upgrade pip
pip install --no-cache-dir diffusers transformers accelerate pillow safetensors

# (Opcional) ComfyUI para flujo visual de nodos
# git clone https://github.com/comfyanonymous/ComfyUI.git
# cd ComfyUI && pip install -r requirements.txt

# Crear directorios de trabajo
mkdir -p /home/ubuntu/proyectos/carbajones/{images/output,images/input,models,scripts,lora}
```

### 6. Descargar el modelo base SDXL 1.0

```bash
cd /home/ubuntu/proyectos/carbajones/models

# Descargar SDXL base (aprox. 7 GB)
huggingface-cli download stabilityai/stable-diffusion-xl-base-1.0 \
  --local-dir ./sdxl-base-1.0 \
  --local-dir-use-symlinks False

# (Opcional) SDXL Refiner para mejorar detalle final
# huggingface-cli download stabilityai/stable-diffusion-xl-refiner-1.0 \
#   --local-dir ./sdxl-refiner-1.0 \
#   --local-dir-use-symlinks False
```

### 7. Configurar entorno para generación local

Crea el archivo `.env` en el proyecto:

```bash
nano /home/ubuntu/proyectos/carbajones/.env
```

Contenido:

```
MODEL_PATH=/home/ubuntu/proyectos/carbajones/models/sdxl-base-1.0
OUTPUT_DIR=/home/ubuntu/proyectos/carbajones/images/output
INPUT_DIR=/home/ubuntu/proyectos/carbajones/images/input
LORA_DIR=/home/ubuntu/proyectos/carbajones/lora
DEVICE=cuda
DTYPE=float16
```

### 8. Probar generación de imagen con SDXL

```bash
cd /home/ubuntu/proyectos/carbajones/scripts

python3 -c "
from diffusers import DiffusionPipeline
import torch

pipe = DiffusionPipeline.from_pretrained(
    '/home/ubuntu/proyectos/carbajones/models/sdxl-base-1.0',
    torch_dtype=torch.float16,
    use_safetensors=True,
    variant='fp16'
).to('cuda')

image = pipe(
    'Un retrato de Lucas, adolescente de 15 años, pelo castaño despeinado, ojos azules, camiseta amarilla, jeans azules, estilo 3D cartoon Pixar, fondo blanco, iluminación suave',
    num_inference_steps=30,
    guidance_scale=7.5
).images[0]

image.save('/home/ubuntu/proyectos/carbajones/images/output/lucas_prueba.png')
print('Imagen generada: lucas_prueba.png')
"
```

## Técnica para consistencia de personajes (Lucas)

Como no usamos una API que "recuerde" personajes, necesitas:

1. **LoRA de Lucas**: Entrena con 15-30 imágenes de referencia de Lucas para que mantenga pelo castaño, ojos azules, camiseta amarilla, etc.
2. **IP-Adapter**: Usa una imagen de referencia visual en cada generación (sin entrenamiento).
3. **Prompt maestro fijo**: Siempre incluir los rasgos físicos y el estilo 3D cartoon Pixar.

## Alternativa futura: subir calidad con Flux.1

Si tras probar SDXL 1.0 necesitas más calidad visual o mejor comprensión de prompts complejos, puedes escalar a **Flux.1 [schnell] o [dev]** en la misma L40S (48 GB VRAM es suficiente para versiones quantizadas). El coste de la GPU es el mismo; solo cambia el modelo y el tiempo de generación por imagen.

## 💰 Coste estimado (30 días)

| Concepto | Coste estimado mensual |
|----------|-----------------------|
| GPU L40S en Vultr (4-6 horas/día) | ~$120 - $270 |
| Almacenamiento SSD en Vultr (instancia apagada) | $5 - $10 |
| Modelo SDXL 1.0 | $0 (código abierto) |
| **Total estimado** | **~$125 - $280** |

> **Nota:** Con los 250 € de bienvenida de Vultr entra el POC si usas la GPU solo cuando la necesitas (apágala entre sesiones de generación). No hay coste de API de Google AI Studio.

---

## 📄 Documentación relacionada en el POC

| Página | Ruta Wiki.js | Contenido |
|--------|-------------|-----------|
| Índice | `proyectos/carbajones/poc/poc-1-carbajones` | Índice principal del POC-1 |
| Paso 2 | `paso-2-instalar-dependencias` | Instalar dependencias y generar imágenes de Lucas |
| Paso 3 | `paso-3-generar-imagenes` | Generar imágenes de personajes |
| Paso 4 | `paso-4-generar-videos` | Generar imágenes y vídeos |
| Paso 5 | `paso-5-montaje-final` | Montaje final y conclusiones |
| Prompt Maestro | `prompt-maestro-personajes` | Plantilla de texto para 200 personajes (estilo Pachetoons) |
| Referencia Fotográfica | `referencia-foto-personaje` | Cómo usar fotos reales + IP-Adapter para consistencia |
| Personajes Inventados | `personajes-inventados-desde-cero` | Cómo generar personajes desde cero sin foto real |
| Matriz de Producción | `matriz-produccion-personajes` | Cuántas imágenes generar por tipo de personaje, Character Sheet |

---

**✅ Paso 1 completado.** Ahora puedes pasar al siguiente paso: **Paso 2: Instalar dependencias y generar imágenes de Lucas con SDXL local**.

🔗 [Volver al índice principal](../proyectos/carbajones/poc/poc-1-carbajones)