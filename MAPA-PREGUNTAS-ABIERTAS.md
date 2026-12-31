# MAPA-PREGUNTAS-ABIERTAS.md — Proyecto carbajones

## Propósito y alcance

Este fichero es el **Mapa de Preguntas Abiertas** del proyecto de generación de cortos animados con IA (carbajones). Cada dominio representa un área de incertidumbre que debe resolverse durante la prospección de requisitos antes de escribir código de producto.

**Proyecto:** carbajones (PoC, micro, prospectivo, sin Taiga)  
**Dominio:** D1 — Mapa de preguntas abiertas  
**Estado:** diseño únicamente / no se escribe código  
**Fecha:** 30 de diciembre de 2026  
**Responsable:** Jefe de Proyecto (JP) del proyecto  
**VPS base:** `/home/ubuntu/vps-config/` (única fuente de verdad de puertos, servicios y credenciales)  
**Fuente de requisitos:** `PROMPT_MAESTRO.md` (raíz del proyecto)

---

## 1. Dominios del proyecto (orden lógico de resolución)

| ID | Dominio | Preguntas abiertas principales | Prioridad |
|----|---------|-------------------------------|-----------|
| D1 | Personajes y identidad visual | ¿Cómo mantener la identidad visual de un personaje entre generaciones y planos? ¿Cuántas referencias por personaje son necesarias? ¿Qué vistas (frontal, lateral, trasera) y expresiones son mínimas? ¿Qué modelos de imagen soportan IP-Adapter o referencia de imagen para fijar identidad? | Alta |
| D2 | Escenarios de Oviedo y continuidad espacial | ¿Qué localizaciones reales de Oviedo son reconocibles generadas por IA (Catedral, Fontán, Campo San Francisco, Gascona, Uría, Escandalera, Ayuntamiento, Parque de Invierno, Calle Mon, Monte Naranco)? ¿Necesitamos imágenes reales de referencia de cada localización? ¿Cómo mantener continuidad espacial entre planos de una misma escena? | Alta |
| D3 | Motor de generación de vídeo | ¿Wan 2.2 / WanGP genera movimiento real de personajes hablando, caminando y gesticulando en clips de 4-8 segundos? ¿Cuál es la duración máxima real de un clip generado? ¿Qué calidad de movimiento permite realmente? ¿WanGP se puede ejecutar en Vultr, RunPod, servidor propio o Colab? | Alta |

> [!WARNING] ¿Wan 2.2 permite realmente movimiento real de personajes hablando y caminando en clips de 4-8 segundos? Verificar antes de comprometerse.

| D4 | Motor de generación de imágenes | ¿Nano Banana (API externa) vs modelos locales (Qwen-Image, FLUX, Z-Image)? ¿Cuál mantiene mejor la identidad del personaje y el estilo cartoon de la biblia visual? ¿La arquitectura permite cambiar de modelo sin modificar el resto del sistema? | Alta |

> [!IMPORTANT] Decidir entre Nano Banana (API externa, pago por uso) y modelos locales (SDXL, Qwen-Image, FLUX). Afecta cuota y coste por imagen.

