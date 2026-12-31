# POC-1-VULTR — Generación de Imágenes con Google AI + Nano Banana

## Objetivo

Generar imágenes con Google AI (Nano Banana / Gemini Image) desde el VPS, utilizando el SDK de Google GenAI.

## Configuración de la instancia VPS

Se recomienda alquilar una GPU en Vultr con las siguientes características para un buen balance calidad/precio:

| Componente | Recomendado | Por qué |
|------------|-------------|---------|
| **GPU** | NVIDIA L40S (48 GB VRAM) | Ideal para SDXL, Nano Banana y modelos de generación de imágenes. Buen balance calidad/precio. |
| **Alternativa más barata** | NVIDIA A40 (48 GB VRAM) | Similar a L40S, más económico |
| **GPU premium** | NVIDIA A100 (40-80 GB) | Para máxima calidad y velocidad en producción |
| **vCPUs** | 16-32 | Suficiente para preparar datos y lanzar tareas |
| **RAM** | 64 GB | Para no ahogarse con modelos grandes |
| **Disco** | 200-500 GB SSD NVMe | Los modelos pesan varios GB cada uno |
| **Sistema operativo** | Ubuntu 22.04 LTS o 24.04 LTS | Estándar, fácil de usar |

> **Nota:** No dejes la GPU encendida todo el día. Úsala solo cuando vayas a generar imágenes y apágala cuando termines.

## Estructura del proyecto

```
carbajones/
├── README.md
├── CONSUMO-VPS.md
├── TODO.md
├── README.md (Wiki.js)
├── images/
│   ├── .env
│   ├── .env.example
│   ├── .gitignore
│   ├── README.md
│   ├── prompt.txt
│   ├── prompt.txt.example
|   ├── generate_image.py
│   ├── test_api_key.py
│   ├── generate_image.py (versión con parámetros)
│   ├── create_lucas_reference.py
│   ├── create_lucas_simple.py
│   └── images/           (carpeta de imágenes generadas)
└── TODO.md
```

## Modelo de generación

- **Modelo recomendado:** `gemini-3.1-flash-image` (Nano Banana 2)
- **Alternativa gratuita:** `gemini-2.5-flash-image` (cuota limitada)
- **Modelo de máxima calidad:** `gemini-3-pro-image` (cuota limitada)

## Pasos para generar imágenes

1. **Obtener API key de Google AI Studio:** https://aistudio.google.com/app/apikey
2. **Editar `.env`** y reemplazar `TU_API_KEY_AQUI_CON_20_LETRAS_Y_NUMEROS` con tu API key real
3. **Ejecutar el script:**
   ```bash
   python3 generate_image.py "Un retrato de un gato robot futurista estilo vectorial"
   ```
4. **O con parámetros adicionales:**
   ```bash
   python3 generate_image.py "Un gato robot" -m gemini-3.1-flash-image -a "y caminado por la calle" -o ./mis_imagenes
   ```

## Argumentos disponibles

| Argumento | Uso | Ejemplo |
|-----------|-----|---------|
| `prompt` | Prompt principal (obligatorio si no usas --file) | `"Un gato robot"` |
| `--file, -f` | Archivo con el prompt | `--file prompt.txt` |
| `--reference, -r` | Imagen de referencia para edición | `--reference ./input/ref.jpg` |
| `--model, -m` | Modelo específico | `-m gemini-2.5-flash-image` |
| `--output, -o` | Carpeta de salida personalizada | `-o ./mis_imagenes` |
| `--append, -a` | Texto adicional al prompt base | `--append "y caminando por la calle"` |

## Presupuesto estimado (30 días)

| Concepto | Coste estimado (USD) |
|----------|---------------------|
| GPU L40S en Vultr (4-6 horas/día) | ~$150 - $250 |
| API de Google AI Studio (Nano Banana) | $0 - $50 |
| Almacenamiento en Vultr | $5 - $10 |
| **Total estimado** | **$150 - $310** |

> **Advertencia:** El presupuesto de $250 puede ser insuficiente si se usa la GPU GPU cloud todo el tiempo. Se recomienda usar la GPU solo cuando se vayan a generar imágenes y apagar cuando no se necesite.

## Próximos pasos (FASE 1)

1. Crear cuenta en Vultr y desplegar instancia GPU (L40S recomendado)
2. Instalar Python y dependencias (diffusers, transformers, accelerate, pillow)
3. Descargar modelo SDXL 1.0 (o usar Google AI Studio Nano Banana)
4. Generar primera imagen de Lucas con estilo vectorial
5. Generar imágenes de los 2 personajes restantes, 10 secundarios y 10 figurantes
6. Generar 3 escenarios de Oviedo (Catedral, Calle Uría, Campo San Francisco)
7. Generar 3 videos de prueba (20s, 40s, 60 segundos)
8. Montar el video final y documentar resultados

---

**Estado:** Listo para empezar. El primer paso es crear cuenta en Vultr y desplegar la primera instancia GPU.