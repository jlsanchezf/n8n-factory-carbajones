# ANALISIS_FUNCIONAL.md — Proyecto carbajones

## Propósito y alcance

Este fichero detalla los requisitos funcionales, casos de uso y reglas de negocio del proyecto de generación de cortos animados con IA.

**Proyecto:** carbajones (PoC, micro, prospectivo, sin Taiga)  
**Dominio:** Ciclo (a) — Visión expertos — Análisis funcional  
**Estado:** diseño únicamente / no se escribe código  
**Fecha:** 30 de diciembre de 2026  
**Responsable:** Jefe de Proyecto (JP) del proyecto  
**VPS base:** `/home/ubuntu/vps-config/` (única fuente de verdad de puertos, servicios y credenciales)

---

## 1. Requisitos funcionales

Cada requisito funcional tiene un identificador único (RF), una descripción y una prioridad (Alta / Media / Baja). Las prioridades se entienden respecto al alcance del prototipo inicial (PoC).

### 1.1 Gestión de personajes

| ID | Requisito | Descripción | Prioridad |
|----|-----------|-------------|-----------|
| RF1.1 | Crear personaje | El sistema debe permitir crear un personaje con identificador único, nombre, descripción física, personalidad, estilo, ropa, accesorios, edad aparente, gestos característicos y voz asociada. | Alta |
| RF1.2 | Listar personajes | El sistema debe permitir listar todos los personajes creados con sus datos principales y estado de referencias visuales. | Alta |
| RF1.3 | Consultar personaje | El sistema debe permitir consultar la ficha completa de un personaje por identificador, incluyendo todas sus referencias y configuraciones asociadas. | Alta |
| RF1.4 | Actualizar personaje | El sistema debe permitir actualizar los datos de un personaje existente, salvo el identificador. | Media |
| RF1.5 | Eliminar personaje | El sistema debe permitir eliminar un personaje y sus referencias asociadas, siempre que no esté vinculado a planos en producción. | Baja |
| RF1.6 | Subir imagen de referencia principal | El sistema debe permitir subir y almacenar una imagen de referencia principal para un personaje. | Alta |
| RF1.7 | Subir imágenes de vistas múltiples | El sistema debe permitir subir imágenes de vista frontal, lateral y trasera de un personaje para garantizar continuidad visual. | Media |
| RF1.8 | Registrar expresiones y poses | El sistema debe permitir registrar expresiones faciales y poses de un personaje como referencias reutilizables. | Media |
| RF1.9 | Asociar voz a personaje | El sistema debe permitir asociar una voz predefinida a un personaje y mantenerla como configuración permanente. | Alta |
| RF1.10 | Registrar características de movimiento | El sistema debe permitir registrar características de movimiento del personaje (caminata, gestos, posturas) para reutilizar en generación de vídeo. | Media |

### 1.2 Gestión de escenarios (Oviedo)

| ID | Requisito | Descripción | Prioridad |
|----|-----------|-------------|-----------|
| RF2.1 | Crear escenario | El sistema debe permitir crear un escenario con identificador único, nombre, descripción, localización real de Oviedo, estilo y puntos de referencia visuales. | Alta |
| RF2.2 | Listar escenarios | El sistema debe permitir listar todos los escenarios creados con sus localizaciones y estado de referencias. | Alta |
| RF2.3 | Consultar escenario | El sistema debe permitir consultar los detalles de un escenario por identificador, incluyendo todas sus imágenes de referencia. | Alta |
| RF2.4 | Actualizar escenario | El sistema debe permitir actualizar los datos de un escenario existente. | Media |
| RF2.5 | Eliminar escenario | El sistema debe permitir eliminar un escenario y sus referencias asociadas, siempre que no esté vinculado a escenas en producción. | Baja |
| RF2.6 | Subir imágenes de referencia de escenario | El sistema debe permitir subir imágenes de referencia de un escenario desde diferentes ángulos y perspectivas. | Media |
| RF2.7 | Registrar zonas transitables y mobiliario | El sistema debe permitir registrar zonas transitables, mobiliario urbano y puntos de entrada/salida de un escenario para planificación de planos. | Baja |