| D5 | Motor de audio y voces | ¿Qwen3-TTS, Kokoro o Piper para voces permanentes por personaje? ¿Cómo sincronizar labios con el movimiento generado? ¿ACE-Step para música y ambientes? ¿Qué licencias comerciales tienen cada modelo? | Alta |
| D6 | Planificación de planos y escenas | ¿Cómo dividir un corto de 90 segundos en planos de 4-8 segundos? ¿Qué información debe llevar cada plano (escenario, personajes, acción, cámara, duración, diálogo, audio, referencias)? ¿Cuántos planos por corto son realistas generar sin supervisión humana? | Alta |
| D7 | Automatización de guiones (dirección de escena IA) | ¿Cómo transformar un guion narrativo en instrucciones técnicas de producción? ¿Qué información extrae el director de escena IA (escenario, personajes, acciones, diálogos, cámara, ambiente, efectos de sonido)? ¿Puede generar un storyboard previo para revisión humana? | Alta |
| D8 | Almacenamiento y portabilidad | ¿Dónde se almacenan modelos, referencias, prompts, generaciones y metadatos? ¿Cómo trasladar todo el sistema a otro proveedor GPU sin perder datos? ¿Qué estructura de carpetas es portable y reproducible con Docker? | Alta |
| D9 | Infraestructura GPU y proveedores | ¿Vultr, RunPod, Modal o servidor propio? ¿Qué GPU mínima se necesita para Wan 2.2 (VRAM, CUDA, drivers)? ¿Cuál es el coste mensual aproximado por corto? ¿Cómo evitar costes innecesarios de GPU encendida sin uso? | Alta |
| D10 | Control de calidad y regeneración inteligente | ¿Cómo detectar que un plano es defectuoso (errores anatómicos, cambios de vestuario, objetos que aparecen o desaparecen, movimientos extraños)? ¿Cómo regenerar solo el plano fallido sin repetir toda la escena? ¿Cada plano debe tener estados (pendiente, generando, validado, rechazado)? | Media |
| D11 | Postproducción y montaje | ¿Cómo unir planos, ajustar duraciones, sincronizar audio, añadir música y efectos? ¿FFmpeg es suficiente para el montaje final? ¿Cómo aplicar transiciones, corregir color y añadir títulos y créditos? | Media |
| D12 | Costes y optimización económica | ¿Cuál es el coste por imagen, por plano y por corto terminado? ¿Cómo optimizar para 90 cortos mensuales? ¿Cuándo conviene modelo local vs API externa? ¿Qué porcentaje de regeneraciones es aceptable? | Alta |
| D13 | Derechos, licencias y seguridad | ¿Qué licencias comerciales tienen los modelos, checkpoints, LoRA, voces y música utilizados? ¿Cómo registrar versiones y licencias de cada componente? ¿Cómo gestionar autenticación, credenciales y protección de API sin exponer secretos? | Media |

---

## 2. Orden lógico de resolución

```
D1 → D2 → D4 → D3 → D5 → D6 → D7 → D8 → D9 → D10 → D11 → D12 → D13
```

**Justificación:**

- **D1 (Personajes)** es el punto de partida: sin personajes definidos no se puede diseñar nada más. La identidad visual es la base de todo el proyecto.
- **D2 (Escenarios)** sigue directamente: los escenarios de Oviedo son el entorno donde se mueven los personajes y deben estar definidos antes de planificar planos.
- **D4 (Imagen)** se resuelve antes que vídeo porque los personajes y escenarios se generan primero como imágenes de referencia; el vídeo depende de estas imágenes (image-to-video).
- **D3 (Vídeo)** se valida tras la imagen: hay que confirmar que el motor de vídeo puede animar las imágenes generadas con movimiento real en clips de 4-8 segundos.
- **D5 (Audio)** depende de los personajes (voces asociadas) y de los planos (diálogos, sincronización labial).
- **D6 (Planificación de planos)** estructura el corto en unidades de generación; necesita personajes, escenarios, audio y motores definidos.
- **D7 (Automatización de guiones)** convierte el guion narrativo en planos técnicos; requiere que D6 ya exista.
- **D8 (Almacenamiento)** define dónde y cómo se guardan todos los activos generados; debe resolverse antes de generar en masa.
- **D9 (Infraestructura GPU)** decide dónde se ejecuta la generación; depende del almacenamiento y de los modelos seleccionados en D3 y D4.
- **D10 (Calidad)** asegura que lo generado es válido; se necesita después de tener un pipeline de generación completo.
- **D11 (Postproducción)** ensambla los planos validados en el corto final; requiere salida de D3 y validación de D10.
- **D12 (Costes)** mide la viabilidad económica una vez se conocen tiempos, modelos, GPU y volumen de producción objetivo (90 cortos/mes).
- **D13 (Derechos y seguridad)** cubre el cierre legal y de seguridad antes de cualquier despliegue o uso comercial.

---

## 3. Perguntas críticas que deben resolverse antes de escribir código

