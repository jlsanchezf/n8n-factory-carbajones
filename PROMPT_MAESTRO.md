# PROMPT MAESTRO — Plataforma de Producción Automatizada de Cortos Animados con IA

Este fichero es la base y prompt maestro del proyecto. Contiene la especificación técnica completa y debe usarse como referencia principal para todas las fases de desarrollo.

---

## 1. PROYECTO: PLATAFORMA DE PRODUCCIÓN AUTOMATIZADA DE CORTOS ANIMADOS CON IA

### 1.1 OBJETIVO GENERAL

Queremos desarrollar una plataforma propia para producir cortos animados mediante inteligencia artificial, ambientados en la ciudad real de Oviedo (Asturias).

Cada corto tendrá una duración aproximada de 90 segundos.

El objetivo de producción a medio plazo es alcanzar hasta 90 cortos mensuales.

No queremos crear presentaciones de imágenes estáticas ni cómics animados. Queremos vídeos con movimiento real: personajes caminando, hablando, gesticulando, interactuando entre ellos y con el entorno, con voces sincronizadas y movimientos de cámara.

La estética será homogénea, de tipo cartoon, tomando como referencia visual una imagen que proporcionará el usuario.

### 1.2 FILOSOFÍA DEL PROYECTO

La plataforma debe ser independiente del proveedor de GPU y, en la medida de lo posible, de los modelos de IA utilizados.

No queremos depender de Vultr, RunPod, Modal ni de ninguna plataforma concreta.

Podemos comenzar utilizando Vultr para las primeras pruebas, pero debemos poder trasladar todo el entorno a otro proveedor o a un servidor propio sin reconstruir el proyecto.

La propiedad y el control de los siguientes elementos deben permanecer siempre en nuestro sistema:

* Prompts.
* Personajes.
* Escenarios.
* Referencias visuales.
* Fichas de personajes.
* Voces.
* Guiones.
* Configuraciones de generación.
* Flujos de trabajo.
* Historial de producción.
* Recursos audiovisuales generados.

Los proveedores externos deben ser simplemente infraestructura de ejecución.

### 1.3 UNIVERSO VISUAL

El proyecto tendrá una identidad visual propia y reconocible.

Debemos crear una biblioteca reutilizable de:

Personajes principales

Personajes recurrentes con identidad visual estable.

Cada uno tendrá:

* Identificador único.
* Nombre.
* Descripción física.
* Imagen de referencia principal.
* Vistas frontal, lateral y trasera.
* Expresiones faciales.
* Diferentes poses.
* Vestuario.
* Personalidad.
* Voz asociada.
* Características de movimiento.

Personajes secundarios

Personajes que aparecen recurrentemente, pero con menor nivel de detalle.

Figurantes

Personajes que realizan acciones independientes en las escenas:

* Caminar.
* Hablar.
* Pasear.
* Sentarse.
* Comprar.
* Tomar algo en una terraza.
* Jugar.
* Interactuar con otros personajes.

Multitudes

Grupos de personas que aportan ambiente y vida a los escenarios.

También necesitaremos animales, vehículos y objetos reutilizables.

Cada activo debe tener un identificador estable y almacenarse de forma organizada.

### 1.4 ESCENARIOS: OVIEDO

La ciudad debe ser Oviedo, no una ciudad ficticia inspirada en ella.

Queremos recrear localizaciones reconocibles, entre ellas:

* Plaza de la Catedral.
* Plaza del Fontán.
* Campo San Francisco.
* Calle Gascona.
* Calle Uría.
* Plaza Escandalera.
* Ayuntamiento.
* Parque de Invierno.
* Calle Mon.
* Monte Naranco.

Los escenarios deben contar con referencias visuales desde diferentes ángulos y perspectivas.

A medio plazo queremos disponer de escenarios 3D simplificados o sistemas equivalentes que permitan controlar:

* Posición de personajes.
* Escala.
* Profundidad.
* Perspectiva.
* Cámara.
* Puntos de entrada y salida.
* Zonas transitables.
* Mobiliario urbano.
* Iluminación.

No debemos depender exclusivamente de imágenes de fondo generadas por IA si necesitamos continuidad espacial.

### 1.5 BIBLIA VISUAL

Es imprescindible crear una biblia visual que defina:

* Estilo cartoon.
* Grosor de contornos.
* Proporciones corporales.
* Diseño de ojos, nariz y boca.
* Paleta de colores.
* Iluminación.
* Sombras.
* Nivel de detalle.
* Texturas.
* Diseño de ropa.
* Tratamiento de fondos.

Todos los nuevos personajes, escenarios y objetos deberán respetar esta biblia.

Debemos disponer de personajes de referencia para comprobar que las nuevas generaciones mantienen la misma estética.

### 1.6 MOTOR DE IMAGEN

