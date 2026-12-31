# 🎨 Paso 3: Generar imágenes de Lucas y otros personajes

## Objetivo
Generar imágenes de personajes cartoon usando el SDK de Google GenAI (modelos Nano Banana / Gemini Image).

## Personajes a generar

### Personaje principal: Lucas
| Característica | Descripción |
|--------------|-------------|
| Nombre | Lucas |
| Edad | 15 años |
| Género | Masculino |
| Pelo | Castaño, despeinado, capas sueltas |
| Ojos | Azules cielo, grandes y expresivos |
| Complexión | Delgado-atlético, estatura media |
| Ropa | Camiseta amarilla con dibujos, jeans azules, zapatillas blancas |
| Accesorios | Gorra baseball negra (usada hacia atrás), reloj de pulsera marrón |
| Estilo | 3D Cartoon (Pixar/DreamWorks) |
| Personalidad | Alegre, sociable, curioso, amistoso |

## Prompts de generación

### Prompt base de Lucas
```
Un retrato de un gato robot futurista con estilo de dibujo técnico, fondo blanco sólido, iluminación suave
```

### Comandos de generación

```bash
# Generar imagen de Lucas con prompt directo
python3 generate_image.py "Un retrato de un gato robot futurista estilo vectorial" --append "y caminado por la calle"

# Generar con referencia
python3 generate_image.py "Un gato robot futurista" --reference ./input/ref.jpg --append "y caminado por la calle"

# Generar con modelo específico
python3 generate_image.py -m gemini-2.5-flash-image "prompt en español"
```

## Ejemplos de imágenes a generar

| Imagen | Descripción | Prompt |
|--------|-------------|--------|
| Lucas retrato | Retrato frontal de Lucas | "Un retrato de Lucas, adolescente alegre, pelo castaño despeinado, ojos azules, camiseta amarilla, jeans azules, estilo 3D cartoon Pixar, fondo blanco" |
| Lucas caminando | Lucas caminando por la calle | "Lucas caminando por la calle, estilo 3D cartoon, fondo ciudad, iluminación suave" |
| Lucas en cafetería | Lucas tomando café en terraza | "Lucas tomando café en terraza, estilo 3D cartoon Pixar, fondo cafetería" |
| Lucas con amigos | Lucas con amigos en el parque | "Lucas con amigos en el parque, estilo cartoon 3D, alegría, colores vivos" |

## Estructura de salida

```
images/
├── output/
│   ├── generated_20261231_123456.jpg
│   ├── generated_20261231_123457.jpg
│   └── ...
└── input/
    └── reference.jpg (opcional)
```

---

## ✅ Paso 3 completado

Ahora tienes imágenes de Lucas generadas. El siguiente paso es:

🔗 [Paso 4: Generar vídeos](./paso-4-generar-videos.md)