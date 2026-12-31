# GAP G11 — Investigación: Biblia visual para cortos animados con IA (proyecto carbajones)

**Proyecto:** carbajones (PoC, micro, prospectivo, sin Taiga)
**Gap:** G11 — No se ha definido la biblia visual concreta (contornos, paleta, proporciones, iluminación). Es imprescindible para que todos los personajes y escenarios respeten la estética cartoon homogénea.
**Objetivo del proyecto:** Generar cortos animados de 90 segundos con personajes recurrentes que mantengan identidad visual (cara, pelo, ojos, complexión, altura, ropa, accesorios, edad aparente, voz, gestos característicos).
**Autor:** Subagente de dirección artística y diseño de personajes para animación
**Fecha:** 31 de diciembre de 2026

---

## 1. ¿Qué es una biblia visual y qué elementos debe contener?

### Definición

Una **biblia visual** (o *art bible / style guide*) es el documento de referencia único que reúne toda la información narrativa, visual y técnica de un proyecto de animación. Su función es garantizar que cualquier artista, departamento o, en este caso, cualquier modelo de generación de IA, pueda reproducir personajes, escenarios y atmósferas con el mismo aspecto independientemente de quién o qué lo ejecute. En animación tradicional se conoce como *model sheet* cuando se centra en un personaje, y como *pitch bible* o *production bible* cuando abarca el proyecto completo.

### Elementos obligatorios para un personaje (estilo cartoon)

| Sección | Contenido | Propósito en generación IA |
|---------|-----------|----------------------------|
| **Identidad** | Nombre, edad aparente, rol, personalidad, voz, gestos característicos | Ancla la personalidad en el prompt y evita deriva semántica entre generaciones |
| **Turnaround (vistas múltiples)** | Frente, 3/4 frente, perfil, 3/4 espalda, espalda (a 5 o 6 vistas) | Define la volumetría y proporciones desde cualquier ángulo de cámara |
| **Hoja de expresiones** | Neutro, sonrisa, risa, seriedad, sorpresa, enfado, tristeza, guiño | Bloquea la fisionomía facial y los gestos recurrentes |
| **Hoja de poses** | Poses típicas, caminar, correr, sentarse, gestos de manos | Establece el lenguaje corporal recurrente |
| **Paleta de colores** | Códigos hex/RGB de piel, cabello, ojos, ropa principal, ropa secundaria, acentos, materiales | Fija los colores exactos para evitar variación cromática entre tomas |
| **Contornos y línea** | Grosor de línea, presencia/ausencia de contorno negro, estilo de trazo (limpio, áspero, vectorial) | Diferencia cartoon 2D de 3D; define si hay *outline* o no |
| **Proporciones** | Relación cabeza/cuerpo (ej. 1:3, 1:4, 1:6), tamaño de ojos, nariz, orejas, altura relativa | Mantiene la silueta reconocible en cualquier encuadre |
| **Vestuario y accesorios** | Ropa habitual, variantes, joyas, gafas, objetos que porta siempre | Evita que el personaje cambie de atuendo entre generaciones |
| **Reglas de estilo** | "Siempre / Nunca" (ej. siempre ojos grandes, nunca barba, siempre zapatillas blancas) | Restringe el espacio latente del modelo para reducir alucinaciones |
| **Referencias de voz/sonido** | Descripción de timbre, tono, ritmo, gestos faciales al hablar | Vincula la identidad visual con la identidad de voz (para sincronía labial posterior) |

### Elementos obligatorios para un escenario (estilo cartoon)