Nano Banana puede utilizarse inicialmente mediante API para generar imágenes de referencia.

También queremos estudiar alternativas locales como Qwen-Image, FLUX o Z-Image.

La arquitectura debe permitir cambiar de modelo sin modificar el resto del sistema.

El sistema debe almacenar:

* Modelo utilizado.
* Versión.
* Prompt.
* Parámetros.
* Imagen de referencia.
* Resultado.
* Fecha de generación.

No debemos asumir que todos los modelos producen resultados idénticos.

### 1.7 MOTOR DE VÍDEO

Queremos comenzar experimentando con Wan 2.2 y WanGP.

WanGP debe poder ejecutarse en:

* Un servidor GPU alquilado.
* Vultr.
* RunPod.
* Otros proveedores.
* Un ordenador propio compatible.

La plataforma debe permitir cambiar de proveedor conservando modelos, configuraciones y flujos de trabajo.

Es importante separar:

* Nuestra aplicación.
* El motor de generación.
* El proveedor de infraestructura.

No queremos acoplar la aplicación directamente a WanGP.

Debemos crear una capa de integración que permita incorporar otros motores de vídeo en el futuro.

### 1.8 AUTOMATIZACIÓN DE GUIONES

El usuario proporcionará guiones detallados o descripciones narrativas.

Queremos desarrollar un sistema de dirección de escena mediante IA que transforme el guion en instrucciones técnicas de producción.

Debe identificar:

* Escenario.
* Personajes participantes.
* Acciones de cada personaje.
* Diálogos.
* Duración.
* Posiciones.
* Movimientos.
* Cámara.
* Ambiente.
* Efectos de sonido.

Debe generar automáticamente los planos necesarios y preparar los prompts para los motores de generación.

No queremos que el usuario tenga que escribir manualmente todos los prompts técnicos.

El usuario debe poder describir lo que sucede narrativamente y el sistema debe encargarse de convertirlo en instrucciones de producción.

### 1.9 PLANIFICACIÓN DE PLANOS

Los cortos tendrán una duración aproximada de 90 segundos.

No debemos intentar generar una única secuencia compleja de 90 segundos.

Hay que dividir cada corto en escenas y planos cortos, normalmente de unos 4-8 segundos, ajustando la duración a las capacidades reales del modelo.

Cada plano tendrá:

* Escenario.
* Personajes.
* Acción.
* Movimiento.
* Cámara.
* Duración.
* Diálogo.
* Audio.
* Referencias visuales.

Después se ensamblarán los planos para producir el corto completo.

### 1.10 SISTEMA DE AUDIO

Queremos disponer de una biblioteca de voces permanentes asociadas a los personajes.

Estudiaremos modelos locales como:

* Qwen3-TTS.
* XTTS-v2.
* Kokoro.
* Piper.

También queremos estudiar generación de música y ambientes mediante modelos como ACE-Step.

Cada personaje debe conservar una identidad vocal reconocible.

El sistema debe contemplar:

* Diálogos.
* Narración.
* Efectos de sonido.
* Música.
* Sincronización labial.
* Sincronización temporal con las acciones.

Hay que comprobar las licencias de los modelos antes de utilizarlos comercialmente.

### 1.11 ARQUITECTURA TÉCNICA DESEADA

Queremos una arquitectura modular.

Propuesta inicial:

A. Aplicación principal:

* Gestión del proyecto.
* Personajes.
* Escenarios.
* Guiones.
* Producciones.
* Biblioteca de activos.

B. Sistema de IA:

* Interpretación de guiones.
* Dirección de escenas.
* Generación de prompts.
* Selección de referencias.
* Planificación de planos.

C. Adaptadores de modelos:

* Generación de imágenes.
* Generación de vídeo.
* Generación de voz.
* Generación de música.
* Lip-sync.

D. Infraestructura:

* Gestión de GPU.
* Ejecución de trabajos.
* Colas de generación.
* Seguimiento de tareas.
* Almacenamiento.
* Registro de errores.

E. Postproducción:

* Montaje.
* Sincronización de audio.
* Música.
* Efectos.
* Exportación final.

Las tecnologías concretas deben elegirse justificadamente, priorizando soluciones mantenibles, abiertas y económicas.

### 1.12 ALMACENAMIENTO Y PORTABILIDAD

Los datos y activos deben almacenarse de manera independiente del proveedor de GPU.

Queremos una estructura organizada y portable.

Cada personaje, escenario, objeto y producción tendrá sus propios archivos y metadatos.

Debemos poder trasladar el sistema completo a otro proveedor sin perder:

* Configuraciones.
* Modelos.
* Referencias.
* Prompts.
* Historial.
* Trabajos pendientes, cuando sea posible.

Conviene utilizar contenedores Docker y configuraciones reproducibles cuando sea viable.

