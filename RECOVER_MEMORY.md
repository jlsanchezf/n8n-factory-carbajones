# RECOVER_MEMORY.md — Proyecto carbajones

## 🎯 Resumen Ejecutivo

Este documento es la memoria de trabajo del proyecto **carbajones** (generación de imágenes y vídeo con IA para personajes cartoon en Oviedo). Contiene toda la información necesaria para reanudar el trabajo sin pérdida de contexto.

**Última actualización:** 31 de diciembre de 2026

---

## 1. Estado Actual del Proyecto

### Archivos en el Proyecto
Todos los archivos están en `/home/ubuntu/proyectos/carbajones/`. El proyecto está en **fase de prospección y análisis**, sin código de producto implementado aún.

### Repositorio GitHub para sincronización con Vultr
- **Repositorio privado:** `git@github.com:jlsanchezf/n8n-factory-carbajones.git`
- **Branch de producción:** `master` (solo archivos funcionales para desplegar en Vultr)
- **Branch de documentación:** `sync-vultr` (todos los .md de investigación, análisis, GAPs, etc.)
- **URL:** `https://github.com/jlsanchezf/n8n-factory-carbajones`
- **Acceso:** SSH con clave `/home/ubuntu/.ssh/id_ed25519_github` (configurada en `~/.ssh/config`)

Archivos en `master` (listos para clonar en Vultr):
- `scripts/setup_vultr.sh` — Configuración completa del entorno (dependencias, SDXL 1.0, IP-Adapter)
- `scripts/generate_character.sh` — Generación de imágenes por ID de personaje (lee JSON)
- `scripts/csv_to_json.py` — Convierte CSV a JSON individuales por personaje
- `docs/campos_json_personajes.md` — Documentación de campos del JSON
- `carbajones/images/.env.example` — Plantilla de variables de entorno
- `poc/poc-1-carbajones/personajes_json/` — 55 JSON individuales (uno por personaje, nombre = ID)
- `poc/poc-1-carbajones/personajes_plantilla_unicos.csv` — 55 personajes con rasgos
- `poc/poc-1-carbajones/mascotas_plantilla.csv` — 10 mascotas
- `.gitignore` — Excluye .env, claves, imágenes generadas, logs

Comando para clonar en Vultr:
```bash
git clone -b master git@github.com:jlsanchezf/n8n-factory-carbajones.git ~/carbajones
```

---

## 📄 Sistema de Personajes (JSON)

### Flujo de trabajo
1. **CSV fuente:** `poc/poc-1-carbajones/personajes_plantilla_unicos.csv` (55 filas)
2. **Conversión:** `python3 scripts/csv_to_json.py` → genera 55 JSON en `personajes_json/`
3. **Generación:** `bash scripts/generate_character.sh P001` — lee el JSON y genera imágenes con SDXL + IP-Adapter

### Estructura del JSON por personaje (`poc/poc-1-carbajones/personajes_json/P001.json`)

