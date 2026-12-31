# TENDENCIAS-DOMINIO1-OTROS-SECTORES.md — Proyecto carbajones

## Propósito y alcance

Este fichero analiza tendencias de otros sectores que pueden aplicarse al proyecto de generación de cortos animados con IA en Oviedo. Es un documento de diseño únicamente: no se escribe código de producto.

**Proyecto:** carbajones (PoC, micro, prospectivo, sin Taiga)  
**Dominio:** D8 — Tendencias de otros sectores  
**Estado:** diseño únicamente / no se escribe código  
**Fecha:** 30 de diciembre de 2026  
**Responsable:** Jefe de Proyecto (JP) del proyecto  
**VPS base:** `/home/ubuntu/vps-config/` (única fuente de verdad de puertos, servicios y credenciales)  
**Fuente de verdad del proyecto:** `PROMPT_MAESTRO.md`

---

## 1. Tendencias del sector de animación tradicional

| Tendencia | Descripción | Aplicación a carbajones |
|-----------|-------------|-------------------------|
| Producción por episodios | Series cortas con personajes recurrentes y continuidad narrativa entre entregas. | Aplicable directamente: cada corto de 90 segundos es un episodio con los mismos personajes de Oviedo. |
| Biblia de estilo | Documento centralizado que define el aspecto visual de personajes, entornos, colores y contornos. | Aplicable directamente: la biblia visual del proyecto es el núcleo de la consistencia gráfica. |
| Model sheets | Hojas de referencia con vistas frontal, lateral y trasera de cada personaje, expresiones y poses. | Aplicable: se definen en la ficha técnica de personaje (identificador, vistas, expresiones, vestuario, voz). |
| Storyboard | Secuencia de dibujos que planifica cada plano antes de animar, revisable por el cliente. | Aplicable: el director de escena IA genera el storyboard previo y el usuario lo aprueba antes de generar. |
| Reutilización de activos | Fondos, ciclos de caminata, expresiones y acciones se reutilizan entre episodios para abaratar costes. | Aplicable: biblioteca de activos reutilizables (personajes, escenarios, acciones de figurantes). |
| Planos cortos | División de la historia en tomas de pocos segundos (4-8 s) que se ensamblan luego. | Aplicable directamente: cada corto se divide en planos de 4-8 segundos según las capacidades del modelo de vídeo. |

---

## 2. Tendencias del sector de videojuegos

| Tendencia | Descripción | Aplicación a carbajones |
|-----------|-------------|-------------------------|
| NPC con IA generativa | Personajes no jugadores con diálogos y reacciones generados dinámicamente por IA. | Aplicable: personajes con voces generadas por IA (Qwen3-TTS, Kokoro, Piper) y diálogos automáticos. |
| Mundos generados proceduralmente | Entornos creados algoritmicamente con reglas y semillas controladas. | Parcialmente aplicable: escenarios de Oviedo generados por IA pero anclados a referencias visuales reales. |
| Captura de movimiento (mocap) | Movimiento real transferido a personajes digitales para animación fiel. | Parcialmente aplicable: sirve como referencia de movimiento para la generación de vídeo por IA (Wan 2.2). |
| Identidad persistente de personajes | Un personaje conserva cara, ropa, voz y gestos a lo largo de toda la partida/serie. | Aplicable directamente: sistema de identidad de personajes con ficha técnica y referencias validadas. |
| Motores en tiempo real (Unreal, Unity) | Renderizado rápido y previsualización de escenas antes del rodaje definitivo. | No aplicable directamente: el proyecto usa generación de IA, no renderizado en tiempo real tradicional. Útil solo como referencia de previsualización. |
| Bucle de animación reutilizable | Ciclos de caminata,Idle y gestos guardados y reusables entre escenas. | Aplicable: acciones de figurantes (caminar, sentarse, tomar algo en terraza) como clips reutilizables. |

---

## 3. Tendencias del sector de contenido para redes sociales