### 1.13 ESCALABILIDAD

El sistema debe diseñarse pensando en una futura producción de hasta:

* 90 cortos mensuales.
* 90 segundos por corto.
* Una biblioteca amplia de personajes.
* Cientos de figurantes.
* Decenas de escenarios.
* Reutilización de recursos entre episodios.

No es necesario construir toda esa capacidad desde el primer día.

Primero debemos conseguir un prototipo funcional y medir los tiempos y costes reales.

### 1.14 FORMA DE TRABAJO

Quiero que trabajes como arquitecto de software y desarrollador principal del proyecto.

Antes de escribir grandes cantidades de código:

1. Analiza los requisitos.
2. Propón una arquitectura.
3. Identifica los componentes.
4. Explica las tecnologías recomendadas.
5. Señala los riesgos técnicos.
6. Diseña un plan de desarrollo por fases.

No construyas una solución monolítica ni introduzcas dependencias innecesarias.

Prioriza:

* Modularidad.
* Portabilidad.
* Reutilización.
* Automatización.
* Control de costes.
* Facilidad de mantenimiento.
* Independencia de proveedores.

No inventes capacidades de los modelos. Si algo no está comprobado, indícalo.

No confundas una imagen generada con un vídeo animado. El objetivo es producir movimiento real.

### 1.15 PRIMERA TAREA

No empieces todavía a desarrollar toda la plataforma.

Primero quiero que:

1. Analices el proyecto completo.
2. Propongas una arquitectura técnica realista.
3. Diseñes la estructura de carpetas y módulos.
4. Definas cómo se almacenarán los personajes y escenarios.
5. Diseñes el sistema de adaptadores para modelos de IA.
6. Expliques cómo integrar WanGP sin depender de un proveedor concreto.
7. Propongas un primer prototipo mínimo viable.

El primer hito será generar un pequeño corto de prueba de aproximadamente 30-60 segundos que demuestre:

* Un escenario reconocible de Oviedo.
* Dos personajes coherentes.
* Movimiento real.
* Diálogo.
* Voces.
* Sincronización.
* Montaje final.

A partir de ese prototipo mediremos calidad, tiempos y costes antes de escalar.

Quiero que cuestiones las decisiones técnicas cuando sea necesario y que priorices siempre una solución que podamos mantener y ampliar durante años.

---

## 2. ESPECIFICACIÓN TÉCNICA DEL PROYECTO

### 2.1 OBJETIVO

Diseñar y configurar el entorno tecnológico para desarrollar una plataforma de producción automatizada de cortos animados mediante IA.

La arquitectura debe ser modular, escalable y portable entre proveedores de GPU.

El desarrollo comenzará en un entorno de pruebas y posteriormente podrá desplegarse en servidores GPU alquilados o infraestructura propia.

Antes de implementar, analiza las opciones tecnológicas y recomienda una arquitectura coherente. No introduzcas tecnologías innecesarias.

### 2.2 LENGUAJES Y TECNOLOGÍAS

Evalúa y propone una combinación tecnológica para:

* Backend: Python como primera opción.
* Frontend: TypeScript y React o alternativa justificada.
* API: FastAPI o alternativa.
* Base de datos: PostgreSQL.
* Almacenamiento: sistema de archivos inicialmente y almacenamiento compatible con S3 a medio plazo.
* Procesamiento asíncrono: Redis y Celery, Dramatiq o alternativa.
* Comunicación: REST API y WebSocket cuando sea necesario.
* Contenedores: Docker y Docker Compose.
* Control de versiones: Git.
* Gestión de dependencias y entornos: herramientas reproducibles.
* Configuración: variables de entorno y archivos de configuración.

Justifica las elecciones y evita complejidad prematura.

### 2.3 ESTRUCTURA DEL PROYECTO

Diseña una estructura de carpetas modular que separe:

* Backend.
* Frontend.
* Base de datos.
* Gestión de personajes.
* Gestión de escenarios.
* Biblioteca de activos.
* Procesamiento de guiones.
* Dirección de escenas.
* Generación de imágenes.
* Generación de vídeo.
* Generación de audio.
* Adaptadores de modelos.
* Procesamiento y montaje.
* Gestión de trabajos.
* Almacenamiento.
* Configuración.
* Pruebas.
* Documentación.

Cada módulo debe tener responsabilidades claras.

### 2.4 CONEXIÓN CON MODELOS DE IA

Crear una arquitectura de adaptadores para conectar diferentes motores de IA.

Imagen

* Nano Banana mediante API.
* Qwen-Image.
* FLUX.
* Otros modelos compatibles.

Vídeo

* Wan 2.2.
* WanGP.
* Otros motores futuros.

Audio

* Qwen3-TTS.
* Kokoro.
* Piper.
* ACE-Step.
* Otros modelos compatibles.