| Sección | Contenido | Propósito |
|---------|-----------|-----------|
| **Referencia de entorno** | Localizaciones clave (casa, calle, parque, escuela, etc.) con vistas principales | Ancla la geografía del corto |
| **Paleta de entorno** | Colores de paredes, suelo, cielo, vegetación, objetos | Coherencia cromática personaje-escenario |
| **Iluminación** | Tipo de luz (dura/difusa), dirección, hora del día, temperatura de color, sombras (suaves/marcadas) | Define la atmósfera y evita saltos de luz entre planos |
| **Contornos y trazo de fondo** | Grosor de línea, nivel de detalle, perspectiva, profundidad de campo | Mantiene el estilo cartoon entre fondo y personaje |
| **Props y mobiliario** | Objetos recurrentes, colores y materiales | Reutilización coherente de atrezzo |
| **Cámara y encuadre** | Ángulos habituales, distancia focal equivalente, movimiento de cámara | Estética visual constante del corto |

---

## 2. Cómo definir y documentar la identidad visual de un personaje para que sea reproducible entre generaciones de IA

### Método recomendado: Character Bible Sheet (modelo de IA)

Para generación de imágenes con IA (Midjourney, Stable Diffusion, Flux, GPT-Image, etc.), la identidad visual no puede confiarse solo a un prompt de texto. Debe construirse sobre una **imagen ancla (character reference)** y un conjunto de imágenes de referencia que el modelo pueda consumir mediante `--cref` (character reference), `--sref` (style reference), ControlNet, IP-Adapter o LoRA.

**Paso a paso:**

1. **Generar el personaje ancla.** Una imagen de cuerpo completo, vista de 3/4 frente, expresión neutra, iluminación plana y uniforme, fondo liso gris medio, alta resolución, sin accesorios innecesarios. Esta es la "imagen de verdad" del personaje.
2. **Crear el turnaround.** Generar las 5 vistas (frente, 3/4, perfil, 3/4 espalda, espalda) usando la imagen ancla como referencia de personaje (`--cref`) para que el rostro y la complexión se mantengan.
3. **Crear la hoja de expresiones y poses.** Usar la imagen ancla y el turnaround como referencia para generar las expresiones y poses típicas.
4. **Extraer la paleta.** Muestrar los códigos hex exactos de piel, cabello, ojos, ropa y accesorios en la biblia.
5. **Escribir el "prompt maestro" del personaje.** Un bloque de texto repetible que incluya: etnia, edad aparente, complexión, altura, color y corte de pelo, color de ojos, forma de cara, ropa principal, accesorios, estilo de dibujo, grosor de línea, iluminación, paleta. Este bloque se reutiliza en cada generación.
6. **Definir reglas "Siempre / Nunca".** Ejemplo: "Siempre: ojos grandes y redondos, suéter de rayas rojas y blancas, zapatillas blancas. Nunca: barba, bigote, gafas, ropa negra."
7. **Versionar la biblia.** Cada cambio de diseño se versiona (v1.0, v1.1…) para que todas las generaciones posteriores usen la versión vigente.

### Ejemplo de bloque de prompt maestro (estilo cartoon 3D Pixar-like)

> Niño de 8 años, complexión delgada, estatura baja para su edad, cara redonda, ojos grandes y expresivos color avellana, pelo castaño rizado corto, piel clara con pecas ligeras, suéter de rayas horizontales rojas y blancas, pantalón vaquero azul desgastado, zapatillas blancas con cordones blancos, estilo animación 3D Pixar-like, renderOctane, iluminación suave de estudio, contornos suaves sin línea negra gruesa, paleta cálida pastel, alta calidad, 8k, personaje consistente, vista de 3/4, expresión neutra, fondo gris medio plano.

---

## 3. Elementos críticos para mantener la consistencia visual

A continuación, los elementos clasificados por nivel de criticidad para el proyecto carbajones:

### Crítico (alerta roja si falla)

1. **Paleta de colores (códigos exactos).** Es el elemento más fácil de verificar y el que más deriva entre generaciones. Sin hex fijos, el mismo personaje cambia de tono de piel o de ropa entre planos.
2. **Proporciones y silueta (cabeza/cuerpo, grosor de miembros).** Determina si el personaje se reconoce al instante, incluso de espaldas o en silhouette.
3. **Contornos y grosor de línea.** Define si el estilo es cartoon 2D (contorno marcado), 3D renderizado (contorno suave/inexistente) o híbrido. Mezclar ambos rompe la homogeneidad.
4. **Iluminación (tipo, dirección, temperatura, suavidad de sombras).** Dos planos con el mismo personaje pero distinta iluminación parecen de proyectos distintos.
5. **Estilo general (2D vector, 3D render, stop-motion, híbrido).** Elegir un estilo y documentarlo es la decisión más importante de toda la biblia.