| Tendencia | Descripción | Aplicación a carbajones |
|-----------|-------------|-------------------------|
| Vídeos verticales cortos | Formatos de 15-60 segundos para TikTok, Reels y Shorts. | Parcialmente aplicable: el proyecto apunta a 90 segundos, pero los planos cortos pueden adaptarse a formato vertical. |
| Contenido generado por IA | Vídeos e imágenes creados completamente por inteligencia artificial. | Aplicable directamente: es el núcleo del proyecto (imagen + vídeo + audio generados por IA). |
| Personajes virtuales (VTubers) | Avatares animados con expresiones y sincronización labial en tiempo real. | Parcialmente aplicable: los personajes de carbajones son animados por IA, no en tiempo real directo. |
| Narración rápida | Historias contadas en segundos con ritmo rápido y planos breves. | Aplicable: los planos de 4-8 segundos permiten un ritmo ágil adecuado a consumo digital. |
| Formato vertical 9:16 | Consumo predominante en móviles. | Parcialmente aplicable: depende del canal de distribución final; el sistema debe poder exportar en varios formatos. |

---

## 4. Tendencias del sector de producción audiovisual profesional

| Tendencia | Descripción | Aplicación a carbajones |
|-----------|-------------|-------------------------|
| Virtual production | Rodaje con fondos virtuales y entornos generados en tiempo real sobre LED. | Parcialmente aplicable: los escenarios de Oviedo generados por IA funcionan como fondos virtuales controlados. |
| Flujos de trabajo en la nube | Producción colaborativa remota con GPU y almacenamiento en la nube. | Aplicable: la arquitectura permite trabajar de forma remota con proveedores de GPU intercambiables (Vultr, RunPod, local). |
| Postproducción automatizada | Montaje, corrección de color, sincronización de audio y exportación automatizados. | Aplicable: el sistema de postproducción del proyecto ensambla planos, sincroniza audio y exporta el corto final. |
| Control de versiones de activos | Gestión de versiones de personajes, escenarios, prompts y recursos. | Aplicable: el sistema de almacenamiento organiza versiones de personajes, escenarios y generaciones. |
| Pipeline modular | Separación entre aplicación, motor de generación e infraestructura. | Aplicable directamente: arquitectura modular con adaptadores de modelos independientes del proveedor de GPU. |
| Medición de costes por minuto de vídeo | Seguimiento del coste de producción por segundo de contenido final. | Aplicable: control de costes GPU por imagen, por plano y por corto terminado (objetivo: 90 cortos mensuales). |

---

## 5. Patrones UX aplicables

| Patrón | Descripción | Aplicación a carbajones |
|--------|-------------|-------------------------|
| Interfaz de chat para generación | El usuario describe lo que quiere en lenguaje natural y el sistema lo interpreta. | Aplicable: el usuario describe el guion narrativamente y el director de escena IA lo convierte en instrucciones de producción. |
| Tablero de producción | Vista de estado de todos los trabajos en curso, terminados y con errores. | Aplicable: panel de gestión de producciones con colas, estados de planos y costes. |
| Vista previa de planos | Previsualización y aprobación de cada plano antes de montar el corto. | Aplicable: el usuario revisa cada plano antes de aceptar su montaje en el corto final. |
| Biblioteca de activos | Galería de personajes, escenas y recursos reutilizables con clasificación. | Aplicable: biblioteca de activos del proyecto (personajes, escenarios, objetos, voces). |
| Historial de versiones | Conservación de versiones anteriores de cada recurso para comparación y recuperación. | Aplicable: el sistema conserva versiones anteriores de planos y generaciones para regeneración inteligente. |

---

## 6. Validación de propuesta de valor