Cada motor debe disponer de una interfaz común.

La aplicación principal no debe depender directamente de las particularidades de un proveedor o modelo.

### 2.5 INTEGRACIÓN CON WANGP

Estudiar la integración de WanGP como servicio independiente.

Queremos poder:

* Ejecutar WanGP en un servidor GPU.
* Acceder a su interfaz desde nuestro entorno de desarrollo.
* Lanzar generaciones desde nuestra aplicación.
* Enviar prompts y parámetros.
* Adjuntar imágenes de referencia.
* Consultar el estado de los trabajos.
* Recuperar vídeos generados.
* Gestionar errores y reintentos.

Investiga las interfaces disponibles de WanGP y su compatibilidad con automatización mediante API, HTTP u otros mecanismos.

No presupongas endpoints sin verificarlos.

La aplicación debe poder cambiar WanGP por otro motor en el futuro.

### 2.6 INFRAESTRUCTURA GPU

Diseñar el sistema para funcionar en:

* Vultr.
* RunPod.
* Modal.
* Otros proveedores.
* Servidor local con GPU NVIDIA.

La infraestructura debe ser intercambiable.

Estudiar:

* CUDA.
* Drivers NVIDIA.
* PyTorch.
* Compatibilidad de versiones.
* VRAM.
* Gestión de memoria.
* Cuantización.
* Almacenamiento de modelos.
* Transferencia de archivos.
* Costes por hora.
* Apagado y destrucción de instancias.

Evitar instalar todo el entorno de desarrollo dentro del servidor GPU.

La aplicación principal debe poder funcionar en una máquina independiente y comunicarse con el servidor GPU de forma remota.

### 2.7 COMUNICACIÓN ENTRE COMPONENTES

Diseñar un flujo de comunicación similar a este:

FRONTEND
|
v
BACKEND / API
|
v
GESTOR DE TRABAJOS
|
v
COLA DE PROCESAMIENTO
|
v
ADAPTADOR DE MODELO IA
|
v
SERVIDOR GPU / WANGP
|
v
RESULTADOS
|
v
ALMACENAMIENTO
|
v
FRONTEND

El usuario debe poder consultar el progreso de cada generación y acceder a los resultados.

### 2.8 BASE DE DATOS

Diseñar inicialmente las entidades necesarias:

* Proyectos.
* Personajes.
* Escenarios.
* Objetos.
* Voces.
* Guiones.
* Escenas.
* Planos.
* Prompts.
* Modelos.
* Configuraciones.
* Trabajos.
* Resultados.
* Recursos audiovisuales.

Utilizar identificadores únicos y relaciones coherentes.

Los archivos pesados no deben almacenarse directamente en PostgreSQL: guardar referencias y metadatos.

### 2.9 GESTIÓN DE CONFIGURACIONES

Toda configuración sensible o dependiente del entorno debe estar externalizada.

Ejemplos:

* API keys.
* URL de servicios.
* Rutas de modelos.
* Configuración GPU.
* Parámetros de conexión.
* Directorios de almacenamiento.
* Versiones de modelos.

Utilizar archivos .env para desarrollo, sin incluir secretos en Git.

Preparar configuraciones diferenciadas para:

* Desarrollo local.
* Pruebas.
* Producción.

### 2.10 DESPLIEGUE

Preparar una configuración reproducible mediante Docker cuando sea viable.

Separar los servicios:

* Frontend.
* Backend.
* Base de datos.
* Redis.
* Worker de procesamiento.
* Servicio de almacenamiento.
* Servidor GPU externo.

Documentar cómo levantar y detener cada servicio.

El servidor GPU debe poder cambiarse sin modificar la aplicación principal.

### 2.11 SEGURIDAD Y MANTENIMIENTO

Contemplar:

* Autenticación.
* Gestión de credenciales.
* Protección de API.
* Control de acceso.
* Registro de actividad.
* Logs.
* Monitorización.
* Copias de seguridad.
* Gestión de errores.
* Reintentos.
* Control de costes GPU.

### 2.12 DOCUMENTACIÓN

Crear documentación técnica para:

* Instalación del entorno.
* Requisitos de hardware y software.
* Configuración inicial.
* Variables de entorno.
* Instalación de dependencias.
* Arranque de servicios.
* Conexión con WanGP.
* Incorporación de nuevos modelos.
* Migración entre proveedores GPU.
* Copias de seguridad.
* Resolución de problemas.

### 2.13 PRIMERA TAREA

Antes de programar:

1. Analiza las tecnologías más adecuadas.
2. Propón el stack definitivo.
3. Diseña la arquitectura de servicios.
4. Diseña la estructura de carpetas.
5. Define las interfaces entre componentes.
6. Explica cómo conectar el backend con WanGP.
7. Define cómo desplegar el sistema en Vultr inicialmente.
8. Explica cómo migrarlo posteriormente a otro proveedor.