### Importante (alerta amarilla)

6. **Ropa y accesorios recurrentes.** Cambiar de atuendo entre escenas rompe la identidad del personaje salvo que sea intencional (viaje, cambio de estación).
7. **Gestos faciales y expresiones.** Para un corto de 90 segundos, el personaje necesita un repertorio cerrado de expresiones repetibles.
8. **Edad aparente y complexión.** Deben permanecer constantes; la IA tiende a "envejecer" o "rejuvenecer" rostros entre generaciones si no se ancla.
9. **Voz y gestos al hablar.** Aunque es de audio, la descripción de timbre y ritmo debe ir en la biblia para coordinar sincronía labial y animación facial.

### Deseable (alerta verde)

10. **Poses típicas y movimiento característico.** Caminar, correr, sentarse.
11. **Profundidad de campo y grano/textura.** Para dar textura cinematográfica al corto.
12. **Ángulos de cámara y encuadre habituales.** Consistencia narrativa visual.

---

## 4. ¿Cuántas imágenes de referencia se necesitan para definir un personaje de forma inequívoca?

No existe un número mágico universal, pero la práctica profesional y los flujos de trabajo de IA actuales convergen en lo siguiente:

### Mínimo viable por personaje (recomendado para PoC)

| Tipo de imagen | Cantidad mínima | Justificación |
|----------------|-----------------|---------------|
| Imagen ancla (cuerpo completo, 3/4 frente, luz plana) | 1 | Es la referencia de verdad (`--cref` / IP-Adapter / ControlNet) |
| Turnaround (5 vistas: frente, 3/4, perfil, 3/4 espalda, espalda) | 5 | Bloquea proporciones y volumetría desde cualquier ángulo |
| Hoja de expresiones (6-8 expresiones clave) | 1 hoja compuesta o 6-8 imágenes | Bloquea la fisionomía facial y gestos recurrentes |
| Muestra de paleta (colores con códigos hex) | 1 | Referencia cromática innegociable |
| Imagen con ropa y accesorios completos | 1 (incluida en la ancla) | Define el vestuario recurrente |
| **Total mínimo** | **~8-10 imágenes por personaje** | Suficiente para anclar al modelo sin sobrecargar el flujo |

### Recomendado para producción (corto de 90 segundos)

- **12-15 imágenes por personaje:** ancla + turnaround completo + expresiones + poses + detalle de accesorios + variantes de iluminación (día/noche) + postura de caminar.
- **1 imagen de estilo por escenario:** referencia de entorno y luz para cada localización clave.
- **1 hoja de estilo general del proyecto:** define el estilo cartoon (Pixar-like, 3D, etc.) aplicable a todos los personajes y escenarios.

### Nota sobre IA

Con modelos actuales (Midjourney v6/v7, Flux, GPT-Image, Stable Diffusion XL/3.5 con ControlNet/IP-Adapter), una **única imagen ancla bien elegida** puede mantener la identidad del rostro en decenas de generaciones mediante `--cref`, pero el cuerpo, la ropa y las proporciones se desvían sin el turnaround. Por eso el mínimo de ~8-10 imágenes es el punto de equilibrio entre esfuerzo y reproducibilidad para un PoC.

---

## 5. Cómo asegurar que múltiples generaciones de IA mantengan el mismo estilo cartoon (Pixar-like, 3D, etc.)

### Estrategia de capas de control

