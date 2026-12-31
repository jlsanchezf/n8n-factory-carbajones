# INTELIGENCIA-DOMINIOX-MERCADO.md — Proyecto carbajones

## Propósito y alcance

Este fichero define la inteligencia de mercado del proyecto de generación de cortos animados con IA: contexto del mercado de vídeo con IA, indicadores de mercado, módulos vendibles, competencia y diferenciación, barreras de entrada, restricciones y guardrails, y próximo subagente recomendado.

**Proyecto:** carbajones (PoC, micro, prospectivo, sin Taiga)  
**Dominio:** D7 — Inteligencia de mercado  
**Estado:** diseño únicamente / no se escribe código  
**Fecha:** 30 de diciembre de 2026  
**Responsable:** Jefe de Proyecto (JP) del proyecto  
**VPS base:** `/home/ubuntu/vps-config/` (única fuente de verdad de puertos, servicios y credenciales)  
**Referencia técnica:** `PROMPT_MAESTRO.md` en la raíz del proyecto

---

## 1. Contexto del mercado (tendencia del mercado de vídeo con IA)

### 1.1 Tendencia del mercado de vídeo con IA

| Tendencia | Descripción | Relevancia para carbajones |
|-----------|-------------|---------------------------|
| Generación de vídeo a partir de texto/imagen | Modelos como Wan 2.2, Kling, Runway Gen-2, Pika y Sora permiten generar vídeo animado a partir de prompts y referencias visuales. | Muy alta: es la tecnología base del proyecto. Carbajones utilizará Wan 2.2 y WanGP como motor de vídeo principal. |
| Personajes consistentes entre generaciones | Demanda creciente de mantener la identidad visual de personajes en distintos planos, ángulos y episodios. | Muy alta: es el núcleo del proyecto (biblioteca de personajes con identidad estable, bíblia visual, fichas técnicas). |
| Contenido localizado y de proximidad | Contenido adaptado a ciudades, culturas y lenguas específicas, con escenarios reconocibles. | Alta: Oviedo como escenario real (Plaza de la Catedral, Campo San Francisco, Calle Gascona, etc.) es un diferenciador claro frente a ciudades genéricas. |
| Cortos para redes sociales | Vídeos cortos de 15–60 segundos para TikTok, Reels y Shorts. | Media: carbajones apunta a 90 segundos por corto, pero los planos de 4–8 segundos pueden reutilizarse como clips para redes sociales. |
| Automatización de producción audiovisual | Reducción drástica de costes y tiempos de producción mediante IA generativa. | Alta: es la propuesta central del proyecto (fábrica audiovisual automatizada con hasta 90 cortos mensuales). |
| Arquitectura independiente de proveedores | Evitar el vendor lock-in en GPU y modelos de IA; portabilidad entre proveedores. | Alta: carbajones prioriza la independencia de Vultr, RunPod, Modal u otros proveedores GPU. |

### 1.2 Oportunidad de mercado

Carbajones se posiciona en el nicho de producción de contenido animado localizado y automatizado para clientes que necesitan cortos de calidad sin los costes y tiempos de la animación tradicional. El objetivo medio de producción es de hasta 90 cortos mensuales de 90 segundos cada uno, con personajes recurrentes, escenarios reales de Oviedo y voces sincronizadas.

---

## 2. Indicadores de mercado

| Indicador | Valor estimado | Fuente | Relevancia |
|-----------|---------------|--------|------------|
| Crecimiento del mercado de IA generativa | 30–40 % anual | Informes de sector (estimación) | Mercado en expansión con demanda creciente de contenido generado por IA. |
| Coste medio de producción de un corto animado tradicional (90 segundos) | 5.000 – 50.000 € | Estimación sectorial | El proyecto busca reducir este coste drásticamente mediante IA. |
| Tiempo de producción tradicional (90 segundos) | 2 – 4 semanas | Estimación sectorial | Carbajones busca reducirlo a horas o días con producción automatizada. |
| Coste objetivo por corto con IA (prototipo) | 3 – 8 € | Estimación propia basada en costes de GPU y API | Debe validarse con el prototipo mínimo viable antes de escalar. |
| Número de creadores de contenido en España | > 100.000 | Estimación sectorial | Mercado potencial amplio para generación de cortos animados. |
| Duración media de consumo en redes sociales (vertical) | 15 – 60 segundos | Estadísticas de plataformas | Carbajones produce 90 segundos, adaptables a fragmentos para redes. |
| Número de cortos objetivo mensuales | Hasta 90 | PROMPT_MAESTRO.md (objetivo del proyecto) | Escala de producción que define la viabilidad económica del modelo. |

---

## 3. Módulos vendibles

| Módulo | Descripción | Público objetivo | Precio estimado |
|--------|-------------|------------------|-----------------|
| Generación de corto individual | Un corto de 90 segundos con personajes, escenas, voces sincronizadas y montaje final. | Creadores de contenido, agencias de comunicación, pequeñas empresas | 15 – 40 € |
| Pack de 5 cortos | Cinco cortos con mismos personajes, estilo y escenario de Oviedo. | Agencias, instituciones locales, marcas | 60 – 150 € |
| Suscripción mensual (10 cortos) | Hasta 10 cortos al mes con almacenamiento incluido y biblioteca de activos. | Productores frecuentes, agencias de marketing | 99 – 199 €/mes |
| Suscripción mensual (30 cortos) | Hasta 30 cortos al mes con almacenamiento incluido y prioridad en cola de generación. | Agencias, instituciones, productoras pequeñas | 249 – 499 €/mes |
| Personaje personalizado | Creación de un personaje con ficha técnica, referencias visuales, voz asociada y biblioteca de poses. | Cualquier cliente que quiera un personaje recurrente | 50 – 150 € |
| Escenario personalizado | Creación de un escenario reconocible de Oviedo con referencias desde varios ángulos. | Instituciones locales, turismo, ayuntamiento | 100 – 250 € |
| Voz personalizada | Clonación o creación de voz de un personaje específico, con identidad vocal reconocible. | Cualquier cliente con personajes propios | 30 – 100 € |
| Reutilización de activos | Acceso a biblioteca de planos reutilizables (personas caminando, tráfico, multitudes, ambientación). | Productores que buscan reducir costes por corto | 10 – 30 € por pack de activos |