Presenta las decisiones y sus justificaciones.

No instales ni configures servicios innecesarios sin aprobación.

### 2.14 PRINCIPIO FUNDAMENTAL

La aplicación, los datos, los prompts, los modelos y los activos deben mantenerse independientes del proveedor de infraestructura.

Vultr será inicialmente un proveedor de GPU para pruebas, no una dependencia arquitectónica.

Priorizar una arquitectura sencilla, mantenible y preparada para crecer.

---

## 3. INFRAESTRUCTURA DE IA: MODELOS, GPU CLOUD Y ENTORNO PERSISTENTE

### 3.1 OBJETIVO

Diseñar un entorno de producción de IA que permita ejecutar modelos locales de imagen, vídeo y audio en servidores GPU alquilados.

Queremos instalar los modelos una sola vez, conservarlos y poder arrancar el entorno cuando vayamos a trabajar sin repetir instalaciones, configuraciones ni descargas.

La infraestructura debe ser económica, portable y escalable.

### 3.2 MODELOS QUE QUEREMOS UTILIZAR

Evaluar las versiones estables y sus licencias comerciales antes de instalarlas.

IMAGEN

* Qwen-Image: generación de personajes y escenarios.
* FLUX: generación y edición de imágenes.
* Z-Image: alternativa ligera y rápida.
* Nano Banana: alternativa mediante API externa, no instalación local.

Objetivo:

* Crear personajes.
* Mantener un estilo cartoon homogéneo.
* Generar expresiones, poses y vistas.
* Crear escenarios de Oviedo.
* Utilizar referencias visuales.
* Investigar entrenamiento LoRA para fijar nuestro estilo.

VÍDEO

* Wan 2.2 como primera opción de pruebas.
* WanGP como interfaz de ejecución y gestión.
* Evaluar otros modelos compatibles según calidad, velocidad y VRAM.

Objetivo:

* Generar planos animados.
* Animar personajes.
* Generar movimiento de cámara.
* Trabajar con referencias visuales.
* Producir clips de 4-8 segundos.

AUDIO

* Qwen3-TTS para voces.
* Kokoro o Piper como alternativas ligeras.
* ACE-Step para generación musical.

Objetivo:

* Crear voces permanentes por personaje.
* Generar diálogos.
* Crear ambientes y música.
* Preparar audio para sincronización labial.

### 3.3 PROVEEDORES GPU

Comparar proveedores de GPU alquilada:

* Vultr.
* RunPod.
* Modal.
* Otros proveedores que ofrezcan GPU NVIDIA.

Evaluar especialmente:

* RTX 4090.
* RTX 5090.
* L40S.
* A100.
* H100.
* Otras GPU con buena relación VRAM/precio.

No asumir que todos los proveedores ofrecen todas las GPU.

Comparar precios reales, disponibilidad, almacenamiento persistente, transferencia de datos y costes de arranque.

Vultr será inicialmente una opción para aprovechar posibles créditos promocionales.

### 3.4 PERSISTENCIA DE MODELOS Y DATOS

Este punto es prioritario.

Queremos evitar descargar e instalar modelos cada vez que alquilemos una GPU.

Diseñar un sistema que conserve:

* Pesos de modelos.
* Checkpoints.
* LoRA.
* VAE.
* Encoders.
* Configuraciones.
* Workflows.
* Extensiones.
* Dependencias.
* Imágenes de referencia.
* Resultados generados.

Investigar las opciones de almacenamiento persistente de cada proveedor.

Separar claramente:

A. Disco de sistema y aplicaciones.

B. Almacenamiento persistente de modelos.

C. Almacenamiento de proyectos y activos.

D. Almacenamiento temporal de trabajo.

Los modelos deben estar disponibles independientemente de que la GPU esté encendida o apagada.

### 3.5 ARRANQUE RÁPIDO

Diseñar un sistema de arranque que permita:

1. Seleccionar el proveedor GPU.
2. Arrancar o alquilar una instancia compatible.
3. Conectar el almacenamiento persistente.
4. Activar el entorno Docker.
5. Comprobar drivers y CUDA.
6. Iniciar WanGP y los servicios necesarios.
7. Comprobar que los modelos están disponibles.
8. Conectar la aplicación principal.
9. Empezar a trabajar.

Queremos minimizar el tiempo entre solicitar una GPU y poder generar contenido.

Estudiar:

* Imágenes Docker preparadas.
* Volúmenes persistentes.
* Cachés de modelos.
* Arranque automático.
* Scripts de inicialización.
* Health checks.
* Descarga incremental de modelos cuando sea necesaria.

### 3.6 CONFIGURACIONES PREPARADAS