| Capa | Técnica | Qué controla |
|------|---------|--------------|
| **Prompt maestro** | Bloque de texto repetible con estilo, iluminación, paleta, contornos | Estilo general y palabras clave |
| **Referencia de estilo (`--sref`)** | Una o varias imágenes ancla del estilo deseado | Textura, grano, acabado, render, atmósfera |
| **Referencia de personaje (`--cref` / IP-Adapter)** | Imagen ancla del personaje | Rostro, complexión, ropa, accesorios |
| **ControlNet / Canny / Depth** | Mapas de contorno, profundidad, esqueleto | Proporciones, pose, composición |
| **LoRA / Fine-tuning** | Entrenar un modelo pequeño con 15-30 imágenes del personaje y estilo | Máxima consistencia, ideal para producción |
| **Semilla fija (`--seed`)** | Número de semilla repetido | Reproducibilidad de variaciones de una misma generación |
| **Peso de referencia (`--cw`, `--sw`)** | Ajustar fuerza de referencia de personaje y estilo | Equilibrar fidelidad vs. creatividad del modelo |

### Flujo recomendado para el proyecto carbajones (PoC)

1. **Definir el estilo base:** elegir "3D cartoon Pixar-like" (o 2D vector cartoon) y crear una hoja de estilo del proyecto con 3-5 imágenes de referencia de estilo (`--sref`).
2. **Crear el personaje ancla:** 1 imagen de cuerpo completo con luz plana, fondo neutro, estilo 3D renderizado.
3. **Generar variantes con `--cref` + `--sref`:** usar la imagen ancla como referencia de personaje y la hoja de estilo como referencia de estilo en cada prompt.
4. **Ajustar pesos:** `--cw 100` (fidelidad total al personaje) para el rostro y cuerpo; `--sw` medio-alto para que el estilo no se pierda.
5. **Revisión humana:** validar cada lote de generaciones contra la biblia (paleta, proporciones, contornos, iluminación) antes de aceptar.
6. **Post-producción coherente:** aplicar el mismo grading de color y corrección de tono a todas las imágenes del corto.

### Riesgo específico de "estilo híbrido"

Si se mezclan estilos (ej. personaje 3D + fondo 2D, o cartoon con contorno + render sin contorno), el resultado se siente incoherente. La biblia debe declarar explícitamente **un solo estilo dominante** y las excepciones justificadas (ej. efectos mágicos, interfaz).

---

## Hallazgos

| # | Hallazgo | Sí/No | Justificación |
|---|----------|-------|---------------|
| 1 | Una biblia visual es el documento de referencia único que permite reproducir personajes y escenarios con el mismo aspecto independientemente del generador (humano o IA). | Sí | Confirmado por múltiples fuentes de dirección creativa y animación (model sheets, pitch bibles, production bibles). Es el estándar de la industria para evitar deriva visual. |
| 2 | Para generación IA, un prompt de texto por sí solo **no es suficiente** para garantizar identidad visual entre generaciones. | Sí | Los modelos de difusión son estocásticos; el mismo prompt produce variantes. Se requiere imagen ancla + referencias (`--cref`, `--sref`, ControlNet, IP-Adapter, LoRA). |
| 3 | Los elementos críticos de consistencia son: paleta exacta (hex), proporciones/silueta, contornos/grosor de línea, iluminación y estilo dominante. | Sí | Son los cinco ejes que más derivan entre generaciones y los más fáciles de auditar objetivamente. |
| 4 | El mínimo recomendado es ~8-10 imágenes por personaje (ancla + turnaround de 5 vistas + expresiones + paleta + vestuario). | Sí | Equilibrio entre esfuerzo y reproducibilidad para un PoC; producción recomienda 12-15. |
| 5 | Varios personajes recurrentes requieren una biblia por personaje + una hoja de estilo de proyecto compartida. | Sí | Cada personaje tiene identidad propia, pero todos deben compartir estilo, iluminación y paleta de entorno para que el corto se sienta unitario. |
| 6 | El estilo "Pixar-like 3D" es técnicamente factible con IA actual, pero exige anclaje de estilo (`--sref`) y revisión humana por lote. | Sí | Midjourney v6/v7, Flux y GPT-Image pueden render estilo 3D cartoon, pero sin referencia de estilo el acabado varía entre generaciones. |
| 7 | La voz y los gestos al hablar son parte de la identidad del personaje, pero pertenecen a la fase de audio/sincronía labial, no a la generación de imagen. | Parcial | Deben documentarse en la biblia, pero su producción es independiente de la consistencia visual de imagen. |

