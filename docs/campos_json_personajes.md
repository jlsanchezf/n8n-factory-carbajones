# 📋 Campos del JSON de Personajes — Documentación Técnica

Este documento describe la estructura de los archivos JSON individuales de personajes, ubicados en:

```
poc/poc-1-carbajones/personajes_json/<ID>.json
```

Cada archivo JSON contiene toda la información necesaria para generar un personaje con SDXL 1.0 + IP-Adapter en Vultr L40S.

---

## 1. Estructura de un JSON de personaje

```json
{
  "id": "P001",
  "nombre": "Lucas",
  "genero": "masculino",
  "edad": 15,
  "grupo_edad": "hasta_18",
  "etnia_pelo": "castaño",
  "origen": "europeo",
  "altura_m": 1.68,
  "complexion": "delgado",
  "ojos": "azul",
  "estilo_pelo": "despeinado",
  "barba": null,
  "rasgos_distintivos": "orejas prominentes",
  "expresion_default": "sonrisa",
  "ropa": "camiseta amarilla con dibujos",
  "accesorios": "gorra negra hacia atrás",
  "vistas_sugeridas": "frontal,perfil,cuerpo_entero",
  "foto_referencia": "no",
  "notas": "Personaje principal",
  "fotos_referencias": null,
  "metadata": {
    "fuente": "personajes_plantilla_unicos.csv",
    "version": "1.0",
    "campos_requeridos_para_generacion": [
      "id", "nombre", "genero", "edad", "grupo_edad",
      "etnia_pelo", "origen", "altura_m", "complexion",
      "ojos", "estilo_pelo", "rasgos_distintivos",
      "expresion_default", "ropa", "accesorios"
    ]
  }
}
```

---

## 2. Tabla de campos

| Campo | Tipo | Obligatorio | Descripción | Ejemplo |
|-------|------|-------------|-------------|---------|
| `id` | string | **SÍ** | Identificador único del personaje (clave del fichero) | `"P001"` |
| `nombre` | string | **SÍ** | Nombre del personaje | `"Lucas"` |
| `genero` | string | **SÍ** | Género del personaje | `"masculino"`, `"mujer"` |
| `edad` | integer | **SÍ** | Edad en años | `15` |
| `grupo_edad` | string | **SÍ** | Grupo etario: `hasta_18`, `adulto`, `senior` | `"hasta_18"` |
| `etnia_pelo` | string | **SÍ** | Color/tipo de pelo | `"castaño"`, `"moreno"`, `"rubio"`, `"pelirrojo"` |
| `origen` | string | **SÍ** | Origen étnico/nacional | `"europeo"`, `"latino"`, `"árabe"`, `"nórdico"`, `"asiático"` |
| `altura_m` | float | **SÍ** | Altura en metros (máx: 1.85 hombres, 1.75 mujeres) | `1.68` |
| `complexion` | string | **SÍ** | Complexión física | `"delgado"`, `"atletico"`, `"robusto"`, `"curvada"` |
| `ojos` | string | **SÍ** | Color de ojos | `"azul"`, `"marrón"`, `"verde"`, `"avellana"`, `"azul claro"` |
| `estilo_pelo` | string | **SÍ** | Estilo y corte de pelo | `"despeinado"`, `"ondulado largo"`, `"corto y rizado"` |
| `barba` | string | NO | Barba/bigote si aplica | `"barba gris recortada"`, `null` |
| `rasgos_distintivos` | string | **SÍ** | Rasgos físicos distintivos | `"orejas prominentes"`, `"lunar en mejilla izquierda"` |
| `expresion_default` | string | **SÍ** | Expresión facial por defecto | `"sonrisa"`, `"confiada"`, `"sereno"` |
| `ropa` | string | **SÍ** | Vestimenta principal | `"camiseta amarilla con dibujos"`, `"traje pantalón gris"` |
| `accesorios` | string | NO | Accesorios | `"gorra negra hacia atrás"`, `"reloj de plata"`, `null` |
| `vistas_sugeridas` | string | **SÍ** | Vistas a generar separadas por coma | `"frontal,perfil,cuerpo_entero"` |
| `foto_referencia` | string | **SÍ** | `"sí"` si hay foto real, `"no"` si es inventado | `"sí"`, `"no"` |
| `mirada_hacia` | string | **SÍ** | Dirección de mirada del personaje. `izquierda` = mira hacia la izquierda, `derecha` = mira hacia la derecha, `frente` = mira al frente. Útil para entrevistas: el periodista mira a derecha, los entrevistados a izquierda | `"izquierda"`, `"derecha"`, `"frente"` |
| `pose_default` | string | **SÍ** | Pose por defecto del personaje. Ver `docs/poses/enum_poses.md` para la lista completa de valores válidos. | `"frontal_neutral"`, `"entrevista_escucha"`, `"entrevista_habla"`, etc. |
| `notas` | string | NO | Notas adicionales | `"Personaje principal"`, `"Origen árabe, foto real"` |
| `fotos_referencias` | string | NO | Rutas de imágenes de referencia separadas por `\|` | `"images/input/referencias/P006_frente.jpg\|images/input/referencias/P006_perfil.jpg"` |
| `metadata` | objeto | NO | Metadatos del archivo (no se usa en generación) | Ver sección 3 |

