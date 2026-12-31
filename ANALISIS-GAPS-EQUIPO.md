# ANALISIS-GAPS-EQUIPO.md — Proyecto carbajones

## Propósito y alcance

Este fichero analiza los gaps, mejoras y bloqueos del proyecto de generación de cortos animados con IA. Identifica la organización del equipo, la corresponsabilidad transversal y los guardrails aplicables.

**Proyecto:** carbajones (PoC, micro, prospectivo, sin Taiga)  
**Dominio:** D9 — Análisis de gaps, mejoras y bloqueos  
**Estado:** diseño únicamente / no se escribe código  
**Fecha:** 30 de diciembre de 2026  
**Responsable:** Jefe de Proyecto (JP) del proyecto  
**VPS base:** `/home/ubuntu/vps-config/` (única fuente de verdad de puertos, servicios y credenciales)  
**Fuente de requisitos:** `PROMPT_MAESTRO.md` en la raíz del proyecto

---

## 1. Gaps identificados

| ID | Gap | Descripción | Impacto | Prioridad |
|----|-----|-------------|---------|-----------|
| G1 | No se sabe si Wan 2.2 puede generar movimiento real de personajes hablando y caminando en clips de 4-8 segundos. | El objetivo principal del proyecto (movimiento real, no imágenes estáticas) depende de esta capacidad. | Alto | Alta |
| G2 | No se sabe si Nano Banana (API) mantiene la identidad del personaje entre 5-10 generaciones. | La consistencia visual es crítica para personajes recurrentes y la biblia visual. | Alto | Alta |
| G3 | No hay experiencia en sincronización labial con modelos de código abierto (Qwen3-TTS, Kokoro, Piper). | Las voces deben sincronizarse con el movimiento de labios de los personajes. | Alto | Media |
| G4 | No se conoce el coste real de generar un corto de 90 segundos con GPU cloud. | El modelo de negocio y la sostenibilidad de 90 cortos mensuales dependen de este dato. | Medio | Alta |
| G5 | No hay experiencia en integración de WanGP como servicio independiente y desacoplado. | La arquitectura depende de esta integración sin acoplar la aplicación a WanGP. | Medio | Alta |
| G6 | No se sabe cuántos planos se pueden generar automáticamente sin supervisión humana. | Determina el grado real de automatización de la dirección de escena IA. | Medio | Media |
| G7 | No se sabe cuántos planos pasan el control de calidad a la primera. | Determina el coste real de producción y el porcentaje de regeneraciones. | Medio | Media |
| G8 | No hay experiencia en generación de escenarios reales de Oviedo reconocibles (Plaza de la Catedral, Campo San Francisco, etc.). | La IA puede no generar localizaciones reconocibles, lo que rompe el requisito de ciudad real. | Medio | Alta |
| G9 | No hay experiencia en entrenamiento de LoRA para fijar la identidad visual de personajes. | Puede ser necesario para máxima consistencia visual entre episodios. | Bajo | Media |
| G10 | No se han verificado las licencias comerciales de los modelos (Wan 2.2, Qwen-Image, FLUX, Qwen3-TTS, ACE-Step, etc.). | Algunas licencias pueden impedir la explotación comercial futura. | Medio | Alta |
| G11 | No se ha definido la biblia visual concreta (contornos, paleta, proporciones, iluminación). | Es imprescindible para que todos los personajes y escenarios respeten la estética cartoon homogénea. | Medio | Alta |
| G12 | No se ha probado la portabilidad del entorno entre proveedores GPU (Vultr, RunPod, servidor propio). | El proyecto exige independencia de proveedor de infraestructura. | Medio | Media |

---

## 2. Mejoras identificadas