### 1.3 Gestión de guiones

| ID | Requisito | Descripción | Prioridad |
|----|-----------|-------------|-----------|
| RF3.1 | Crear guion | El sistema debe permitir crear un guion con identificador único, título, descripción, texto narrativo y autor. | Alta |
| RF3.2 | Listar guiones | El sistema debe permitir listar todos los guiones creados con su estado y fecha de creación. | Alta |
| RF3.3 | Consultar guion | El sistema debe permitir consultar los detalles de un guion por identificador, incluyendo sus escenas asociadas. | Alta |
| RF3.4 | Interpretar guion | El sistema debe permitir solicitar la interpretación de un guion narrativo para convertirlo automáticamente en escenas y planos. | Alta |
| RF3.5 | Actualizar guion | El sistema debe permitir actualizar los datos de un guion existente. | Media |
| RF3.6 | Eliminar guion | El sistema debe permitir eliminar un guion y sus escenas asociadas, siempre que no esté vinculado a cortos en producción. | Baja |

### 1.4 Gestión de escenas y planos

| ID | Requisito | Descripción | Prioridad |
|----|-----------|-------------|-----------|
| RF4.1 | Crear escena | El sistema debe permitir crear una escena dentro de un guion, asociada a un escenario de Oviedo, con descripción y orden. | Alta |
| RF4.2 | Listar escenas | El sistema debe permitir listar las escenas de un guion ordenadas por número de escena. | Alta |
| RF4.3 | Consultar escena | El sistema debe permitir consultar los detalles de una escena por identificador, incluyendo sus planos asociados. | Alta |
| RF4.4 | Crear plano | El sistema debe permitir crear un plano dentro de una escena con escenario, personajes, acción, expresión, postura, cámara, duración, diálogo, audio y referencias visuales. | Alta |
| RF4.5 | Listar planos | El sistema debe permitir listar los planos de una escena ordenados por número de plano. | Alta |
| RF4.6 | Consultar plano | El sistema debe permitir consultar los detalles de un plano por identificador, incluyendo su estado de generación y validación. | Alta |
| RF4.7 | Actualizar plano | El sistema debe permitir actualizar los datos de un plano existente antes de su generación. | Media |
| RF4.8 | Eliminar plano | El sistema debe permitir eliminar un plano, siempre que no haya sido validado o incluido en un corto ensamblado. | Baja |
| RF4.9 | Cambiar estado de plano | El sistema debe permitir cambiar el estado de un plano entre: pendiente, generando, generado, validado, rechazado, pendiente de regeneración. | Alta |

### 1.5 Generación de imágenes

| ID | Requisito | Descripción | Prioridad |
|----|-----------|-------------|-----------|
| RF5.1 | Generar imagen de personaje | El sistema debe permitir generar una imagen de un personaje usando prompt, referencias visuales y parámetros del modelo seleccionado. | Alta |
| RF5.2 | Generar imagen de escenario | El sistema debe permitir generar una imagen de un escenario de Oviedo usando prompt, referencias visuales y parámetros del modelo seleccionado. | Alta |
| RF5.3 | Generar imagen de referencia de plano | El sistema debe permitir generar imágenes de referencia para un plano (estilo storyboard) a partir de la descripción del plano. | Media |
| RF5.4 | Consultar estado de generación de imagen | El sistema debe permitir consultar el estado (pendiente, completado, fallido) de una generación de imagen por identificador de trabajo. | Alta |
| RF5.5 | Descargar imagen generada | El sistema debe permitir descargar el archivo de imagen generada y consultar sus metadatos (modelo, versión, prompt, parámetros, fecha). | Alta |
| RF5.6 | Cambiar de modelo de generación de imágenes | El sistema debe permitir cambiar el modelo de generación de imágenes (Nano Banana, Qwen-Image, FLUX, Z-Image) sin modificar el resto del sistema. | Media |