Crear perfiles de ejecución:

PERFIL IMAGEN

GPU adecuada para Qwen-Image, FLUX y generación de personajes.

PERFIL VÍDEO

GPU con VRAM suficiente para Wan y WanGP.

PERFIL AUDIO

GPU o CPU según los requisitos de TTS y generación musical.

PERFIL COMPLETO

Entorno con varios modelos disponibles para trabajar sin cambiar continuamente de configuración.

Evaluar si resulta más económico mantener una sola GPU potente o arrancar distintas GPU según el trabajo.

### 3.7 WAN-GP

Instalar WanGP en un entorno reproducible.

Configurar:

* Modelos.
* Rutas persistentes.
* Workflows.
* Parámetros.
* API o mecanismos de comunicación.
* Arranque automático.
* Gestión de errores.

La aplicación principal debe poder conectarse a WanGP sin depender de un proveedor concreto.

### 3.8 AUTOMATIZACIÓN DE INFRAESTRUCTURA

Preparar scripts para:

* Crear o arrancar instancias.
* Conectar volúmenes.
* Iniciar servicios.
* Comprobar disponibilidad.
* Apagar servicios.
* Destruir instancias cuando corresponda.
* Evitar costes innecesarios.
* Recuperar el entorno después de una interrupción.

Nunca destruir automáticamente volúmenes persistentes ni datos del proyecto.

Diferenciar claramente entre detener una máquina, eliminarla y eliminar su almacenamiento.

### 3.9 CONTROL DE COSTES

Diseñar un sistema para registrar:

* Tiempo de GPU.
* Coste por generación.
* Coste por modelo.
* Coste por corto.
* Tiempo de arranque.
* Tiempo de descarga.
* Coste de almacenamiento.
* Coste de transferencia.

Queremos poder comparar proveedores y elegir automáticamente la opción más económica compatible con cada trabajo.

### 3.10 RESULTADO ESPERADO

Queremos disponer de un entorno donde:

* Los modelos estén instalados y conservados.
* Los personajes y escenarios estén almacenados permanentemente.
* Los workflows estén preparados.
* Las dependencias estén configuradas.
* La infraestructura GPU sea intercambiable.
* El arranque esté automatizado.
* Podamos empezar a generar contenido con el mínimo tiempo de espera.

La experiencia ideal será:

ARRANCAR GPU → CONECTAR ALMACENAMIENTO → INICIAR SERVICIOS → COMPROBAR MODELOS → TRABAJAR.

### 3.11 PRIMERA TAREA

No instalar todavía todos los modelos.

Primero:

1. Comparar proveedores GPU y sus opciones de almacenamiento persistente.
2. Seleccionar una configuración inicial económica.
3. Determinar qué GPU necesitamos para cada modelo.
4. Diseñar la arquitectura Docker.
5. Diseñar el almacenamiento persistente.
6. Diseñar el procedimiento de arranque y apagado.
7. Calcular costes mensuales aproximados.
8. Proponer un primer entorno funcional para pruebas.

Priorizar soluciones reproducibles, abiertas y portables.

No instalar modelos que no vayamos a utilizar inmediatamente.

Comprobar las licencias y requisitos reales de cada modelo antes de seleccionarlo.

---

## 4. PLAN MAESTRO: CALIDAD, AUTOMATIZACIÓN Y ESCALABILIDAD DEL PROYECTO

### 4.1 OBJETIVO

Desarrollar una plataforma profesional de producción de cortos animados mediante IA, ambientados en Oviedo.

Objetivo de producción:

* Hasta 90 cortos mensuales.
* Aproximadamente 90 segundos por corto.
* Calidad visual homogénea.
* Personajes reconocibles y consistentes.
* Animación real.
* Diálogos y voces sincronizados.
* Escenarios reconocibles.
* Máxima reutilización de recursos.

La plataforma debe poder evolucionar durante años sin depender de un único modelo, proveedor o tecnología.

Quiero que analices los aspectos adicionales que necesitamos para conseguir un producto de calidad profesional.

### 4.2 DIRECCIÓN ARTÍSTICA Y CONTINUIDAD VISUAL

Diseñar un sistema de dirección artística centralizado.

Debe existir una biblia visual que controle:

* Estilo gráfico.
* Proporciones.
* Anatomía cartoon.
* Expresiones.
* Colores.
* Contornos.
* Iluminación.
* Sombras.
* Vestuario.
* Fondos.

Implementar mecanismos para detectar desviaciones visuales entre personajes y escenarios.

Los nuevos recursos deben compararse con referencias maestras.

Estudiar el uso de:

* LoRA.
* Imágenes de referencia.
* Control de poses.
* Control de profundidad.
* Control de composición.
* Modelos de edición.
* Embeddings o referencias de identidad, cuando sean útiles.

