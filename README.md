# Cartoon Character Generator

## 🎯 Propósito

Sistema completo para generar y gestionar personajes cartoon con IA, utilizando Stable Diffusion XL e IP-Adapter. Permite crear personajes con identidad visual consistente y generar imágenes automáticamente.

## 📁 Estructura del proyecto

```
cartoon_generator/
├── api/                          # API REST principal
├── database/                     # Modelos y configuración BD
├── engine/                       # Motor de generación (Colab/Kaggle)
├── notebooks/                      # Notebook de Google Colab
├── storage/
│   ├── characters/               # Imágenes de referencia
│   └── generations/              # Imágenes generadas
├── scripts/
├── images/                       # (Proyecto anterior - Google AI)
├── api/main.py
├── api/routers/
├── cli.py
├── requirements.txt
├── Dockerfile
├── docker-compose.yml
├── .env.example
├── .env
├── README.md
└── scripts/
    ├── install.sh
    └── start.sh
```

## 🔧 Tecnologías

| Tecnología | Uso |
|------------|-----|
| Python 3.11+ | Entorno principal |
| FastAPI | API REST |
| SQLAlchemy | ORM de base de datos |
| SQLite | Base de datos |
| Stable Diffusion XL | Modelo de generación |
| IP-Adapter | Preservar identidad del personaje |
| Diffusers | Pipeline de Hugging Face |
| Celery | Cola de tareas (async) |
| Docker | Despliegue |

## 🚀 Instalación

```bash
cd /home/ubuntu/proyectos/cartoon_generator

# 1. Ejecutar script de instalación
chmod +x scripts/install.sh
./scripts/install.sh

# 2. Editar .env con tu configuración
nano .env

# 3. Iniciar el servidor
./scripts/start.sh
# O directamente:
uvicorn api.main:app --reload
```

## 📚 Uso

### API REST

**Crear personaje:**
```bash
curl -X POST "http://localhost:8000/api/characters" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Lucas",
    "style": "3D cartoon",
    "physical_description": {
      "hair": "Castaño, despeinado",
      "eyes": "Azules, grandes",
      "clothing": "Camiseta amarilla, jeans azules"
    }
  }'
```

**Generar imagen:**
```bash
curl -X POST "http://localhost:8000/api/generations" \
  -H "Content-Type: application/json" \
  -d '{
    "character_id": 1,
    "scene": "Tomando café en una terraza",
    "expression": "sonriendo"
  }'
```

### CLI

```bash
# Listar personajes
python cli.py list-characters

# Crear personaje
python cli.py create-character

# Generar imagen
python cli.py generate
```

### Google Colab

Abre el notebook:
```
notebooks/cartoon_generator_colab.ipynb
```

Sigue las celdas para:
1. Instalar dependencias
2. Verificar GPU
3. Descargar modelos
4. Generar imágenes

## 📋 Primeros pasos

1. **Crear el personaje Lucas:**
```bash
python cli.py create-character
# Nombre: Lucas
# Estilo: 3D cartoon
# Ropa: Camiseta amarilla, jeans azules
```

2. **Subir imagen de referencia:**
   - Coloca `reference.png` en `storage/characters/lucas/`

3. **Generar 5 imágenes de prueba:**
```bash
# Usa el CLI o la API para generar:
python cli.py generate  # Repite 5 veces con diferentes escenas
```

4. **Verificar identidad visual:**
   - Comprueba que Lucas mantenga:
     - Pelo castaño
     - Ojos azules
     - Ropa (amarilla/azul)

## 🔗 Enlaces útiles

- [API Swagger](http://localhost:8000/docs)
- [ReDoc](http://localhost:8000/redoc)
- [Hugging Face SDXL](https://huggingface.co/stabilityai/stable-diffusion-xl-base-1.0)
- [IP-Adapter](https://github.com/tencent-ailab/ip-adapter)

## 📝 Notas importantes

⚠️ **Antes de usar:**
- Verifica las licencias de los modelos (SDXL, IP-Adapter)
- Configura correctamente `.env`

⚠️ **Primeras pruebas:**
- Usa prompts claros y descriptivos
- Comprueba que el personaje mantiene identidad
- Registra resultados en TODO.md

## 📈 Roadmap

- [x] Arquitectura básica
- [x] API REST con FastAPI
- [x] Base de datos SQLite
- [x] CLI funcional
- [ ] Google Colab notebook
- [ ] Pruebas con Lucas (5 imágenes)
- [ ] IP-Adapter integrado
- [ ] Validación de identidad visual

---

*Proyecto creado para uso personal. Usar responsablemente.*