| Campo | Tipo | Obligatorio | Descripción |
|-------|------|-------------|-------------|
| `id` | string | SÍ | Identificador único (clave del fichero) | `"P001"` |
| `nombre` | string | SÍ | Nombre del personaje | `"Lucas"` |
| `genero` | string | SÍ | `"masculino"`, `"mujer"` |
| `edad` | integer | SÍ | Edad en años | `15` |
| `grupo_edad` | string | SÍ | `hasta_18`, `adulto`, `senior` |
| `etnia_pelo` | string | SÍ | `"castaño"`, `"moreno"`, `"rubio"`, `"pelirrojo"` |
| `origen` | string | SÍ | `"europeo"`, `"latino"`, `"árabe"`, `"nórdico"`, `"asiático"` |
| `altura_m` | float | SÍ | Altura en metros (máx 1.85 hombres, 1.75 mujeres) |
| `complexion` | string | SÍ | `"delgado"`, `"atletico"`, `"robusto"`, `"curvada"` |
| `ojos` | string | SÍ | `"azul"`, `"marrón"`, `"verde"`, `"avellana"` |
| `estilo_pelo` | string | SÍ | Estilo de pelo | `"despeinado"`, `"ondulado largo"` |
| `barba` | string | NO | `null` si no tiene barba |
| `rasgos_distintivos` | string | SÍ | Rasgos físicos distintivos |
| `expresion_default` | string | SÍ | Expresión facial por defecto |
| `ropa` | string | SÍ | Vestimenta principal |
| `accesorios` | string | NO | Accesorios, `null` si no tiene |
| `vistas_sugeridas` | string | SÍ | `"frontal,perfil,cuerpo_entero"` |
| `foto_referencia` | string | SÍ | `"sí"` o `"no"` |
| `notas` | string | NO | Notas adicionales |
| `fotos_referencias` | string | NO | Rutas separadas por `\|` | `"img/frente.jpg\|img/perfil.jpg"` |
| `mirada_hacia` | string | SÍ | `"izquierda"`, `"derecha"`, `"frente"` |
| `pose_default` | string | SÍ | Ver `docs/poses/enum_poses.md` | `"frontal_neutral"`, `"entrevista_escucha"`, etc. |
| `metadata` | objeto | NO | Metadatos administrativos |

### Estadísticas rápidas (55 personajes)
- Hombres: 27 (49%) | Mujeres: 28 (51%)
- Castaño: 22 | Moreno: 16 | Rubio: 12 | Pelirrojo: 5
- Hasta 18 años: 7 | Adultos: 35 | Senior: 7
- Con foto de referencia: 6 | Sin foto: 49

---

## 🖼️ Scripts Funcionales

### `scripts/setup_vultr.sh`
Configura todo el entorno en Vultr L40S:
- Instala dependencias del sistema y Python
- Descarga SDXL 1.0 base y IP-Adapter
- Crea directorios y archivo `.env`

### `scripts/generate_character.sh`
Genera imágenes de un personaje por ID usando el **prompt maestro de estilo cómic europeo/editorial** (Franco-Belga, línea clara, NOT chibi):

```bash
bash scripts/generate_character.sh P001
bash scripts/generate_character.sh P006 --views frontal,perfil,cuerpo_entero --steps 25
bash scripts/generate_character.sh P001 --views character_sheet --steps 25
```

Usa IP-Adapter con las referencias de `fotos_referencias` para mantener consistencia entre vistas.

### Estilo visual: Cómic Europeo / Editorial (Pachetoons)

El prompt maestro utiliza el siguiente **STYLE_LOCK** (idéntico en las 200 llamadas para garantizar homogeneidad):

> Authentic 2D European comic book illustration, Franco-Belgian bande dessinée and Pachetoons-inspired editorial comic style. Natural human proportions with slightly stylized realistic comic anatomy, NOT chibi, NOT exaggerated big-head cartoon. Bold, confident black ink linework with delicate hand-drawn hatching, varied line weight, and subtle ink shading. Flat, rich vibrant colors with crisp, hard-edged cel shading, fine cross-hatching for texture, and subtle paper-like ink grain. Friendly, natural expressive facial features, realistic eye-to-head proportions, realistic human anatomy. Completely isolated on a 100% transparent background, no drop shadows, no scenery, no text, no borders.

**NEGATIVE_CONSTRAINTS:**
No background, no Indiana Jones fedora, no explorer jacket, no text, no watermarks, no realistic photo rendering, no 3D CGI, chibi, oversized head, giant cartoon eyes, baby proportions, toddlers, preschool cartoon style, toddler drawing, Pixar, Disney, 3D CGI, text, watermarks, frame, background scenery, drop shadow, white outline.

**Documentación:** `docs/campos_json_personajes.md` y `docs/poses/enum_poses.md`