### 4.3 SISTEMA DE IDENTIDAD DE PERSONAJES

Un personaje debe conservar su identidad durante toda la serie.

Diseñar un sistema para controlar:

* Cara.
* Pelo.
* Ojos.
* Complexión.
* Altura relativa.
* Ropa.
* Accesorios.
* Edad aparente.
* Voz.
* Gestos característicos.

Crear una ficha técnica por personaje y un conjunto de referencias validadas.

Investigar cómo mantener la identidad del personaje en distintos planos, ángulos, expresiones, iluminaciones y movimientos.

Evitar que cada generación produzca una versión ligeramente diferente del mismo personaje.

### 4.4 CONTINUIDAD NARRATIVA

Crear un sistema de memoria narrativa de la serie.

Debe registrar:

* Personajes y relaciones.
* Personalidades.
* Lugares habituales.
* Historia de cada personaje.
* Acontecimientos anteriores.
* Objetos importantes.
* Vestuario.
* Situación temporal.
* Continuidad entre episodios.

Un personaje no debe cambiar de personalidad, aspecto o circunstancias sin justificación narrativa.

### 4.5 DIRECCIÓN AUTOMÁTICA DE ESCENAS

Desarrollar un director de escena IA capaz de interpretar un guion y convertirlo en una producción audiovisual.

Debe encargarse de:

* Descomponer la historia.
* Crear escenas.
* Diseñar planos.
* Seleccionar personajes.
* Seleccionar escenarios.
* Determinar posiciones.
* Definir movimientos.
* Proponer encuadres.
* Crear diálogos.
* Preparar prompts.
* Establecer duraciones.
* Coordinar audio y vídeo.

Debe poder generar un storyboard previo para revisión.

El usuario debe poder modificar la planificación antes de lanzar generaciones costosas.

### 4.6 ANIMACIÓN Y REALISMO DEL MOVIMIENTO

La calidad no depende únicamente de que los personajes tengan buen aspecto.

Hay que controlar:

* Caminatas.
* Gestos.
* Expresiones.
* Movimientos corporales.
* Interacciones.
* Contacto con objetos.
* Contacto con el suelo.
* Movimiento de cámara.
* Sincronización labial.

Investigar técnicas de:

* Image-to-video.
* Video-to-video.
* Motion transfer.
* Pose control.
* Lip-sync.
* Composición por capas.
* Animación 2D/3D híbrida.

Determinar qué acciones conviene generar mediante IA y cuáles pueden resolverse con animaciones reutilizables.

### 4.7 REUTILIZACIÓN DE RECURSOS

Crear una biblioteca de recursos audiovisuales reutilizables.

Ejemplos:

* Personas caminando.
* Personas sentadas.
* Parejas hablando.
* Niños jugando.
* Camareros trabajando.
* Ciclistas.
* Perros paseando.
* Multitudes.
* Tráfico.
* Elementos ambientales.

Estudiar cómo almacenar clips con transparencia o fondos adecuados para reutilizarlos en diferentes escenarios.

Crear un sistema de clasificación y búsqueda por:

* Personaje.
* Acción.
* Duración.
* Perspectiva.
* Cámara.
* Escenario.
* Iluminación.

La reutilización debe reducir costes sin producir una sensación de repetición evidente.

### 4.8 CONTROL DE CALIDAD AUTOMÁTICO

Este apartado es prioritario.

Crear un sistema de evaluación de los vídeos generados.

Debe comprobar:

* Coherencia de personajes.
* Errores anatómicos.
* Deformaciones.
* Cambios de vestuario.
* Objetos que aparecen o desaparecen.
* Movimientos extraños.
* Problemas de sincronización.
* Errores de audio.
* Continuidad espacial.
* Calidad de imagen.
* Cumplimiento del guion.

Investigar modelos de visión artificial y evaluación audiovisual para detectar problemas.

Cada plano debe tener un estado:

* Pendiente.
* Generando.
* Generado.
* Validado.
* Rechazado.
* Pendiente de regeneración.

No queremos montar automáticamente planos defectuosos.

### 4.9 SISTEMA DE REGENERACIÓN INTELIGENTE

Cuando un plano falle, no regenerar necesariamente toda la escena.

Diseñar un sistema que identifique:

* Qué ha fallado.
* Qué debe corregirse.
* Qué referencias deben mantenerse.
* Qué parámetros conviene modificar.

Conservar las versiones anteriores.

Registrar los resultados para aprender qué configuraciones funcionan mejor.

### 4.10 POSTPRODUCCIÓN AUTOMÁTICA

Crear un sistema de montaje que permita:

* Unir planos.
* Ajustar duraciones.
* Sincronizar audio.
* Añadir música.
* Añadir efectos.
* Ajustar volúmenes.
* Aplicar transiciones.
* Corregir color.
* Añadir títulos y créditos.
* Exportar el corto final.

