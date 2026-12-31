# 📋 POC-1-Carbajones — Generación de Imágenes con Google AI (Nano Banana)

## 🎯 Objetivo del POC

Generar imágenes con Google AI Studio (Nano Banana / Gemini Image) desde este VPS, usando el SDK de Google GenAI. Este es un **Proof of Concept** para validar la viabilidad técnica y el coste de generación de imágenes antes de escalar a producción.

## 📋 Estructura del POC

| Fase | Objetivo | Plazo |
|------|----------|-------|
| Fase 1 | Generación de imágenes con Nano Banana (Google AI Studio) | Día 1-3 |
| Fase 2 | Crear personajes recurrentes (identidad visual consistente) | Día 4-6 |
| Fase 3 | Generar imágenes en diferentes situaciones, posturas y expresiones | Día 7-10 |
| Fase 4 | Generar vídeos cortos (20s, 40s, 60s) usando modelos de vídeo | Día 11-14 |
| Fase 5 | Medir costes reales y evaluar viabilidad económica | Día 15-30 |

---

## 📋 Plan de 30 días

| Día | Acción | Estado |
|-----|--------|--------|
| Día 1 | Crear instancia VPS/GPU en Vultr, instalar Python, pip, pip install google-genai | Día 1 |
| Día 2 | Obtener API key de Google AI Studio (aistudio.google.com) | Día 1 |
| Día 3 | Probar generación de primera imagen con Nano Banana | Día 2 |
| Día 4-5 | Crear ficha de Lucas (personaje principal) con descripción física | Día 3-4 |
| Día 6-7 | Generar 5 imágenes de Lucas en distintas situaciones | Día 5-6 |
| Día 8-10 | Generar 10 personajes secundarios | Día 7-8 |
| Día 11-12 | Generar 10 figurantes (gente caminando, sentada, etc.) | Día 9-10 |
| Día 13-14 | Generar 3 escenarios de Oviedo (Catedral, calle Uría, Plaza del Fontán) | Día 11-12 |
| Día 15-16 | Generar 3 vídeos cortos (20s, 40s, 60s) | Día 13-14 |
| Día 17-20 | Montaje final y pruebas de calidad | Día 15-18 |
| Día 21-30 | Documentar resultados, concluir y decidir siguiente fase | Día 19-30 |

---

## 💰 Coste estimado (30 días)

| Concepto | Coste estimado mensual |
|----------|----------------------|
| Google AI Studio API (Nano Banana) | $50 - $150/mes |
| VPS Google Cloud GPU (para generación local) | $50 - $150/mes |
| Dominio y certificado SSL | $5 - $10/mes |
| **Total estimado** | **$150 - $310/mes** |

> **Nota:** Con $250 de crédito en VPS (Vultr) se puede hacer un PoC sólido durante 30 días si se usa la GPU solo cuando se necesita.

---

## 📋 Pasos para ejecutar el POC

### Paso 1: Crear instancia en Vultr
1. Ir a https://vultr.com y crear cuenta
2. Crear instancia Cloud GPU con:
   - GPU: NVIDIA L40S (48 GB VRAM) - mejor relación calidad/precio
   - Región: más cercana a tu ubicación
   - Sistema operativo: Ubuntu 22.04 LTS
   - Dispositivo: 200-500 GB SSD NVMe
3. Acceder por SSH: `ssh -i clave-privada -L 5678:127.0.0.1:5678 ubuntu@IP_VPS`

### Paso 2: Instalar dependencias
```bash
# Actualizar sistema
sudo apt update && sudo apt upgrade -y

# Instalar Python y dependencias básicas
sudo apt install -y python3 python3-pip git curl wget

# Crear entorno virtual
python3 -m venv venv
source venv/bin/activate

# Instalar librerías
pip install --upgrade pip
pip install --no-cache-dir google-genai pillow
```

### Paso 3: Configurar API key de Google AI Studio
1. Ir a https://aistudio.google.com/app/apikey
2. Crear API key
3. Guardar en archivo .env

```bash
# Crear archivo .env
cp .env.example .env
nano .env
# Pegar tu API key: GOOGLE_API_KEY=AIzaSy...
```

### Paso 4: Generar primera imagen
```bash
cd /home/ubuntu/proyectos/carbajones
python3 images/generate_image.py "Un retrato de Lucas, un gato robot futurista con estilo vectorial"
```

## 📁 Estructura de archivos

```
carbajones/
├── README.md
├── README.md (Wiki.js - este archivo)
├── images/
│   ├── .env
│   ├── .env.example
│   ├── .gitignore
│   ├── README.md
│   ├── generate_image.py
│   ├── prompt.txt
│   ├── prompt.txt.example
│   ├── input/          (imágenes de referencia)
│   └── output/         (imágenes generadas)
├── notebooks/
│   └── cartoon_generator_colab.ipynb
├── scripts/
│   └── generate_image.py
├── README.md
├── TODO.md
└── README.md (Wiki.js)
```

---

## 📄 Notas

- El script `generate_image.py` lee la API key del archivo `.env`
- El prompt se lee del archivo `prompt.txt`
- Las imágenes se guardan en `images/output/`
- Soporte para imágenes de referencia (para mantener identidad de personajes)
- Soporte para parámetros `--append` para añadir texto al prompt base

---

**Estado:** Listo para empezar. El primer paso es crear cuenta en Vultr y desplegar la primera instancia GPU.