### `--pose <valor_enum>`
Genera el personaje con una pose específica del enum de poses. Si no se especifica, usa el `pose_default` del JSON del personaje.

Poses disponibles:
- `frontal_neutral` — Mirando al frente, expresión neutral (referencia principal)
- `perfil_izquierda` / `perfil_derecha` — Perfiles laterales para animación
- `entrevista_escucha` — Escuchando, inclinado hacia el interlocutor (mira a izquierda)
- `entrevista_habla` — Hablando, gesticulando (mira a izquierda)
- `entrevista_piensa` — Mano en barbilla, reflexivo
- `entrevista_asiente` — Asentimiento suave
- `entrevista_sonrisa` — Sonrisa amable
- `sentado_relax` — Sentado, relajado
- `de_pie_brazos_cruzados` — Actitud segura, brazos cruzados
- `caminando` — En medio de un paso
- `manos_en_bolsillos` — Casual, manos en bolsillos

Cada pose tiene su propio archivo `.md` en `docs/poses/` que explica exactamente qué implica en el prompt.

Ejemplos:
```bash
bash scripts/generate_character.sh P001 --pose entrevista_escucha --views frontal
bash scripts/generate_character.sh P002 --pose perfil_izquierda --views perfil
bash scripts/generate_character.sh P001 --pose caminando --views cuerpo_entero
```

**Nota para entrevistas:** Lucas (P001, periodista) tiene `mirada_hacia=derecha` y `pose_default=frontal_neutral`. Los personajes entrevistados tienen `mirada_hacia=izquierda` y `pose_default=entrevista_escucha` (u otra pose de entrevista), para que en el montaje final se miren entre sí naturalmente.

---

## 📄 Sistema de Poses (Enum)

Los archivos `.md` individuales en `docs/poses/` documentan cada pose:

| Archivo | Pose | Uso |
|---------|------|-----|
| `enum_poses.md` | Catálogo completo | Lista todas las poses válidas |
| `frontal_neutral.md` | Referencia base | Vista principal, ancla de identidad |
| `perfil_izquierda.md` | Perfil izquierdo | Vistas laterales |
| `perfil_derecha.md` | Perfil derecho | Vistas laterales opuestas |
| `entrevista_escucha.md` | Entrevista - escuchar | Personaje entrevistado escuchando |
| `entrevista_habla.md` | Entrevista - hablar | Personaje entrevistado hablando |
| `entrevista_piensa.md` | Entrevista - pensar | Reflexión antes de responder |
| `entrevista_asiente.md` | Entrevista - asentir | Confirmación, acuerdo |
| `entrevista_sonrisa.md` | Entrevista - sonreír | Saludo, momento positivo |
| `sentado_relax.md` | Sentado relajado | Cafetería, banco, sala de espera |
| `de_pie_brazos_cruzados.md` | Brazos cruzados | Actitud segura, autoridad |
| `caminando.md` | Caminando | Escenas de calle, tránsito |
| `manos_en_bolsillos.md` | Manos en bolsillos | Postura casual, informal |

---


## 🖼️ Páginas del POC en Wiki.js

| Página | Ruta Wiki.js | Contenido |
|--------|-------------|-----------|
| Índice | `proyectos/carbajones/poc/poc-1-carbajones` | Índice principal del POC-1 |
| Paso 1 | `paso-1-configuracion-vps` | VPS Vultr L40S + SDXL 1.0 local |
| Paso 2 | `paso-2-instalar-dependencias` | Dependencias y generar imágenes de Lucas |
| Paso 3 | `paso-3-generar-imagenes` | Generar imágenes de personajes |
| Paso 4 | `paso-4-generar-videos` | Generar imágenes y vídeos |
| Paso 5 | `paso-5-montaje-final` | Montaje final y conclusiones |
| Prompt Maestro | `prompt-maestro-personajes` | Plantilla de texto para 200 personajes |
| Referencia Fotográfica | `referencia-foto-personaje` | Cómo usar fotos reales + IP-Adapter |
| Personajes Inventados | `personajes-inventados-desde-cero` | Generar desde cero sin foto real |
| Matriz de Producción | `matriz-produccion-personajes` | Cuántas imágenes por tipo, Character Sheet |