| ID | Mejora | Descripción | Beneficio |
|----|--------|-------------|-----------|
| M1 | Entrenar LoRA por personaje para máxima consistencia visual. | Reduce la dependencia de imágenes de referencia y refuerza la identidad del personaje en distintos planos y ángulos. | Alta |
| M2 | Crear biblioteca de acciones reutilizables (caminar, hablar, sentarse, interactuar). | Reduce coste y tiempo de generación al reutilizar clips entre planos y episodios. | Alta |
| M3 | Implementar control de calidad automático con detección de defectos (anatomía, vestuario, sincronización). | Evita montar planos defectuosos y garantiza calidad audiovisual uniforme. | Alta |
| M4 | Implementar regeneración inteligente de planos fallidos. | Identifica qué ha fallado y qué parámetros corregir, reduciendo tiempo y coste de producción. | Alta |
| M5 | Implementar director de escena IA que transforme guiones en instrucciones técnicas de producción. | El usuario describe narrativamente y el sistema genera planos, prompts y programación de producción. | Alta |
| M6 | Crear interfaz web (frontend) para gestión visual de personajes, escenarios y producciones. | Mejora la usabilidad para usuarios no técnicos y permite revisar storyboards antes de generar. | Media |
| M7 | Implementar generación de música y ambientes automática (ACE-Step). | Completa la producción audiovisual con sonido ambiental y música acorde a cada escena. | Media |
| M8 | Implementar escenarios 3D simplificados o sistemas equivalentes para control de cámara y profundidad. | Mejora la continuidad espacial entre planos sin depender exclusivamente de fondos de IA. | Media |
| M9 | Crear memoria narrativa de la serie (personajes, relaciones, lugares, acontecimientos previos). | Garantiza continuidad narrativa entre episodios y evita contradicciones de vestuario o personalidad. | Media |
| M10 | Implementar postproducción automática (montaje, sincronización de audio, títulos, exportación con FFmpeg). | Une los planos generados y produce el corto final listo para distribución. | Media |
| M11 | Implementar copias de seguridad y protección del proyecto (BD, activos, prompts, configuraciones). | La biblioteca de activos nunca depende exclusivamente de una instancia GPU. | Media |
| M12 | Implementar métricas y mejora continua (cortos por mes, coste por corto, regeneraciones, calidad). | Permite medir el funcionamiento real y optimizar progresivamente el sistema. | Baja (a medio plazo) |
| M13 | Alcanzar producción de hasta 90 cortos mensuales a pleno rendimiento. | Objetivo de producción a medio plazo definido en el PROMPT_MAESTRO.md. | Baja (a medio plazo) |

---

## 3. Bloqueos identificados

| ID | Bloqueo | Descripción | Mitigación |
|----|---------|-------------|------------|
| B1 | VRAM insuficiente en la GPU para cargar Wan 2.2 o modelos de imagen pesados. | Los modelos no cargan o fallan durante la generación. | Usar cuantificación, modelos más ligeros (Z-Image), o GPU superior (A100/L40S/RTX 4090). |
| B2 | Licencias de modelos no permiten uso comercial. | No se puede explotar comercialmente los cortos generados. | Verificar licencias antes de usar; priorizar modelos con licencia permisiva o de código abierto. |
| B3 | Coste de GPU cloud demasiado alto para 90 cortos mensuales. | El modelo de negocio no es sostenible si el coste por corto es desproporcionado. | Medir coste por corto en el prototipo; optimizar con modelos locales, cuantificación y apagado automático de GPU. |
| B4 | Sincronización labial no funciona bien con modelos de código abierto. | Los personajes no parecen hablar de forma creíble. | Usar herramientas de lip-sync externas (Wav2Lip) o aceptar sincronización aproximada en la fase inicial. |
| B5 | Disponibilidad de GPU cuando se necesita (colas, falta de stock en proveedores). | No se puede generar vídeo cuando se quiere. | Tener varios proveedores GPU como alternativa (Vultr, RunPod, servidor propio) y planificar arranques. |
| B6 | Cuota de API externa agotada (Nano Banana/Google AI Studio). | No se pueden generar imágenes de referencia. | Tener modelo local de imagen (Qwen-Image, FLUX, Z-Image) como alternativa. |
| B7 | Almacenamiento persistente de modelos y activos entre instancias GPU. | Descargar e instalar modelos cada vez encarece y ralentiza el arranque. | Usar almacenamiento persistente separado del disco de sistema y volúmenes Docker reproducibles. |
| B8 | Identidad visual inconsistente entre generaciones del mismo personaje. | Cada generación produce una versión ligeramente diferente del personaje. | Usar imágenes de referencia, LoRA por personaje y comparación contra referencias maestras de la biblia visual. |

---

## 4. Organización del equipo