### 1.6 Generación de vídeo (planos)

| ID | Requisito | Descripción | Prioridad |
|----|-----------|-------------|-----------|
| RF6.1 | Generar vídeo de plano | El sistema debe permitir solicitar la generación de un vídeo de un plano (4-8 segundos) con prompt, referencias de imagen, personajes y parámetros. | Alta |
| RF6.2 | Consultar estado de generación de vídeo | El sistema debe permitir consultar el estado (pendiente, procesando, completado, fallido) de una generación de vídeo por identificador de trabajo. | Alta |
| RF6.3 | Descargar vídeo generado | El sistema debe permitir descargar el archivo de vídeo generado de un plano y consultar sus metadatos. | Alta |
| RF6.4 | Reintentar generación fallida | El sistema debe permitir reintentar la generación de un plano que haya fallado, respetando el límite máximo de reintentos. | Media |
| RF6.5 | Cambiar de motor de generación de vídeo | El sistema debe permitir cambiar el motor de generación de vídeo (Wan 2.2, WanGP u otro futuro) a través de una capa de integración común sin acoplar la aplicación a un motor concreto. | Media |

### 1.7 Generación de audio

| ID | Requisito | Descripción | Prioridad |
|----|-----------|-------------|-----------|
| RF7.1 | Crear voz de personaje | El sistema debe permitir crear una voz permanente asociada a un personaje con configuración de tono, velocidad y modelo TTS. | Alta |
| RF7.2 | Generar audio de diálogo | El sistema debe permitir generar audio de voz a partir de texto y una voz de personaje, manteniendo la identidad vocal reconocible. | Alta |
| RF7.3 | Generar narración | El sistema debe permitir generar audio de narración para un corto. | Media |
| RF7.4 | Generar música y ambiente | El sistema debe permitir generar música y efectos de sonido ambientales para un corto (modelo ACE-Step o equivalente). | Media |
| RF7.5 | Descargar audio generado | El sistema debe permitir descargar el archivo de audio generado y consultar sus metadatos (modelo, voz, texto, fecha). | Alta |

### 1.8 Montaje y exportación de corto

| ID | Requisito | Descripción | Prioridad |
|----|-----------|-------------|-----------|
| RF8.1 | Crear corto | El sistema debe permitir crear un corto asociado a un guion, con título, descripción y duración objetivo aproximada de 90 segundos. | Alta |
| RF8.2 | Ensamblar planos | El sistema debe permitir solicitar el ensamblaje de los planos validados de un corto en un único vídeo con ajustes de duración. | Alta |
| RF8.3 | Sincronizar audio | El sistema debe permitir sincronizar el audio (diálogos, narración, música, efectos) con el vídeo del corto, incluida la sincronización labial. | Alta |
| RF8.4 | Añadir títulos y créditos | El sistema debe permitir añadir títulos y créditos al corto final. | Baja |
| RF8.5 | Consultar estado de corto | El sistema debe permitir consultar el estado (planificación, generación, ensamblaje, completado, fallido) de un corto. | Alta |
| RF8.6 | Descargar corto final | El sistema debe permitir descargar el archivo de vídeo del corto final exportado. | Alta |
| RF8.7 | Listar cortos | El sistema debe permitir listar todos los cortos creados con su estado y fecha. | Alta |

### 1.9 Gestión de trabajos y colas

| ID | Requisito | Descripción | Prioridad |
|----|-----------|-------------|-----------|
| RF9.1 | Listar trabajos | El sistema debe permitir listar todos los trabajos de generación (imagen, vídeo, audio, ensamblaje) con su estado y prioridad. | Alta |
| RF9.2 | Consultar trabajo | El sistema debe permitir consultar el estado de un trabajo por identificador, incluyendo progreso, errores y metadatos. | Alta |
| RF9.3 | Cancelar trabajo | El sistema debe permitir cancelar un trabajo pendiente o en cola antes de que comience su ejecución. | Media |
| RF9.4 | Reintentar trabajo | El sistema debe permitir reintentar un trabajo fallido, respetando el límite máximo de reintentos configurado. | Media |
| RF9.5 | Priorizar trabajos | El sistema debe permitir establecer prioridad de trabajos en la cola para evitar saturación de la GPU y ordenar la producción. | Media |
| RF9.6 | Consultar progreso de generación | El sistema debe permitir al usuario consultar el progreso de cada generación y acceder a los resultados cuando estén disponibles. | Alta |

