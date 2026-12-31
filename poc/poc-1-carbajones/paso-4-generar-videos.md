# 🎬 Paso 4: Generar imágenes y vídeos de Lucas

## Objetivo

Generar imágenes y vídeos de Lucas (personaje principal) y otros personajes secundarios utilizando Google AI Gemini (modelos Nano Banana / Gemini Image).

## Características de Lucas (personaje principal)

| Atributo | Valor |
|----------|-------|
| Nombre | Lucas |
| Edad | 15 años |
| Pelo | Castaño, despeinado, capas sueltas |
| Ojos | Azules cielo, grandes y expresivos |
| Complexión | Delgado-atlético, estatura media |
| Ropa | Camiseta amarilla con dibujos, jeans azules, zapatillas blancas |
| Accesorios | Gorra negra de béisbol, reloj de pulsera marrón |
| Estilo | 3D Cartoon (estilo Pixar / DreamWorks) |
| Personalidad | Alegre, sociable, curioso, amistoso |

## Estructura de archivos

```
images/
├── output/
│   ├── generated_YYYYMMDD_HHMMSS.jpg
│   └── ...
└── input/
    └── reference.png  (opcional: imagen de referencia de Lucas)
```

## Comandos para generar imágenes

### 1. Generación básica con prompt directo

```bash
python3 generate_image.py "Un retrato de Lucas, adolescente de 15 años, pelo castaño despeinado, ojos azules grandes, camiseta amarilla, jeans azules, estilo 3D cartoon Pixar, fondo blanco, estilo vectorial"
```

### 2. Generación con texto adicional (--append)

```bash
# Lucas caminando por la calle
python3 generate_image.py "Un retrato de Lucas" --append "y caminando por la calle" -m gemini-3.1-flash-image

# Lucas tomando café en una cafetería
python3 generate_image.py "Un retrato de Lucas" --append "tomando café en una cafetería, estilo 3D cartoon" -m gemini-2.5-flash-image

# Lucas con estilo oscuro
python3 generate_image.py "Un retrato de Lucas" --append "con estilo oscuro y luces de neón" -m gemini-2.5-flash-image -o ./mis_imagenes
```

### 3. Generación con imagen de referencia

Primero coloca una imagen de referencia en `./input/gato_de_referencia.jpg` (o cualquier nombre), luego:

```bash
python3 generate_image.py "Haz que este gato sea más grande y con estilo futurista" --reference ./input/ref.jpg
python3 generate_image.py "Edita esta imagen" --reference ./input/ref.jpg --append "y caminando por la calle"
python3 generate_image.py "gato robot" -m gemini-2.5-flash-image -r ./input/ref.jpg --append "con colores vibrantes"
```

## 📋 Parámetros disponibles

| Parámetro | Uso | Ejemplo |
|-----------|-----|---------|
| `prompt` | Prompt principal (obligatorio si no usas `--file`) | `python3 generate_image.py "mi prompt"` |
| `--file, -f` | Archivo con prompt | `--file prompt.txt` |
| `--reference, -r` | Imagen de referencia | `--reference ./input/ref.jpg` |
| `--model, -m` | Modelo específico | `-m gemini-2.5-flash-image` |
| `--output, -o` | Carpeta de salida | `-o ./mis_imagenes` |
| `--append, -a` | Texto adicional | `--append "y caminando por la calle"` |

## 📋 Plan de generación de imágenes

| Imagen | Prompt | Archivo de salida |
|--------|--------|-----------------|
| Lucas retrato | "Lucas, 15 años, pelo castaño despeinado, ojos azules, camiseta amarilla, jeans azules, estilo 3D cartoon Pixar, fondo blanco" | `output/lucas_retrato.png` |
| Lucas caminando | "Lucas caminando por la calle, estilo 3D cartoon Pixar, fondo ciudad" | `output/lucas_caminando.png` |
| Lucas en cafetería | "Lucas tomando café en terraza, estilo 3D cartoon Pixar, fondo cafetería" | `output/lucas_cafeteria.png` |
| Lucas con amigos | "Lucas con amigos en el parque, estilo cartoon 3D, alegría, colores vivos" | `output/lucas_amigos.png` |
| Lucas estudiando | "Lucas estudiando en biblioteca, estilo 3D cartoon, fondo biblioteca" | `output/lucas_estudiando.png` |
| Lucas con amigos | "Lucas con amigos en el parque, estilo cartoon 3D, alegría, colores vivos" | `output/lucas_amigos.png` |

## Paso siguiente

Una vez generadas las imágenes, el siguiente paso es generar los vídeos cortos (20s, 40s, 60s).

🔗 [Paso 4: Generar vídeos](./paso-4-generar-videos.md)