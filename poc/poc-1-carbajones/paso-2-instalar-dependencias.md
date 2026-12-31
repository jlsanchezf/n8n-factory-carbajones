# 🚀 Paso 2: Instalar dependencias en el VPS

## Objetivo
Instalar Python, pip, google-genai y otras dependencias necesarias para generar imágenes con Nano Banana desde el VPS.

## Requisitos previos
- Tener acceso SSH al VPS de Vultr
- Tener Python 3.11+ instalado (Ubuntu 24.04 lo trae por defecto)

## Pasos

### 1. Conectar por SSH al VPS
```bash
ssh -i /ruta/a/tu/clave-privada ubuntu@<IP-de-tu-VPS>
```

### 2. Crear carpeta del proyecto
```bash
mkdir -p /home/ubuntu/proyectos/carbajones/images
cd /home/ubuntu/proyectos/carbajones/images
```

### 3. Crear entorno virtual
```bash
python3 -m venv venv
source venv/bin/activate
```

### 4. Instalar dependencias
```bash
pip install --upgrade pip
pip install --break-system-packages google-genai pillow requests
```

### 5. Verificar instalación
```bash
python3 -c "from google import genai; print('google-genai instalado correctamente')"
python3 -c "import PIL; print('Pillow instalado correctamente')"
```

### 6. Crear archivo .env
```bash
nano .env
```

Agregar:
```
GOOGLE_API_KEY=TU_API_KEY_AQUI
NANOBANANA_MODEL=gemini-3.1-flash-image
OUTPUT_DIR=./output
```

### 7. Probar conexión con Google AI Studio
```bash
python3 generate_image.py "Un retrato de un gato robot futurista estilo vectorial"
```

Si todo funciona, verás un mensaje como:
```
🤖 Usando modelo: gemini-3.1-flash-image
📝 Prompt: Un retrato de un gato robot futurista estilo vectorial
🖼️  Generación de imagen desde texto...
✅ Imagen generada exitosamente: /home/ubuntu/proyectos/carbajones/images/output/generated_20261231_123456.jpg
```

---

## 📋 Resumen de dependencias instaladas

| Paquete | Versión | Uso |
|---------|---------|-----|
| google-genai | 3.12.0 | SDK oficial de Google GenAI |
| pillow | 10.x | Procesamiento de imágenes |
| requests | 2.x | Peticiones HTTP |

---

## ✅ Paso 2 completado

Ahora tienes todo listo para generar imágenes. El siguiente paso es:

🔗 [Paso 3: Generar imágenes de Lucas y personajes](./paso-3-generar-imagenes.md)