### 1.10 Control de calidad

| ID | Requisito | Descripción | Prioridad |
|----|-----------|-------------|-----------|
| RF10.1 | Marcar plano como validado | El sistema debe permitir marcar un plano como validado tras revisión humana, bloqueando su inclusión automática en el montaje si no está validado. | Media |
| RF10.2 | Marcar plano como rechazado | El sistema debe permitir marcar un plano como rechazado con motivo registrado, impidiendo su uso en el ensamblaje final. | Media |
| RF10.3 | Listar planos pendientes de validación | El sistema debe permitir listar los planos que esperan validación humana antes del montaje. | Media |
| RF10.4 | Registrar motivo de rechazo | El sistema debe permitir registrar el motivo del rechazo de un plano (coherencia de personajes, errores anatómicos, deformaciones, sincronización, audio, etc.). | Media |
| RF10.5 | Solicitar regeneración de plano | El sistema debe permitir solicitar la regeneración de un plano rechazado conservando las referencias y parámetros que funcionaron. | Media |

---

## 2. Casos de uso principales

### 2.1 Crear y configurar un personaje

**Actor:** Productor de IA  
**Precondición:** Ninguna. El sistema está disponible y el usuario tiene sesión iniciada.  
**Flujo principal:**
1. El productor accede a la interfaz de creación de personaje.
2. Rellena el identificador, nombre, descripción física, personalidad, estilo, ropa, accesorios, edad aparente y gestos característicos.
3. Sube una imagen de referencia principal del personaje.
4. Opcionalmente sube imágenes de vista frontal, lateral y trasera.
5. Registra expresiones faciales y poses como referencias reutilizables.
6. Asocia una voz predefinida al personaje.
7. Guarda el personaje.
**Postcondición:** El personaje queda registrado en el sistema con su ficha completa, referencias visuales y voz asociada, listo para ser utilizado en escenas y planos.

### 2.2 Generar un corto a partir de un guion

**Actor:** Productor de IA  
**Precondición:** Existen al menos dos personajes creados y al menos un escenario de Oviedo creado en el sistema.  
**Flujo principal:**
1. El productor crea un guion con título, descripción y texto narrativo.
2. El sistema interpreta el guion (dirección de escena IA) y crea automáticamente las escenas y planos asociados, identificando escenario, personajes, acciones, diálogos, duración, cámara y entorno.
3. Para cada plano, el sistema genera una imagen de referencia y un vídeo animado (4-8 segundos) mediante el motor de vídeo configurado.
4. El sistema genera las voces de los personajes para los diálogos y la narración.
5. El productor revisa cada plano generado y lo aprueba (validado) o lo rechaza con motivo.
6. Los planos rechazados se regeneran con ajustes en los parámetros o referencias.
7. Una vez validados todos los planos, el sistema ensambla los planos aprobados con el audio sincronizado (diálogos, música, efectos y sincronización labial).
8. El sistema exporta el corto final en formato de vídeo y lo pone a disposición para descarga.
**Postcondición:** Existe un corto terminado de aproximadamente 90 segundos, con planos validados, audio sincronizado y listo para descarga.

---

## 3. Reglas de negocio

