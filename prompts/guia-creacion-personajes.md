Plantilla Maestra de Prompts — Personajes Cómic Franco-Belga
Sección 1: Guía Rápida del Sistema (200 Personajes)
Estilo gráfico global: Cómic franco-belga moderno (línea clara), contornos de tinta negra limpios, sombreado orgánico multicapa cálido/terroso (descartar colores planos o estériles), fondo blanco puro (#FFFFFF) sin líneas de suelo ni cuadrículas.
Arquitectura de elenco:
Principal (1 — Reportero): 8–10 hojas base (kit ampliado de entrevista, micrófono, saludos/despedidas, perfiles y acciones).
Secundarios recurrentes (80): 4 hojas estándar por personaje (listos para rodar en múltiples vídeos semanales).
Figurantes / fondo (119): 1 hoja básica (Hoja 1: Turnaround y acción cotidiana).
Sección 2: Diccionario de Variables
Variable
Definición
Ejemplo de Valor
[NOMBRE_Y_CODIGO]
Nombre e ID de lote
DIEGO (P005)
[EDAD_Y_COMPLEXION]
Edad aproximada, altura, complexión
young adult male, early 20s, athletic slim build
[RASGOS_FIJOS]
Pelo, tono de piel, ojos, cicatrices, barba, accesorios permanentes
short curly dark brown hair, warm tan skin, small scar on left eyebrow, silver hoop earring
[VESTUARIO_BASE]
Ropa principal del personaje
denim vest over white t-shirt, khaki cargo pants, worn sneakers
[PALETA_COLOR]
Tonos cálidos/terrosos clave
warm olive, terracotta, muted denim, cream, chestnut brown
[OUTFIT_1], [OUTFIT_2], [OUTFIT_3]
3 conjuntos alternativos para la Hoja 3
casual jacket with jeans, sports tracksuit, formal button-down shirt
[ACCION_CALLE_1], [ACCION_CALLE_2]
Acciones cotidianas o dinámicas
running, kicking a soccer ball, waving hello
[OBJETO_CLAVE]
Objeto principal para continuidad/inserts
microphone, smartphone, notebook, shopping bag, backpack with books
[MARCAS_ESQUINA]
Configuración de marcas angulares de registro
corner registration marks '+' only o no corner registration marks
Sección 3: Prompts Modulares (4 Hojas Estándar)
PROMPT 1: Turnaround y Acción (Hoja 1)
Este prompt sirve para generar el turnaround de cuerpo entero (frente, 3/4, perfil, espalda) y poses dinámicas o cotidianas de calle para fijar proporciones y escala.
Texto del prompt:
A clean 2D character turnaround and action sheet for [NOMBRE_Y_CODIGO], rendered in modern Franco-Belgian comic book style (clean dark ink linework, warm organic layered shading, earthy palette [PALETA_COLOR], zero flat sterile colors).
Character details: [EDAD_Y_COMPLEXION], [RASGOS_FIJOS], wearing [VESTUARIO_BASE].
Canvas: 4:3 landscape, pure stark white background (#FFFFFF), zero gridlines, zero ground lines, zero text labels, [MARCAS_ESQUINA].
Layout (generous spacing for clean cutout):
Left/Center (full-body turnaround): front view, three-quarter view, side profile view, and back view, standing naturally.
Right side (dynamic street actions): [ACCION_CALLE_1], [ACCION_CALLE_2], and a relaxed everyday walking/standing gesture.
PROMPT 2: Expresiones Faciales y Medio Cuerpo (Hoja 2)
Este prompt sirve para generar primeros planos emocionales, perfiles de cabeza y poses de cintura para arriba pensadas para reacciones, escucha y réplica en entrevistas callejeras.
Texto del prompt:
A clean 2D facial expressions and medium-shot acting sheet for [NOMBRE_Y_CODIGO], rendered in modern Franco-Belgian comic book style (clean dark ink linework, warm organic layered shading, earthy palette [PALETA_COLOR], zero flat sterile colors), strictly preserving facial likeness, [RASGOS_FIJOS], and [VESTUARIO_BASE] from the reference sheet.
Canvas: 4:3 landscape, pure stark white background (#FFFFFF), zero gridlines, zero ground lines, zero text labels, [MARCAS_ESQUINA].
Layout (generous spacing for clean cutout):
Top rows (close-up facial expressions): wide smile, sad, crying, angry, surprised, doubtful/thoughtful, winking, and startled.
Bottom row (waist-up / medium shots for interview acting): speaking/explaining with hand gesture, attentive listening nod, arms crossed, and waving hello/goodbye.
PROMPT 3: Outfits Alternativos y Acciones con Objetos (Hoja 3)
Este prompt sirve para generar variaciones de vestuario (izquierda) y poses portando objetos cotidianos (derecha) para dar variedad y mantener continuidad de atrezo entre tomas.
Texto del prompt:
A clean 2D alternative outfits and everyday-props action sheet for [NOMBRE_Y_CODIGO], rendered in modern Franco-Belgian comic book style (clean dark ink linework, warm organic layered shading, earthy palette [PALETA_COLOR], zero flat sterile colors), strictly preserving facial likeness and [RASGOS_FIJOS] from the reference sheets.
Canvas: 4:3 landscape, pure stark white background (#FFFFFF), zero gridlines, zero ground lines, zero text labels, [MARCAS_ESQUINA].
Layout (generous spacing for clean cutout):
Left side (3 full-body alternative outfits): [OUTFIT_1], [OUTFIT_2], and [OUTFIT_3].
Right side (full/three-quarter body actions carrying everyday props): holding a grocery shopping bag, wearing a backpack while carrying books, and checking a wallet/documents or [OBJETO_CLAVE].
PROMPT 4: Continuidad de Cámara y Planos Base Sin Marcas (Hoja 4)
Este prompt sirve para generar recortes limpios de continuidad —cabezas aisladas (frente neutro, perfil derecho, perfil izquierdo, espalda), medios cuerpos listos para image-to-video e inserts de mano/objeto— sin texto ni marcas de recorte.
Texto del prompt:
A clean 2D camera-continuity and base-shot sheet for [NOMBRE_Y_CODIGO], rendered in modern Franco-Belgian comic book style (clean dark ink linework, warm organic layered shading, earthy palette [PALETA_COLOR], zero flat sterile colors), strictly preserving facial likeness, [RASGOS_FIJOS], and [VESTUARIO_BASE] from the reference sheets.
Canvas: 4:3 landscape, pure stark white background (#FFFFFF) with zero gridlines, zero ground lines, zero text labels, and no corner registration marks.
Layout (generous spacing for clean cutout):
Top row (isolated heads): neutral front view, right profile, left profile, and back-of-head view.
Bottom row (clean medium/waist-up shots and inserts): speaking to camera, attentive listening nod, three-quarter turn, and close hand/object insert holding [OBJETO_CLAVE].
Sección 4: Notas de Uso por Rol
Figurantes (119): Generar solo la Hoja 1 (Turnaround y acción).
Secundarios recurrentes (80): Generar las 4 hojas estándar (1 a 4).
Principal / Reportero (1): Partir de las 4 hojas base y añadir hojas extra de interacción (entrevista con micro, saludos/despedidas, planos sentados o en plató) usando siempre la hoja de referencia como ancla.