**Nota:** Los precios estimados deben validarse contra costes reales medidos en el prototipo (GPU, API, tiempo de generación) antes de cerrar ofertas comerciales.

---

## 4. Competencia y diferenciación

| Competidor | Enfoque | Diferenciación de carbajones |
|------------|---------|------------------------------|
| Runway Gen-2 / Gen-3 | Generación de vídeo generalista a partir de texto e imagen. | Personajes recurrentes con identidad visual estable entre generaciones (no personajes diferentes en cada plano). |
| Pika Labs | Vídeo animado a partir de texto y estilo anime/3D. | Escenarios reales de Oviedo reconocibles (no ciudades ficticias ni genéricas). |
| Kling AI | Vídeo de alta calidad con movimiento realista. | Voz y sincronización labial integrada en la plataforma, no solo movimiento visual. |
| HeyGen | Avatares hablantes (cabeza y hombros) para presentaciones corporativas. | Movimiento real de cuerpo completo (caminar, gesticular, interactuar con el entorno), no solo rostro. |
| D-ID | Vídeos con caras hablando a partir de una foto estática. | Animación corporal completa, entornos de Oviedo y continuidad narrativa entre episodios. |

**Diferenciadores clave de carbajones:**

1. Personajes con identidad visual estable entre generaciones (cara, pelo, ropa, voz, gestos).
2. Escenarios reales de Oviedo reconocibles (Plaza de la Catedral, Campo San Francisco, Calle Gascona, etc.).
3. Movimiento real de cuerpo completo y movimientos de cámara, no solo rostros hablando.
4. Arquitectura independiente de proveedores de GPU (portable entre Vultr, RunPod, servidor propio, etc.).
5. Automatización de guiones narrativos a planos técnicos (dirección de escena IA).
6. Estilo cartoon homogéneo regido por una bíblia visual centralizada.

---

## 5. Barreras de entrada

| Barrera | Descripción | Mitigación |
|---------|-------------|------------|
| Coste de GPU | GPU de alta gama (RTX 4090/5090, L40S, A100) es cara para generación de vídeo y requiere VRAM suficiente. | Usar GPU bajo demanda, apagar instancias cuando no se usen, optimizar costes por corto, comparar proveedores y elegir el más económico compatible. |
| Complejidad técnica | Integrar múltiples modelos de IA (imagen, vídeo, audio, lip-sync) en una arquitectura modular es complejo. | Arquitectura con adaptadores de modelo; empezar con prototipo mínimo viable y escalar progresivamente. |
| Calidad inconsistente | Los modelos de IA generan resultados variables; personajes y escenarios pueden desviarse entre generaciones. | Control de calidad automático, regeneración inteligente, biblioteca de referencias validadas y bíblia visual. |
| Derechos de imagen y voz | Licencias de modelos, checkpoints, LoRA, voces y música pueden restringir el uso comercial. | Verificar licencias antes de usar comercialmente; usar modelos con licencia permisiva; registrar versiones y licencias de cada componente. |
| Consistencia de personajes | Mantener la identidad de un personaje en distintos planos, ángulos e iluminaciones es técnicamente difícil. | Fichas técnicas por personaje, referencias visuales validadas, LoRA o embeddings de identidad, detección de desviaciones visuales. |
| Dependencia de proveedores externos | API externas (Nano Banana, etc.) pueden cambiar precios o dejar de estar disponibles. | Capa de integración que permita cambiar de motor o proveedor sin modificar la aplicación principal; modelos locales como alternativa. |

---

## 6. RESTRICCIONES Y GUARDRAILS (verificables SÍ/NO)

| # | Restricción | Verificación | SÍ / NO |
|---|-------------|--------------|---------|
| R1 | Todo en `127.0.0.1` en el PoC. | Ningún servicio expuesto a internet. | [ ] |
| R2 | No exponer puertos a internet. | Solo túneles SSH para acceso externo. | [ ] |
| R3 | No hardcodear secretos. | Uso de `.env` con permisos `600`. | [ ] |
| R4 | No escribir código de producto. | Solo análisis de mercado y modelo de negocio. | [ ] |
| R5 | No inventar puertos/credenciales fuera de `/home/ubuntu/vps-config/`. | Todos los puertos y servicios listados en HOWTO-VPS-CONFIG.md. | [ ] |
| R6 | Proyecto micro: sin Taiga. | Gestión solo en `TODO.md`. | [ ] |
| R7 | Los precios estimados deben basarse en costes reales medidos. | No inventar precios sin base en costes de GPU y API. | [ ] |
| R8 | El modelo de negocio debe ser sostenible a 90 cortos mensuales. | Coste por corto medido y validado en prototipo. | [ ] |

---

## 7. PRÓXIMO SUBAGENTE RECOMENDADO

**Se recomienda lanzar el subagente de tendencias de otros sectores (Fase 8) como siguiente.**

Justificación: Con la inteligencia de mercado definida, el siguiente paso lógico es analizar tendencias de otros sectores que puedan aplicarse a la producción de cortos animados con IA. Esto valida la propuesta de servicio y ofrece perspectivas de innovación antes de cerrar la prospección con el análisis de gaps.

---

**Fin del documento. No se ha escrito código de producto.**