| ID | Regla | Descripción |
|----|-------|-------------|
| RB1 | Un personaje debe tener al menos una imagen de referencia principal antes de poder utilizarse en un plano. | Garantiza la identidad visual y la coherencia del personaje en todas las generaciones. |
| RB2 | Un plano debe tener un escenario asociado antes de poder generarse. | Garantiza la coherencia espacial y que todas las escenas ocurran en localizaciones reales de Oviedo. |
| RB3 | Un corto debe tener al menos dos planos validados antes de poder ensamblarse. | Evita cortos vacíos o con un solo plano que no constituyan una producción mínima. |
| RB4 | Un plano rechazado no puede incluirse en el ensamblaje final del corto. | Garantiza la calidad del producto final y evita montar planos defectuosos. |
| RB5 | Un trabajo de generación fallido puede reintentarse hasta un máximo de 3 veces. | Evita bucles infinitos de fallos y controla el consumo de recursos de GPU. |
| RB6 | La duración de un plano no puede exceder 8 segundos. | Se ajusta a las capacidades reales de los modelos de generación de vídeo y facilita el ensamblaje. |
| RB7 | Un personaje no puede cambiar de voz sin actualizar explícitamente la ficha del personaje. | Garantiza la consistencia vocal a lo largo de toda la serie de cortos. |
| RB8 | No se puede montar ni exportar un corto mientras exista algún plano en estado "pendiente" o "generando" dentro de sus escenas. | Evita exportar cortos incompletos o con planos sin generar. |

---

## 4. RESTRICCIONES Y GUARDRAILS (verificables SÍ/NO)

| # | Restricción | Verificación | SÍ / NO |
|---|-------------|--------------|---------|
| R1 | Todo en `127.0.0.1` en el PoC. | Ningún servicio expuesto a internet directamente. | [ ] |
| R2 | No exponer puertos a internet. | Solo túneles SSH para acceso externo a servicios locales. | [ ] |
| R3 | No hardcodear secretos. | Uso de variables de entorno o ficheros `.env` con permisos `600`. | [ ] |
| R4 | No escribir código de producto. | Este documento solo contiene requisitos funcionales, casos de uso y reglas de negocio. | [ ] |
| R5 | No inventar puertos, credenciales ni rutas de servicios fuera de `/home/ubuntu/vps-config/`. | Todos los puertos y servicios listados en `HOWTO-VPS-CONFIG.md`. | [ ] |
| R6 | Proyecto micro: sin Taiga como fuente de verdad. | Gestión de tareas solo en `TODO.md` local. | [ ] |
| R7 | Cada requisito funcional tiene ID único y prioridad asignada. | Verificado en las tablas de la sección 1. | [ ] |
| R8 | Cada caso de uso tiene actor, precondición, flujo principal y postcondición. | Verificado en la sección 2. | [ ] |
| R9 | Cada regla de negocio tiene ID único, regla y descripción clara. | Verificado en la sección 3 (8 reglas). | [ ] |
| R10 | Independencia del proveedor de GPU. | La aplicación no debe acoplarse directamente a un motor ni proveedor concreto (capa de adaptadores). | [ ] |
| R11 | Almacenamiento de archivos pesados fuera de PostgreSQL. | Se guardan referencias y metadatos; los archivos pesados van al sistema de archivos o almacenamiento compatible con S3. | [ ] |
| R12 | Licencias de modelos verificadas antes de uso comercial. | Comprobación de licencias de Qwen-Image, FLUX, Wan 2.2, Qwen3-TTS, Kokoro, Piper, ACE-Step, etc. | [ ] |

---

## 5. PRÓXIMO SUBAGENTE RECOMENDADO

**Se recomienda lanzar el subagente de análisis técnico como siguiente.**

Justificación: Con el análisis funcional completo (requisitos funcionales por dominio, casos de uso principales y reglas de negocio), el siguiente paso lógico es definir el análisis técnico: stack tecnológico (Python, FastAPI, PostgreSQL, Redis/Celery, Docker), librerías y frameworks, configuración de servidores GPU, dependencias, adaptadores de modelos de IA y despliegue. Esto cierra la perspectiva técnica antes de pasar a los ciclos de revisión con equipos especializados.

---

**Fin del documento. No se ha escrito código de producto.**
