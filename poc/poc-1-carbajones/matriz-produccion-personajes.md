# 🎯 Matriz de Producción de Imágenes por Personaje

Este documento define **cuántas imágenes generar por tipo de personaje**, qué vistas y variantes incluir, y cómo organizar el trabajo de generación antes de desplegar en Vultr L40S.

Está basado en la especificación del proyecto: personajes principales con identidad visual estable, secundarios con menor detalle, figurantes con acciones básicas y multitudes como ambiente.

---

## 1. Matriz de producción por tipo de personaje

| Tipo | Vistas base | Expresiones | Poses | Outfits | Imágenes aprox. por personaje | Foto referencia |
|------|-------------|-------------|-------|---------|-------------------------------|-----------------|
| **Personajes principales** | Frontal, Perfil, Trasero | 4-6 (neutro, feliz, triste, enojado, sorprendido, pensativo) | 3-5 (caminando, sentado, hablando, gesticulando, interactuando) | 1-2 | **15-25** | Sí (recomendada para consistencia) |
| **Personajes secundarios** | Frontal, Perfil | 2-3 (neutro, feliz, serio) | 2-3 (caminando, parado, interactuando) | 1 | **6-10** | Opcional |
| **Figurantes** | Frontal, Perfil | 1-2 (neutro, acción) | 1-3 (caminando, sentado, comprando, etc.) | 1 | **3-6** | No (inventado por texto) |
| **Multitudes** | Grupo (2-6 personas) | 1 | 1 (estática o en movimiento leve) | 1 | **1-3 por grupo** | No |

### Ejemplo: Personaje principal "Lucas"

| Imagen | Vista | Expresión | Pose | Uso |
|--------|-------|-----------|------|-----|
| 01 | Frontal busto | Neutro | Parado | Referencia principal |
| 02 | Perfil busto | Neutro | Parado | Vista de lado |
| 03 | Trasero busto | Neutro | Parado | Vista de espaldas |
| 04 | Frontal cuerpo entero | Sonriente | Caminando | Escena calle |
| 05 | Frontal cuerpo entero | Hablando | Gesticulando | Diálogo |
| 06 | Frontal cuerpo entero | Sentado | En terraza | Escena cafetería |
| 07 | Perfil cuerpo entero | Caminando | Caminando | Movimiento lateral |
| 08 | Frontal cuerpo entero | Sorprendido | Manos en cara | Reacción |
| ... | ... | ... | ... | ... |

---

## 2. Character Sheet / Model Sheet (varias poses en un mismo fichero)

### ¿Qué es?

Una **Character Sheet** (o Model Sheet) es una sola imagen que contiene **varias vistas y poses del mismo personaje** dispuestas en una plantilla organizada. Sirve como referencia visual única para todos los artistas, modelos de IA y procesos de generación posteriores.

### Ventajas en este proyecto

- **Consistencia garantizada:** Todas las vistas comparten la misma iluminación, proporciones, colores y estilo.
- **Referencia maestra:** Se usa como `image_reference` en IP-Adapter para generar nuevas poses sin perder la identidad.
- **Menor número de llamadas:** Una sola generación produce múltiples vistas útiles.
- **Portabilidad:** Un solo archivo por personaje que encapsula su identidad visual.

### Estructura sugerida de una Character Sheet

```
+-------------------------------------------------------------+
|                    NOMBRE DEL PERSONAJE                     |
+-------+-------+-------+-------+-------+-------+-------+-------+
| Vista | Vista | Vista | Expr. | Expr. | Expr. | Pose  | Pose  |
| Frontal| Perfil| Trasero| Feliz | Serio | Sorpr.| Camin.| Sent. |
+-------+-------+-------+-------+-------+-------+-------+-------+
| Cuerpo | Cuerpo | Detalle | Detalle | Ropa | Acc. | Voz | Nota |
| Entero | Entero | Ojos | Boca | Detalle | Detalle | ID | ID |
+-------------------------------------------------------------+
```

### Cómo generarla con SDXL + IP-Adapter

**Opción A: Generación directa (una llamada)**
- Prompt que solicite explícitamente "character sheet", "model sheet", "multiple views of the same character", "reference sheet".
- SDXL puede generar varias vistas en una sola imagen si el prompt es claro.

**Opción B: Ensamblado posterior (recomendado para consistencia)**
1. Generar cada vista por separado (frontal, perfil, expresiones, poses).
2. Ensamblarlas en una sola imagen con PIL/Pillow o ImageMagick.
3. Usar esa Character Sheet como referencia maestra para futuras generaciones del personaje.

### Ejemplo de prompt para Character Sheet (SDXL)

```
2D comic cartoon illustration, Pachetoons-inspired style. Bold black ink outlines, flat vibrant colors, crisp cel-shading. Character sheet of [NOMBRE], [DESCRIPCIÓN FÍSICA]. Multiple views: front-facing bust, left-side profile bust, back view bust, full-body standing pose, full-body walking pose, full-body sitting pose. Expressive facial features: neutral smile, happy smile, surprised, talking. Isolated on pure transparent background, no scenery, no text, no drop shadow. Organized grid layout, clean separation between views.
```

