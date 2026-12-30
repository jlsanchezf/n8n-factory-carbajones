# Generación de Imágenes con Google AI (NanoBanana)

Script local para generar imágenes usando el SDK de Google GenAI.

## 🚀 Instalación

```bash
# Instalar dependencias
pip3 install --break-system-packages python-dotenv google-genai pillow
```

## 📋 Configuración

### 1. Obtener API Key de Google AI Studio
Ve a: https://aistudio.google.com/app/apikey
Haz clic en "Create API Key" y copia la clave

### 2. Configurar archivo .env
```bash
# Copiar ejemplo y editar
cp .env.example .env
nano .env
```

Edita el archivo `.env` y agrega tu API key:
```
GOOGLE_API_KEY=TU_API_KEY_AQUI
NANOBANANA_MODEL=gemini-3.1-flash-image
OUTPUT_DIR=./output
```

### 3. Crear tu prompt
```bash
cp prompt.txt.example prompt.txt
nano prompt.txt
```

Escribe tu prompt en `prompt.txt`. Puedes incluir una referencia:

```
Un retrato de un gato robot futurista

Referencia: ./input/reference.jpg
```

## ▶️ Uso

### Uso básico (prompt directo):
```bash
# Con prompt como argumento
python3 generate_image.py "Un retrato de un gato robot futurista estilo vectorial"

# Con archivo de prompt
python3 generate_image.py --file prompt.txt
```

### Opciones avanzadas:

```bash
# Con imagen de referencia
python3 generate_image.py "Haz que este gato sea más grande con estilo futurista" --reference ./input/gato_de_referencia.jpg

# Con modelo específico
python3 generate_image.py -m gemini-2.5-flash-image "prompt en español"

# Con carpeta de salida personalizada
python3 generate_image.py "prompt" --output ./mis_imagenes

# Combinar opciones
python3 generate_image.py "gato robot" -m gemini-3.1-flash-image -r ./input/ref.jpg
```

### Ver ayuda detallada:
```bash
python3 generate_image.py --help
```

### Añadir texto a prompt desde línea de comandos:
```bash
# Usar prompt de archivo y añadir texto adicional
python3 generate_image.py --file prompt_base.txt --append "y lo quiero caminado por la calle"

# Combinación con referencia
python3 generate_image.py "Un gato robot" --reference ./input/ref.jpg --append "y caminado por la calle"

# Modo interactivo rápido
python3 generate_image.py --file base_prompt.txt -a "con estilo oscuro y luces de neón" -m gemini-2.5-flash-image
```

## 📁 Estructura de archivos

```
images/
├── .env              # Configuración (NUNCA commitear)
├── .env.example      # Plantilla de configuración
├── prompt.txt        # Tu prompt
├── prompt.txt.example # Plantilla de prompt
├── input/            # Carpeta opcional para imágenes de referencia
├── output/           # Imágenes generadas
└── generate_image.py
```

## 🎨 Modelos disponibles

| Modelo | Calidad | Cuota | Notas |
|--------|---------|-------|-------|
| `gemini-2.5-flash-image` | Media | Alta | Gratuito, uso limitado |
| `gemini-3.1-flash-image` | Alta | Media | Nano Banana 2, mejor calidad |
| `gemini-3-pro-image` | Máxima | Baja | Mejor calidad, cuota limitada |

## 📸 Uso con imágenes de referencia

Puedes generar imágenes editando una referencia:

1. Coloca tu imagen de referencia en `./input/`
2. Escribe en `prompt.txt`:
```
Haz que este gato sea más grande y con estilo futurista

Referencia: ./input/gato.jpg
```

### Tipos de referencia:
- **Edición simple**: Cambiar estilo, color, expresión
- **Relleno (inpainting)**: Modificar solo partes específicas
- **Extensión**: Aumentar el tamaño manteniendo coherencia

## ⚠️ Seguridad

⚠️ **NUNCA** commitees el archivo `.env` con tu API key real
⚠️ Añade `images/.env` a tu `.gitignore`
⚠️ Usa variables de entorno en producción

## 🆘 Solución de problemas

### Error: "API key not valid"
- Verifica que la API key es correcta
- Asegúrate de que el archivo `.env` no tiene espacios extra

### Error: "Quota exceeded"
- Usa modelo gratuito: `gemini-2.5-flash-image`
- Espera a que se restablezca tu cuota
- Visita https://aistudio.google.com/app/apikey para verificar cuota

### Imagen no se genera
- Verifica conexión a internet
- Intenta con un prompt más simple
- Usa un modelo diferente