URL base Wiki.js: `http://localhost:3000/proyectos/carbajones/poc/poc-1-carbajones` (vía túnel SSH puerto 3000)

---

## 🖥️ Configuración VPS (Vultr)

### Sistema Actual (VPS local)
- **Sistema operativo:** Ubuntu 26.04 LTS (7.0.0-56-generic)
- **Python:** 3.14.4
- **RAM:** 7.6 GiB
- **CPU:** 4 núcleos
- **Disco:** 35 GB disponible
- **GPU:** No hay GPU NVIDIA en el VPS local

### Recomendación de GPU en Vultr

| GPU | VRAM | Uso Recomendado | Costo Aprox. por Hora |
|-----|------|-----------------|----------------------|
| NVIDIA L40S | 48 GB | Ideal para SDXL 1.0, IP-Adapter, LoRA | ~$1.00-1.50/hora |
| NVIDIA A40 | 48 GB | Similar a L40S, más barato | ~$0.80-1.20/hora |
| NVIDIA A100 | 40-80 GB | Para máxima calidad y velocidad | ~$1.50-3.00/hora |

**Recomendación:** Empezar con **L40S (48 GB)** para el POC.

### Persistencia en Vultr
**Sí, es persistente.** Puedes apagar la instancia y levantarla después sin perder nada. Solo pagas las horas de GPU encendida.

---

## 🧠 Modelos de IA

### Generación de Imágenes
- **SDXL 1.0** — Código abierto, calidad buena para cartoon 2D, ~8-10 GB VRAM base
- **Flux.1 [schnell]** — Alternativa futura, más rápida, ~16-24 GB VRAM
- **Flux.1 [dev]** — Alternativa futura, mejor calidad, ~24-32 GB VRAM

### Generación de Vídeo
- **Wan 2.2** — Video real (movimiento, no solo imágenes estáticas)
- **WanGP** — Interfaz de ejecución y gestión de Wan

---

## 📋 Estado de las Investigaciones de GAPs

Todos los 13 GAPs investigados y completados (GAP-G1 a GAP-G13, GAP-WANGP).

---

## ⏱️ Estimación de Tiempos y Costes (SDXL 1.0 en Vultr L40S)

### Con multiplicador x5 (Character Sheets + variantes)

| Concepto | Cantidad | Tiempo estimado |
|----------|----------|-----------------|
| Imágenes con texto puro | ~180 | ~21-30 min |
| Imágenes con IP-Adapter | ~745 | ~112-162 min |
| **TOTAL GPU** | **~925 imágenes** | **~3.5 - 5.5 horas** |

**Coste estimado:** ~$4.00 - $6.00 (con 250 € de bienvenida de Vultr entra sobrado)

---

## 🎯 Próximos Pasos Inmediatos

1. **Clonar en Vultr:** `git clone -b master git@github.com:jlsanchezf/n8n-factory-carbajones.git ~/carbajones`
2. **Desplegar Vultr L40S** (Ubuntu 22.04/24.04, 48 GB VRAM)
3. **Ejecutar setup:** `bash scripts/setup_vultr.sh`
4. **Convertir CSV a JSON:** `python3 scripts/csv_to_json.py`
5. **Generar personajes:** `bash scripts/generate_character.sh P001`
6. **Documentar resultados** en Wiki.js

---

**Estado:** Listo para comenzar la fase de implementación con SDXL 1.0 en Vultr L40S.

**Fecha de última actualización:** 31 de diciembre de 2026

**Responsable:** Usuario (cliente) - Arquitecto de Software (OpenCode)