| # | Pregunta | Dominio | ¿Por qué es crítica? |
|---|----------|---------|---------------------|
| P1 | ¿Puede Wan 2.2 generar movimiento real de personajes hablando, caminando y gesticulando en clips de 4-8 segundos? | D3 | Si no, el objetivo principal del proyecto (movimiento real, no imágenes estáticas) no es alcanzable con este modelo. |
| P2 | ¿Puede el motor de imagen seleccionado mantener la identidad de un personaje entre 5-10 generaciones diferentes y distintos ángulos? | D1 / D4 | Si no, los personajes no serán reconocibles entre planos y se rompe la continuidad visual de la serie. |
| P3 | ¿Qué GPU mínima (VRAM, modelo) se necesita para ejecutar Wan 2.2 y WanGP de forma viable? | D9 | Determina el coste mensual de infraestructura y la viabilidad económica del proyecto. |
| P4 | ¿Qué modelos TTS permiten clonación de voz de personaje consistente y sincronización labial con el vídeo generado? | D5 | Sin voces consistentes y sincronizadas, los personajes pierden identidad y el resultado no es un corto animado real. |
| P5 | ¿Cuántos planos por corto de 90 segundos son realistas generar automáticamente sin supervisión humana? | D6 | Determina el grado de automatización posible y la intervención humana requerida por corto. |
| P6 | ¿Qué porcentaje de planos generados pasa el control de calidad a la primera sin necesidad de regeneración? | D10 | Determina el coste real de producción, el tiempo medio por corto y la necesidad de un sistema de regeneración inteligente. |

---

## 4. RESTRICCIONES Y GUARDRAILS (verificables SÍ/NO)

| # | Restricción | Verificación | SÍ / NO |
|---|-------------|--------------|---------|
| R1 | Todo en `127.0.0.1` en el PoC. Nada expuesto a internet. | Ningún servicio del proyecto expuesto sin túnel SSH. | [ ] |
| R2 | No exponer puertos a internet. | UFW denegando todo excepto SSH. | [ ] |
| R3 | No hardcodear secretos. | API keys en `.env` con permisos `600`. | [ ] |
| R4 | No escribir código de producto en esta fase. | Solo documentación, contratos, modelos de datos y arquitecturas. | [ ] |
| R5 | No inventar puertos o credenciales fuera de `/home/ubuntu/vps-config/`. | Todos los puertos y servicios listados en `HOWTO-VPS-CONFIG.md`. | [ ] |
| R6 | Proyecto micro: sin Taiga como fuente de verdad durante prospección. | Gestión de tareas solo en `TODO.md` local. | [ ] |
| R7 | No instalar dependencias pesadas de generación de imágenes en el VPS sin autorización. | Ningún modelo de varios GB descargado en el VPS sin "adelante" del cliente. | [ ] |
| R8 | No descargar modelos de varios GB sin autorización del cliente. | Ninguna descarga de modelos >1GB sin aprobación escrita. | [ ] |
| R9 | Cada entregable debe tener plantilla obligatoria (título, proyecto, dominio, estado, fecha, responsable, VPS base). | Verificado en cada fichero `.md` generado. | [ ] |
| R10 | Cada recomendación debe traducirse en tareas con checkboxes en `TODO.md`. | `TODO.md` actualizado tras cada entregable. | [ ] |
| R11 | Independencia de proveedor de GPU y modelos de IA. | La aplicación no debe depender directamente de WanGP ni de ningún modelo concreto. | [ ] |
| R12 | No asumir capacidades de modelos no comprobadas. | Si algo no está verificado, se indica como incertidumbre en este mapa. | [ ] |

---

## 5. PRÓXIMO SUBAGENTE RECOMENDADO

**Se recomienda lanzar el subagente de arquitectura de software como siguiente.**

**Justificación:** Con el mapa de preguntas abiertas definido (Fase 1), el siguiente paso lógico es definir la gobernanza y escalabilidad del proyecto (Fase 2), que establece los guardrails y criterios de parada antes de definir el alcance de requisitos (Fase 3). El subagente de arquitectura de software puede ayudar a definir los límites técnicos del proyecto, la stack tecnológica recomendada y los límites de presupuesto GPU mensual antes de comprometerse con requisitos específicos.

---

**Fin del documento. No se ha escrito código de producto.**