Negative prompt:
```
No background, no scenery, no text, no watermarks, no realistic photo rendering, no 3D CGI, inconsistent character, different characters, mixed styles
```

---

## 3. Flujo de generación recomendado

Para cada personaje principal:

```
Paso 1: Generar Character Sheet (una imagen con todas las vistas base)
         ↓
Paso 2: Usar la Character Sheet como referencia IP-Adapter
         para generar variantes individuales si se necesitan
         en alta resolución o poses específicas sueltas.
         ↓
Paso 3: Guardar en output/personajes/<id>/character_sheet.png
         ↓
Paso 4: Guardar vistas sueltas en output/personajes/<id>/vistas/
```

Para personajes secundarios y figurantes:
- Generación directa por texto (sin foto de referencia).
- Character Sheet opcional si se reutilizan mucho.

---

## 4. Estructura de archivos recomendada

```
/home/ubuntu/proyectos/carbajones/
├── datos/
│   └── personajes_200.csv          # Lista de personajes con rasgos
├── images/
│   ├── input/referencias/          # Fotos reales de personajes (si las hay)
│   │   ├── lucas_frente.jpg
│   │   └── lucas_perfil.jpg
│   ├── output/personajes/          # Imágenes generadas
│   │   ├── lucas_01/
│   │   │   ├── character_sheet.png     # Todas las vistas en un fichero
│   │   │   ├── vistas/
│   │   │   │   ├── frontal.png
│   │   │   │   ├── perfil.png
│   │   │   │   ├── trasero.png
│   │   │   │   ├── expresion_feliz.png
│   │   │   │   └── caminando.png
│   │   │   └── metadata.json           # Rasgos, prompts usados, modelo
│   │   ├── secundario_02/
│   │   │   └── ...
│   │   └── figurante_03/
│   │       └── ...
│   └── output/escenarios/          # Escenarios de Oviedo
├── models/
│   ├── sdxl-base-1.0/
│   └── ip-adapter/
├── scripts/
│   └── generar_lote_personajes.py  # Script de generación en lote
└── .env
```

### Ejemplo de `metadata.json` por personaje

```json
{
  "id": "lucas_01",
  "nombre": "Lucas",
  "tipo": "principal",
  "edad": 15,
  "genero": "masculino",
  "etnia": "caucasico",
  "pelo": "castaño despeinado",
  "ojos": "azules cielo",
  "ropa": "camiseta amarilla, jeans azules, zapatillas blancas",
  "estilo": "Pachetoons 2D comic",
  "modelo_usado": "stabilityai/stable-diffusion-xl-base-1.0",
  "ip_adapter_usado": true,
  "fecha_creacion": "2026-12-31",
  "vistas": ["frontal", "perfil", "trasero", "cuerpo_entero"],
  "expresiones": ["neutro", "feliz", "sorprendido"],
  "poses": ["parado", "caminando", "sentado"]
}
```

---

## 5. Volumen estimado de imágenes (POC inicial)

Si empezamos con un conjunto reducido para validar:

| Tipo | Cantidad | Imágenes por tipo | Total aprox. |
|------|----------|-------------------|--------------|
| Principales | 5 personajes | 20 cada uno | 100 |
| Secundarios | 10 personajes | 8 cada uno | 80 |
| Figurantes | 20 personajes | 4 cada uno | 80 |
| Multitudes | 5 grupos | 2 cada uno | 10 |
| **Total** | | | **~270 imágenes** |

Esto permite validar el flujo antes de escalar a los 200 personajes completos.

---

## 6. Integración con el POC carbajones

| Paso | Archivo Wiki.js | Relación con este documento |
|------|----------------|------------------------------|
| Paso 1 | `paso-1-configuracion-vps` | VPS Vultr L40S + SDXL 1.0 local |
| Paso 2 | `paso-2-instalar-dependencias` | diffusers, IP-Adapter, Pillow |
| Paso 3 | `paso-3-generar-imagenes` | ← Aquí se aplica esta matriz de producción |
| Prompt Maestro | `prompt-maestro-personajes` | Plantilla de texto para cada imagen |
| Referencia Foto | `referencia-foto-personaje` | Cómo usar fotos reales + IP-Adapter |
| Personajes Inventados | `personajes-inventados-desde-cero` | Cómo generar sin foto real |
| **Esta página** | `matriz-produccion-personajes` | **Cuántas imágenes y qué tipo generar** |

---

**URL en Wiki.js:** `http://localhost:3000/proyectos/carbajones/poc/poc-1-carbajones/matriz-produccion-personajes` (vía túnel SSH puerto 3000)

**Fecha:** 30 de diciembre de 2026

**Responsable:** Usuario (cliente) — especificación de volúmenes y tipos de imagen por personaje.