---

## 3. Campo `metadata`

Contiene información administrativa del archivo, no se usa en la generación de imágenes:

| Subcampo | Tipo | Descripción |
|----------|------|-------------|
| `fuente` | string | Archivo CSV de origen | `"personajes_plantilla_unicos.csv"` |
| `version` | string | Versión del esquema JSON | `"1.0"` |
| `campos_requeridos_para_generacion` | array | Lista de campos obligatorios para generar | `["id", "nombre", "genero", ...]` |

---

## 4. Reglas de validación

### Alturas máximas
| Género | Altura máxima |
|--------|--------------|
| Hombre | 1.85 m |
| Mujer | 1.75 m |

### Valores válidos para `grupo_edad`
- `hasta_18` — Personas menores o iguales a 18 años
- `adulto` — Personas de 19 a 64 años
- `senior` — Personas de 65 años en adelante

### Valores válidos para `foto_referencia`
- `"sí"` — El personaje se basa en una foto real (requiere `fotos_referencias`)
- `"no"` — El personaje se inventa desde texto (no se usa IP-Adapter)

---

## 5. Cómo añadir un nuevo personaje

### Opción A: Editar el CSV y regenerar JSON

1. Añade una fila a `poc/poc-1-carbajones/personajes_plantilla_unicos.csv`
2. Ejecuta: `python3 scripts/csv_to_json.py`
3. Se creará/actualizará `poc/poc-1-carbajones/personajes_json/<ID>.json`

### Opción B: Crear el JSON directamente

Crea un archivo `poc/poc-1-carbajones/personajes_json/P056.json` con la estructura de la sección 1.

Ejemplo mínimo:

```json
{
  "id": "P056",
  "nombre": "Carmen",
  "genero": "mujer",
  "edad": 45,
  "grupo_edad": "adulto",
  "etnia_pelo": "castaño",
  "origen": "europeo",
  "altura_m": 1.65,
  "complexion": "atletico",
  "ojos": "verdes",
  "estilo_pelo": "corto bob",
  "barba": null,
  "rasgos_distintivos": "lunar en el cuello",
  "expresion_default": "amable",
  "ropa": "vestido floral",
  "accesorios": "collare de perlas",
  "vistas_sugeridas": "frontal,perfil,cuerpo_entero",
  "foto_referencia": "no",
  "notas": "Nuevo personaje secundario",
  "fotos_referencias": null,
  "metadata": {
    "fuente": "creado manualmente",
    "version": "1.0",
    "campos_requeridos_para_generacion": []
  }
}
```

### Opción C: Con foto de referencia

```json
{
  "id": "P057",
  "nombre": "Mei",
  "genero": "mujer",
  "edad": 29,
  "grupo_edad": "adulto",
  "etnia_pelo": "rubio",
  "origen": "asiático",
  "altura_m": 1.60,
  "complexion": "delgado",
  "ojos": "marro",
  "estilo_pelo": "corto pixie",
  "barba": null,
  "rasgos_distintivos": "pómulos altos",
  "expresion_default": "serena",
  "ropa": "chaqueta de cuero negro",
  "accesorios": "gafas de sol",
  "vistas_sugeridas": "frontal,perfil,cuerpo_entero",
  "foto_referencia": "sí",
  "notas": "Personaje basado en foto real",
  "fotos_referencias": "images/input/referencias/P057_frente.jpg|images/input/referencias/P057_perfil.jpg|images/input/referencias/P057_cuerpo.jpg",
  "metadata": {
    "fuente": "creado manualmente",
    "version": "1.0",
    "campos_requeridos_para_generacion": []
  }
}
```

---

## 6. Flujo de generación con el script

```bash
# 1. Configurar entorno (una sola vez)
bash scripts/setup_vultr.sh

# 2. Convertir CSV a JSON (una sola vez, o cuando añadas personajes)
python3 scripts/csv_to_json.py

# 3. Generar un personaje específico
bash scripts/generate_character.sh P001

# 4. Generar con vistas específicas
bash scripts/generate_character.sh P006 --views frontal,perfil,cuerpo_entero --steps 25

# 5. Generar Character Sheet
bash scripts/generate_character.sh P001 --views character_sheet --steps 25
```

El script lee el JSON, construye el prompt maestro automáticamente y usa las referencias de IP-Adapter configuradas en `fotos_referencias`.

---

## 7. Estructura de archivos en el proyecto

```
poc/poc-1-carbajones/
├── personajes_plantilla_unicos.csv   # CSV fuente (una fila por personaje)
├── personajes_json/                  # JSON individuales (uno por personaje)
│   ├── P001.json
│   ├── P002.json
│   └── ...
├── mascotas_plantilla.csv            # CSV de mascotas
└── matriz-produccion-personajes.md   # Documentación de volúmenes de producción

scripts/
├── csv_to_json.py                    # Convierte CSV a JSON individuales
├── generate_character.sh             # Genera imágenes por ID (lee JSON)
└── setup_vultr.sh                    # Configura entorno en Vultr
```

---

**Fecha:** 31 de diciembre de 2026  
**Versión:** 1.0