Evaluar FFmpeg y otras herramientas de postproducción.

El resultado debe tener una calidad audiovisual uniforme.

### 4.11 GESTIÓN DE PRODUCCIÓN

Desarrollar un panel de control para gestionar todos los cortos.

Debe mostrar:

* Guiones.
* Escenas.
* Planos.
* Personajes utilizados.
* Recursos disponibles.
* Trabajos en curso.
* Trabajos terminados.
* Errores.
* Costes.
* Tiempos de generación.

Incorporar un sistema de colas para procesar múltiples cortos y planos.

Priorizar trabajos y evitar saturar las GPU.

### 4.12 OPTIMIZACIÓN ECONÓMICA

El objetivo es producir hasta 90 cortos mensuales sin que el coste sea desproporcionado.

Medir:

* Coste por imagen.
* Coste por personaje.
* Coste por plano.
* Coste por segundo de vídeo.
* Coste por corto terminado.
* Tiempo de generación.
* Porcentaje de regeneraciones.

Estudiar estrategias:

* Reutilización de recursos.
* Modelos locales.
* API externas cuando sean más económicas.
* GPU bajo demanda.
* Cuantización.
* Cachés.
* Generación por lotes.
* Automatización del apagado de GPU.

No optimizar únicamente el coste: hay que mantener un nivel de calidad mínimo.

### 4.13 DERECHOS Y LICENCIAS

Comprobar las licencias comerciales de:

* Modelos.
* Checkpoints.
* LoRA.
* Datasets.
* Voces.
* Música.
* Recursos gráficos.
* Software utilizado.

Registrar las versiones y licencias de cada componente.

Evitar dependencias que puedan impedir una explotación comercial futura.

Establecer también criterios de autorización y trazabilidad para las voces, imágenes y referencias de personas reales.

### 4.14 COPIAS DE SEGURIDAD Y PROTECCIÓN DEL PROYECTO

Diseñar un sistema de copias de seguridad de:

* Base de datos.
* Personajes.
* Escenarios.
* Prompts.
* Configuraciones.
* Modelos.
* Guiones.
* Proyectos.
* Vídeos terminados.

La biblioteca de activos y los datos del proyecto nunca deben depender exclusivamente de una instancia GPU.

Probar periódicamente la recuperación de copias.

### 4.15 MÉTRICAS Y MEJORA CONTINUA

Crear indicadores para evaluar el funcionamiento real de la plataforma.

Entre ellos:

* Cortos terminados por mes.
* Porcentaje de planos aceptados a la primera.
* Número medio de regeneraciones.
* Tiempo medio por corto.
* Coste medio por corto.
* Errores por modelo.
* Consistencia visual.
* Calidad audiovisual.
* Tiempo de intervención humana.

Utilizar estas métricas para mejorar progresivamente el sistema.

### 4.16 PLAN DE DESARROLLO POR FASES

Proponer una hoja de ruta realista:

FASE 1: Prueba de concepto.

* Dos personajes.
* Un escenario.
* Un diálogo.
* Movimiento.
* Audio.
* Corto de prueba.

FASE 2: Universo visual.

* Biblia visual.
* Biblioteca de personajes.
* Escenarios reutilizables.
* Voces permanentes.

FASE 3: Automatización.

* Interpretación de guiones.
* Dirección de escenas.
* Generación automática de planos.
* Postproducción.

FASE 4: Control de calidad.

* Validación automática.
* Regeneración inteligente.
* Continuidad narrativa.

FASE 5: Producción.

* Colas.
* Paralelización.
* Gestión de GPU.
* Optimización de costes.

FASE 6: Escalabilidad.

* Hasta 90 cortos mensuales.
* Monitorización.
* Mejora continua.
* Reducción de intervención manual.

### 4.17 TU MISIÓN COMO ARQUITECTO DEL PROYECTO

Quiero que analices todo lo anterior y detectes también aquellos aspectos importantes que no hayamos contemplado.

No te limites a aceptar mis planteamientos: cuestiona las decisiones que puedan generar problemas técnicos, económicos o de calidad.

Distingue entre:

* Imprescindible desde el principio.
* Necesario a medio plazo.
* Mejoras futuras.

No desarrolles todo de golpe.

Propón una arquitectura y una hoja de ruta que permitan validar cada fase antes de invertir más recursos.

El objetivo final no es simplemente generar vídeos mediante IA.

Es construir una fábrica audiovisual automatizada, con identidad artística propia, personajes persistentes, continuidad narrativa, calidad controlada y capacidad para producir 90 cortos mensuales de forma sostenible.

---

**Fin del prompt maestro.** Este fichero es la fuente de verdad del proyecto y debe consultarse antes de cualquier decisión técnica o de implementación.