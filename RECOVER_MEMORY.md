# RECOVER_MEMORY.md — Proyecto carbajones

## 🎯 Resumen Ejecutivo

Este documento es la memoria de trabajo del proyecto **carbajones** (generación de imágenes con Google AI Nano Banana en VPS). Contiene toda la información necesaria para reanudar el trabajo sin pérdida de contexto.

**Última actualización:** 30 de diciembre de 2026

---

## 1. Estado Actual del Proyecto

### Archivos en el Proyecto
Todos los archivos están en `/home/ubuntu/proyectos/carbajones/`. El proyecto está en **fase de prospección y análisis**, sin código de producto implementado aún.

| Categoría | Archivos | Estado |
|-----------|----------|--------|
| Documentación del proyecto | README.md, CONSUMO-VPS.md, TODO.md, PROMPT_MAESTRO.md | ✅ Completado |
| Documentos de prospección | 18 ficheros .md con análisis completo | ✅ Completado |
| Análisis de GAPs | 12 archivos GAP-G1 a GAP-G13 | ✅ Completado |
| Documentos de arquitectura | HLD.md, LLD.md, ANALISIS_FUNCIONAL.md, ANALISIS_TECNICO.md | ✅ Completado |
| Propuesta de solución | PROPUESTA-SOLUCIÓN.md, CORRECCIONES-ARQUITECTURA.md | ✅ Completado |
| Documentación de seguridad | THREAT-MODEL.md, LICENCIAS-MODELOS.md | ✅ Completado |
| Plan de 30 días | PLAN-30-DIAS.md | ✅ Completado |
| Scripts de configuración | scripts/*.py, scripts/*.sh | ✅ Creados |
| Documentación en Wiki.js | proyectos/carbajones/toma-requisitos/ | ✅ Subido a Wiki.js |

### Archivos Clave por Categoría

| Categoría | Archivos Principales |
|-----------|--------------------|
| **Configuración del proyecto** | README.md, TODO.md, PROMPT_MAESTRO.md, PROPUESTA-SOLUCIÓN.md |
| **Arquitectura y diseño** | HLD.md, LLD.md, ANALISIS_FUNCIONAL.md, ANALISIS_TECNICO.md |
| **Seguridad y cumplimiento** | THREAT-MODEL.md, LICENCIAS-MODELOS.md, CORRECCIONES-ARQUITECTURA.md |
| **Análisis de GAPs** | GAP-G1-INVESTIGACION.md a GAP-G12-INVESTIGACION.md, GAP-G13-INVESTIGACION.md |
| **Scripts y utilidades** | scripts/verify_setup.py, scripts/security-scan.sh, scripts/fix_critical_issues.py, scripts/generar_indice_annotaciones.py, scripts/annotar_originales.py, scripts/annotar_documentos.py |
| **Documentación en Wiki.js** | proyectos/carbajones/, proyectos/carbajones/poc/poc-1-carbajones/ y subpasos |

---

## 🖼️ Ficheros de Imágenes Generadas (images/)

Ubicación: `/home/ubuntu/proyectos/carbajones/images/`

| Archivo | Descripción |
|---------|-------------|
| `generate_image.py` | Script principal de generación |
| `generate_image.py` (actualizado) | Con soporte para `--append`, `--file`, `--reference`, `--model`, `--output` |
| `test_api_key.py` | Script de prueba de API key |
| `create_lucas_reference.py` | Crear referencia visual de Lucas con PIL (sin API key) |
| `create_lucas_simple.py` | Crear ficha JSON de Lucas y archivo de referencia de texto |
| `prompt.txt` | Prompt de ejemplo |
| `prompt.txt.example` | Plantilla de prompt |
| `.env` | Configuración (GOOGLE_API_KEY, NANOBANANA_MODEL, OUTPUT_DIR) |
| `.env.example` | Plantilla de .env |
| `README.md` | Documentación del script |
| `TODO.md` | Lista de tareas |
| `README.md` (Wiki.js) | Documentación publicada en Wiki.js |
| `images/output/` | Carpeta de salida para imágenes generadas |
| `images/input/` | Carpeta para imágenes de referencia |

### Ejemplo de uso del script:

```bash
cd /home/ubuntu/proyectos/carbajones/images

# Generar imagen con prompt directo
python3 generate_image.py "Un retrato de un gato robot futurista estilo vectorial"

# Generar con archivo de prompt
python3 generate_image.py --file prompt.txt

# Generar con texto adicional (--append)
python3 generate_image.py "Un retrato de gato" --append "y caminando por la calle"

# Generar con modelo gratuito
python3 generate_image.py -m gemini-2.5-flash-image "prompt en español"

# Generar con referencia de imagen
python3 generate_image.py "Cambia el color a azul eléctrico" --reference ./input/ref.jpg
```

---

## 🖥️ Configuración VPS (VPS Config)

### Sistema Actual
- **Sistema operativo:** Ubuntu 26.04 LTS (7.0.0-56-generic)
- **Python:** 3.14.4
- **RAM:** 7.6 GiB
- **CPU:** 4 núcleos
- **Disco:** 35 GB disponible
- **GPU:** No hay GPU NVIDIA en el VPS local

### Requisitos de GPU para Generación de IA

| GPU | VRAM | Uso Recomendado | Costo Aprox. por Hora |
|-----|------|-----------------|----------------------|
| NVIDIA L40S | 48 GB | Ideal para SDXL, Nano Banana | ~$1.00-1.50/hora |
| NVIDIA A40 | 48 GB | Similar a L40S, más barato | ~$0.80-1.20/hora |
| NVIDIA A100 | 40-80 GB | Para máxima calidad y velocidad | ~$1.50-3.00/hora |
| NVIDIA H100 | 80 GB | Máxima calidad, muy caro | ~$2.50-4.00/hora |

**Recomendación:** Empezar con **L40S (48 GB)** para el POC. Es suficiente para SDXL y Nano Banana.

### Cómo Acceder a Vultr
1. Crear cuenta en https://vultr.com
2. Ir a Cloud GPU
3. Seleccionar región más cercana
4. Sistema operativo: Ubuntu 22.04 LTS o 24.04 LTS
5. GPU: NVIDIA L40S (48 GB) recomendada
6. Nombre: `carbajones-ia-01`
7. Conectar por SSH: `ssh -i /ruta/a/clave-privada -L 5678:127.0.0.1:5678 ubuntu@<IP-de-tu-VPS>`

### Paso a Paso en el VPS
```bash
# Actualizar sistema
sudo apt update && sudo apt upgrade -y

# Instalar Python y herramientas
sudo apt install -y python3 python3-pip git curl wget

# Crear entorno virtual
python3 -m venv venv
source venv/bin/activate

# Instalar dependencias
pip install --upgrade pip
pip install --no-cache-dir diffusers transformers accelerate pillow

# Autenticar en Hugging Face (para descargar modelos)
huggingface-cli login

# Crear directorio de trabajo
mkdir -p /home/ubuntu/proyectos/carbajones/{images,input,output,models,scripts}
cd /home/ubuntu/proyectos/carbajones

# Descargar modelo SDXL XL base (aprox. 7 GB)
cd /home/ubuntu/proyectos/carbajones/models
huggingface-cli download stabilityai/stable-diffusion-xl-base-1.0 --local-dir ./models/sdxl-base-1.0 --local-dir-use-symlinks False
```

### Paso 4: Configurar API Key de Google AI Studio

1. Ve a https://aistudio.google.com/app/apikey
2. Crea una API key
3. Crea el archivo `.env` en el proyecto:
   ```bash
   nano /home/ubuntu/proyectos/carbajones/images/.env
   ```
4. Agrega tu API key:
   ```
   GOOGLE_API_KEY=TU_API_KEY_AQUI_CON_20_LETRAS_Y_NUMEROS
   NANOBANANA_MODEL=gemini-3.1-flash-image
   OUTPUT_DIR=./output
   ```

### Paso 5: Probar generación de imagen

```bash
cd /home/ubuntu/proyectos/carbajones/images
python3 generate_image.py "Un retrato de un gato robot futurista estilo vectorial"
```

La imagen se guardará en `images/output/generated_YYYYMMDD_HHMMSS.jpg`.

---

## 📋 Ficheros de Mejora Continua (Salida del Proyecto)

| Fichero | Enfoque | Marca de Estado |
|---------|---------|-----------------|
| `mejora-continua-n8n.md` | Info sobre n8n del VPS | `[EN GENERACIÓN]` → `[COMPLETADO]` → `[PROCESADOS]` |
| `mejora-continua-jefe-de-proyecto.md` | Info faltó como jefe de proyecto | `[EN GENERACIÓN]` → `[COMPLETADO]` → `[PROCESADOS]` |
| `mejora-continua-config-vps.md` | Info faltó del VPS | `[EN GENERACIÓN]` → `[COMPLETADO]` → `[PROCESADOS]` |
| `mejora-continua-otros.md` | Flujo autónomo, interacción cliente mínima | `[EN GENERACIÓN]` → `[COMPLETADO]` → `[PROCESADOS]` |
| `directrices-mejora-continua.md` | Resumen y ubicación de los anteriores | `[EN GENERACIÓN]` → `[COMPLETADO]` → `[PROCESADOS]` |

La marca `[PROCESADOS]` se asigna solo por el cron automático cada 8 horas.

---

## 📋 Estado de las Investigaciones de GAPs

| GAP | ID | Estado | Archivo | Resumen |
|-----|-----|--------|---------|---------|
| G1 | Movimiento real (SDXL/Wan 2.2) | ✅ Completado | GAP-G1-INVESTIGACION.md | Sí, Wan 2.2 permite movimiento real en 4-8s |
| G2 | Identidad personaje (Nano Banana) | ✅ Completado | GAP-G2-INVESTIGACION.md | Sí, con imágenes de referencia (2-4 por personaje) |
| G3 | Sincronización labial | ✅ Completado | GAP-G3-INVESTIGACION.md | Sí, con Qwen3-TTS + Wav2Lip/SadTalker |
| G4 | Coste por corto de 90s | ✅ Completado | GAP-G4-INVESTIGACION.md | 0.42 - 4,07 € por corto |
| G5 | Integración WanGP | ✅ Completado | GAP-G5-INVESTIGACION.md | Sí, con capa de adaptador (no API nativa) |
| G6 | Generación automática sin supervisión | ✅ Completado | GAP-G6-INVESTIGACION.md | Sí, 20-40% requiere intervención humana |
| G7 | Prompts que pasan QC a la primera | ✅ Completado | GAP-G7-INVESTIGACION.md | 25-40% realista en PoC |
| G8 | Escenarios de Oviedo con IA | ✅ Completado | GAP-G8-INVESTIGACION.md | Sí, con imágenes de referencia + LoRA/IP-Adapter |
| G9 | Entrenamiento LoRA personajes | ✅ Completado | GAP-G9-INVESTIGACION.md | No necesario inicialmente, usar Nano Banana primero |
| G10 | Licencias comerciales modelos | ✅ Completado | GAP-G10-INVESTIGACION.md | Sí, todos los modelos principales permiten uso comercial |
| G11 | Biblia visual personaje | ✅ Completado | GAP-G11-INVESTIGACION.md | Sí, es obligatorio definir antes de generar |
| G12 | Portabilidad entre proveedores GPU | ✅ Completado | GAP-G12-INVESTIGACION.md | Sí, viable con Docker + adaptadores |
| G13 | Vultr API para generación imágenes | ✅ Completado | GAP-G13-INVESTIGACION.md | Sí, tiene API REST para instancias GPU y Object Storage |

---

## 📋 Archivos Creados en Esta Sesión (31 de diciembre de 2026)

| Archivo | Propósito |
|---------|-----------|
| `PROMPT_MAESTRO.md` | Documento maestro con toda la especificación del proyecto |
| `PROPUESTA-SOLUCIÓN.md` | Propuesta de solución consolidada |
| `PROPUESTA-SOLUCIÓN.md` | Versión alternativa |
| `README.md` | Documentación del proyecto |
| `CONSUMO-VPS.md` | Índice de consumo de recursos |
| `TODO.md` | Lista de tareas |
| `HLD.md` | High Level Design |
| `LLD.md` | Low Level Design |
| `ANALISIS_FUNCIONAL.md` | Análisis funcional |
| `ANALISIS_TECNICO.md` | Análisis técnico |
| `THREAT-MODEL.md` | Modelo de amenazas PASTA/STRIDE |
| `LICENCIAS-MODELOS.md` | Licencias de modelos de IA |
| `CORRECCIONES-ARQUITECTURA.md` | Correcciones de arquitectura |
| `GAP-G1` a `GAP-G12` | Investigación de cada GAP |
| `GAP-G13-INVESTIGACION.md` | Investigación de Vultr API para generación de imágenes |
| `PLAN-30-DIAS.md` | Plan de 30 días para el proyecto |
| `mejora-continua-n8n.md` | Info sobre n8n del VPS |
| `mejora-continua-jefe-de-proyecto.md` | Info faltó como jefe de proyecto |
| `mejora-continua-config-vps.md` | Info faltó del VPS |
| `mejora-continua-otros.md` | Flujo autónomo, interacción cliente mínima |
| `directrices-mejora-continua.md` | Resumen y ubicación de los anteriores |
| `mejora-continua-*.md` | Ficheros de mejora continua |
| `README.md` (Wiki.js) | Documentación publicada en Wiki.js |
| `TODO.md` (Wiki.js) | Lista de tareas publicada en Wiki.js |
| `CONSUMO-VPS.md` (Wiki.js) | Índice de consumo publicado en Wiki.js |
| `README.md` (Wiki.js) | Documentación publicada en Wiki.js |
| `poc/poc-1-carbajones/README.md` | Índice del POC en Wiki.js |
| `poc/poc-1-carbajones/paso-1-configuracion-vps.md` | Paso 1: Configurar VPS |
| `poc/poc-1-carbajones/paso-2-instalar-dependencias` | Paso 2: Instalar dependencias |
| `poc/poc-1-carbajones/paso-3-generar-imagenes` | Paso 3: Generar imágenes |
| `poc/poc-1-carbajones/paso-4-generar-videos` | Paso 4: Generar imágenes y vídeos |
| `poc/poc-1-carbajones/paso-5-montaje-final` | Paso 5: Montaje final y conclusiones |
| `poc/poc-1-carbajones/prompt-maestro-personajes` | Prompt maestro para 200 personajes (estilo Pachetoons 2D comic) |
| `poc/poc-1-carbajones/referencia-foto-personaje` | Referencia fotográfica real para personajes consistentes (IP-Adapter + SDXL) |
| `poc/poc-1-carbajones/personajes-inventados-desde-cero` | Generación de personajes inventados desde cero sin foto de referencia |
| `poc/poc-1-carbajones/matriz-produccion-personajes` | Cuántas imágenes generar por tipo de personaje, Character Sheet |
| `scripts/annotar_documentos.py` | Script para añadir anotaciones IA: |
| `scripts/annotar_originales.py` | Script para añadir anotaciones a archivos originales |
| `scripts/fix_critical_issues.py` | Script para corregir problemas críticos |
| `scripts/generar_indice_annotaciones.py` | Script para generar índice de anotaciones |
| `scripts/verify_setup.py` | Script de verificación de configuración |
| `scripts/subir-a-wiki.sh` | Script para subir archivos a Wiki.js |
| `scripts/subir-annotaciones-a-wiki.sh` | Script para subir anotaciones a Wiki.js |
| `scripts/start_generation.sh` | Script de inicio rápido para generación |

---

## 🎯 Próximos Pasos Inmediatos

1. **Probar en Google AI Studio:** Obtener API key y probar generación de imágenes con Nano Banana
2. **Probar en Vultr:** Si se quiere usar GPU local, alquilar L40S y configurar entorno
3. **Generar imágenes de Lucas:** Usar el script `generate_image.py` con el prompt de Lucas
4. **Documentar resultados:** Anotar qué imágenes funcionaron bien y cuáles no
5. **Pasar a la fase de implementación:** Si el POC es exitoso, proceder a generar los 20 personajes y 5 imágenes cada uno

---

## 📋 Estado del Proyecto

**Estado:** Listo para comenzar la fase de implementación y pruebas con Google AI Studio o Vultr GPU.

**Fecha de última actualización:** 30 de diciembre de 2026

**Responsable:** Jefe de Proyecto IA (OpenCode) - Usuario (cliente)