| Propuesta de valor | Evidencia de otros sectores | Viabilidad para carbajones |
|-------------------|----------------------------|---------------------------|
| Personajes recurrentes con identidad estable | Series de animación tradicional, videojuegos con personajes recurrentes | Alta: patrón probado y directamente transferible. |
| Escenarios reales reconocibles (Oviedo) | Películas y series rodadas en localizaciones reales | Alta: aplica el mismo principio a la generación de IA con referencias de Oviedo. |
| Automatización de la producción | Flujos de trabajo en la nube, postproducción automatizada, pipelines profesionales | Alta: tendencias consolidadas en producción audiovisual profesional. |
| Contenido generado por IA a escala | Vídeos cortos de TikTok/Reels/Shorts generados por IA | Media: mercado emergente con calidad variable; requiere control de calidad estricto. |
| Voces reconocibles por personaje | Asistentes de voz, videojuegos con voces generadas, VTubers | Alta: tecnología TTS madura (Qwen3-TTS, Kokoro, Piper) con identidad vocal por personaje. |
| Planos cortos de 4-8 segundos ensamblados | Montaje audiovisual profesional, contenido para redes sociales | Alta: estándar de la industria para mantener ritmo y facilitar generación por IA. |

---

## 7. Lecciones aprendidas de otros sectores

| Lección | Aplicación a carbajones |
|---------|-------------------------|
| La consistencia visual es crítica para la marca | Mantener una biblia visual estricta y personajes de referencia validados en cada generación. |
| La automatización sin control de calidad produce basura | Implementar control de calidad automático antes del montaje: estados de plano (Pendiente, Generado, Validado, Rechazado). |
| La reutilización de activos reduce costes drásticamente | Crear biblioteca de personajes, escenarios, voces y acciones de figurantes reutilizables entre cortos. |
| La nube permite escalar sin infraestructura propia | Usar proveedores de GPU bajo demanda y apagar instancias cuando no se usen, sin perder modelos ni activos persistentes. |
| El usuario final no necesita saber cómo funciona la IA | Interfaz simple: describir narrativamente, recibir el corto; ocultar complejidad de prompts y adaptadores. |
| El control de versiones de activos evita pérdidas | Conservar versiones anteriores de personajes, escenarios, prompts y generaciones para auditoría y recuperación. |

---

## 8. RESTRICCIONES Y GUARDRAILS (verificables SÍ/NO)

| # | Restricción | Verificación | SÍ / NO |
|---|-------------|--------------|---------|
| R1 | Todo en `127.0.0.1` en el PoC. | Ningún servicio expuesto a internet. | [ ] |
| R2 | No exponer puertos a internet. | Solo túneles SSH para acceso externo. | [ ] |
| R3 | No hardcodear secretos. | Uso de `.env` con permisos `600`. | [ ] |
| R4 | No escribir código de producto. | Solo análisis de tendencias y patrones UX. | [ ] |
| R5 | No inventar puertos/credenciales fuera de `/home/ubuntu/vps-config/`. | Todos los puertos y servicios listados en HOWTO-VPS-CONFIG.md. | [ ] |
| R6 | Proyecto micro: sin Taiga. | Gestión solo en `TODO.md`. | [ ] |
| R7 | Las tendencias analizadas deben ser reales y verificables. | Cada tendencia tiene ejemplo de sector y aplicación documentada. | [ ] |
| R8 | La propuesta de valor debe validarse con evidencia de otros sectores. | Cada propuesta tiene evidencia de viabilidad en otro sector. | [ ] |
| R9 | No depender de un único proveedor de GPU ni modelo de IA. | Arquitectura con adaptadores de modelos e infraestructura intercambiable. | [ ] |
| R10 | No asumir capacidades no comprobadas de los modelos. | Cualquier capacidad no verificada se indica como pendiente de validación. | [ ] |

---

## 9. PRÓXIMO SUBAGENTE RECOMENDADO

**Se recomienda lanzar el subagente de análisis de gaps (Fase 9) como siguiente.**

Justificación: Con las tendencias de otros sectores analizadas, el siguiente paso lógico es identificar las brechas, mejoras y bloqueos del proyecto: qué falta, qué no se ha contemplado, qué equipo se necesita y qué responsabilidades son transversales. Esto cierra la prospección antes de pasar a los ciclos de diseño detallado (HLD, LLD, análisis funcional, análisis técnico).

---

**Fin del documento. No se ha escrito código.**