---

## Recomendación

**Proceder**, con la condición previa de definir y aprobar la biblia visual antes de generar cualquier activo del corto.

La brecha G11 es un bloqueante real: sin biblia visual no es posible garantizar que los personajes recurrentes mantengan identidad visual a lo largo de los 90 segundos del corto, ni que los escenarios respeten una estética cartoon homogénea. La recomendación no es descartar el uso de IA, ni buscar una alternativa tecnológica distinta, sino **detener la generación de activos hasta que exista la biblia visual documentada y versionada**.

Pasos inmediatos:
1. Elegir el estilo dominante del proyecto (recomendado: cartoon 3D Pixar-like o 2D vector cartoon, definir uno solo).
2. Crear la hoja de estilo de proyecto (paleta, iluminación, contornos, estilo).
3. Crear la biblia de cada personaje recurrente (mínimo 8-10 imágenes de referencia + prompt maestro + reglas Siempre/Nunca).
4. Establecer el flujo de generación con referencias (`--cref` + `--sref`) y revisión humana por lote.

---

## Riesgos

| Riesgo | Descripción | Impacto | Probabilidad | Mitigación |
|--------|-------------|---------|--------------|------------|
| **Deriva visual entre personajes** | Sin biblia, cada generación del mismo personaje tiene cara, pelo o ropa distintos. | Alto | Muy alta | Imagen ancla + `--cref` + turnaround + revisión humana. |
| **Incoherencia estilo personaje vs. escenario** | Personaje 3D sobre fondo 2D, o estilos mixtos que rompen la unidad del corto. | Alto | Alta | Hoja de estilo de proyecto compartida; un solo estilo dominante declarado. |
| **Variación cromática** | Colores de piel, ropa o ojos cambian entre planos sin códigos hex fijos. | Medio | Alta | Paleta con hex en la biblia; corrección de color en post. |
| **Sobreajuste a un solo modelo de IA** | La biblia funciona en Midjourney pero no se transfiere a Flux o GPT-Image si se cambia de proveedor. | Medio | Media | Documentar prompts y referencias de forma modelo-agnosta; probar en al menos dos modelos. |
| **Falta de versionado** | Cambios de diseño no comunicados; se generan activos con versiones antiguas del personaje. | Medio | Media | Versionar la biblia (v1.0, v1.1…) y asociar cada generación a una versión. |
| **Descuidar la voz/gestos** | Personaje visualmente consistente pero con voz o gestos incoherentes al hablar. | Bajo | Media | Incluir descripción de timbre y gestos en la biblia; coordinar con fase de audio. |

---

## Próximo subagente recomendado

**Subagente de dirección artística / diseño de personajes (nivel senior)**, para:

1. Definir el estilo dominante del proyecto (2D vector cartoon vs. 3D Pixar-like vs. híbrido).
2. Crear la hoja de estilo de proyecto (paleta, contornos, iluminación, estilo).
3. Diseñar y documentar la biblia de cada personaje recurrente (imagen ancla, turnaround, expresiones, paleta hex, reglas Siempre/Nunca).
4. Supervisar las primeras generaciones de prueba con IA y validar contra la biblia.

Una vez aprobada la biblia visual, se puede pasar al siguiente subagente de **generación de activos con IA** (prompt engineering, flujos de `--cref`/`--sref`, ControlNet) para producir los personajes y escenarios del corto de 90 segundos.

---

**Estado del documento:** Investigación finalizada. Listo para revisión del equipo de dirección artística.