| Rol | Responsabilidades | ¿Necesario en PoC? | ¿Necesario en producción? |
|-----|-------------------|--------------------|---------------------------|
| Jefe de Proyecto (JP) | Gestionar requisitos, tareas, comunicación con el cliente, validar entregables, controlar costes. | Sí | Sí |
| Arquitecto de software | Diseñar arquitectura modular, integrar WanGP, definir adaptadores de modelos, garantizar portabilidad. | Sí | Sí |
| Especialista en IA / ML Engineer | Configurar modelos, ajustar prompts, probar generación de imagen/vídeo/audio, verificar licencias. | Sí (parcial) | Sí |
| QA / Control de calidad | Validar planos generados, detectar defectos visuales y de sincronización, aprobar o rechazar planos. | Sí (parcial) | Sí |
| Desarrollador backend | Implementar API, base de datos, colas de trabajos, gestión de tareas y almacenamiento. | No (solo en ejecución) | Sí |
| Desarrollador frontend | Implementar interfaz web para gestión visual de personajes y producciones. | No | Sí (Fase 2+) |
| Especialista en vídeo / postproducción | Montaje de planos, sincronización de audio, efectos, exportación final del corto. | No (solo en ejecución) | Sí |
| Especialista en seguridad | Revisar vulnerabilidades, hardening, cumplimiento normativo, protección de API y credenciales. | No (PoC) | Sí (antes de exposición) |
| Operador de infraestructura | Arrancar/parar instancias GPU, gestionar costes, backups, almacenamiento persistente. | No (PoC) | Sí |

---

## 5. Corresponsabilidad transversal

| Área | Responsable principal | Colaboradores | Derivaciones |
|------|----------------------|---------------|--------------|
| Arquitectura | Arquitecto de software | Desarrollador backend, Especialista en IA | A API: "se enmascara"; A BD: "está guardado así"; A Infraestructura: "se desplega así" |
| Base de datos | Desarrollador backend | Arquitecto de software | A API: "se expone así"; A Seguridad: "se protege así" |
| Seguridad | Especialista en seguridad | Arquitecto de software, JP | A API: "se autentica así"; A Infraestructura: "se protege así" |
| Infraestructura | Operador de infraestructura | Arquitecto de software | A GPU: "se apaga así"; A Almacenamiento: "se respalda así"; A Costes: "se limita así" |
| Calidad | Especialista en IA + QA | Desarrollador backend | A Generación: "se regenera así"; A Montaje: "se acepta así" |
| Costes | JP | Operador de infraestructura, Especialista en IA | A GPU: "se limita así"; A Modelo: "se cambia así" |
| Licencias | JP | Especialista en IA, Especialista en seguridad | A Modelo: "se verifica así"; A Producción: "se autoriza así" |

Cada derivación se traduce en una tarea con checkbox en el `TODO.md`, asignada a un responsable concreto.

---

## 6. RESTRICCIONES Y GUARDRAILS (verificables SÍ/NO)

| # | Restricción | Verificación | SÍ / NO |
|---|-------------|--------------|---------|
| R1 | Todo en `127.0.0.1` en el PoC. | Ningún servicio expuesto a internet. | [ ] |
| R2 | No exponer puertos a internet. | Solo túneles SSH para acceso externo. | [ ] |
| R3 | No hardcodear secretos. | Uso de `.env` con permisos `600`. | [ ] |
| R4 | No escribir código de producto. | Solo análisis de gaps y equipo. | [ ] |
| R5 | No inventar puertos/credenciales fuera de `/home/ubuntu/vps-config/`. | Todos los puertos y servicios listados en `HOWTO-VPS-CONFIG.md`. | [ ] |
| R6 | Proyecto micro: sin Taiga. | Gestión solo en `TODO.md`. | [ ] |
| R7 | Cada gap tiene mitigación o plan de acción. | Verificado en tabla de gaps. | [ ] |
| R8 | Cada rol tiene responsabilidades definidas. | Verificado en tabla de equipo. | [ ] |
| R9 | Cada derivación de responsabilidad se traduce en tarea con checkbox en `TODO.md`. | Verificado en `TODO.md`. | [ ] |

---

## 7. PRÓXIMO SUBAGENTE RECOMENDADO

**Se recomienda lanzar el ciclo (a) — Visión expertos (HLD, LLD, Análisis funcional, Análisis técnico) como siguiente.**

Justificación: Con el análisis de gaps completado, el proyecto tiene identificados los dominios de prospección cerrados. El siguiente paso es diseñar los documentos de detalle: arquitectura de alto nivel (HLD), diseño detallado (LLD), análisis funcional y análisis técnico. Estos documentos serán revisados por los equipos especializados en los ciclos (b), (c) y (d).

---

**Fin del documento. No se ha escrito código.**