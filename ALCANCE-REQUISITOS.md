# ALCANCE-REQUISITOS.md — Proyecto carbajones

## Propósito y alcance

Este fichero define el alcance de requisitos del proyecto de generación de cortos animados con IA. Establece qué se construye, qué no, perfiles de usuario, must-have, nice-to-have y riesgos.

**Proyecto:** carbajones (PoC, micro, prospectivo, sin Taiga)  
**Dominio:** D3 — Alcance de requisitos  
**Estado:** diseño únicamente / no se escribe código  
**Fecha:** 30 de diciembre de 2026  
**Responsable:** Jefe de Proyecto (JP) del proyecto  
**VPS base:** `/home/ubuntu/vps-config/` (única fuente de verdad de puertos, servicios y credenciales)

---

## 1. Perfiles de usuario

| Perfil | Rol | Necesidades principales |
|--------|-----|------------------------|
| Cliente | Usuario final / dueño del proyecto | Quiere generar cortos animados de 90 segundos, ambientados en Oviedo, con personajes recurrentes, sin escribir prompts técnicos. |
| Productor de IA | Operador de la plataforma | Configura personajes, escenarios, guiones, revisa planos generados, aprueba o rechaza, supervisa colas de generación. |
| Director de escena IA | Componente del sistema | Interpreta guiones narrativos y los convierte en instrucciones técnicas de producción (escenas, planos, cámaras, diálogos). |
| Administrador de infraestructura | Gestiona servidores GPU | Arranca y para instancias GPU, conecta almacenamiento persistente, monitoriza costes. |

---

## 2. Must-have (imprescindible desde el principio)

| ID | Requisito | Justificación |
|----|-----------|---------------|
| MH1 | Crear y gestionar personajes con ficha técnica (nombre, descripción física, ropa, estilo, imagen de referencia). | Esencial para mantener la identidad visual entre generaciones. |
| MH2 | Crear y gestionar escenarios de Oviedo con referencias visuales. | Esencial para la identidad del proyecto (ciudad real, no ficticia). |
| MH3 | Generar imágenes de personajes en diferentes posturas y expresiones manteniendo la identidad. | Esencial para la consistencia visual del corto. |
| MH4 | Generar vídeos animados de 4-8 segundos por plano con movimiento real de personajes. | Esencial para cumplir el objetivo de "movimiento real, no imágenes estáticas". |
| MH5 | Generar voces de personajes con identidad reconocible (TTS). | Esencial para diálogos y narración. |
| MH6 | Sincronizar audio con vídeo (sincronización labial aproximada). | Esencial para que el corto sea creíble. |
| MH7 | Dividir un corto en escenas y planos cortos (4-8 segundos cada uno). | Esencial porque no se puede generar 90 segundos de golpe con calidad. |
| MH8 | Montar planos en un corto final con audio sincronizado. | Esencial para entregar un producto usable. |
| MH9 | Almacenar prompts, personajes, escenarios, referencias y generaciones de forma independiente del proveedor de GPU. | Esencial para la filosofía de independencia de proveedores. |
| MH10 | API REST para gestionar personajes, escenas, generaciones y trabajos. | Esencial para automatización y futuro frontend. |

---

## 3. Nice-to-have (necesario a medio plazo)

| ID | Requisito | Justificación |
|----|-----------|---------------|
| NH1 | Entrenar LoRA por personaje para máxima consistencia visual. | Mejora la identidad pero no es crítico para el prototipo. |
| NH2 | Escenarios 3D simplificados o sistemas equivalentes para controlar posición, escala, profundidad, cámara. | Mejora la continuidad espacial pero es complejo de implementar inicialmente. |
| NH3 | Generación de música y ambientes automática (ACE-Step o similar). | Mejora la producción pero el audio básico (voces + efectos) es suficiente al inicio. |
| NH4 | Control de calidad automático con detección de defectos anatómicos y de identidad. | Mejora la eficiencia pero al inicio puede hacerse manualmente. |
| NH5 | Regeneración inteligente de planos fallidos sin repetir toda la escena. | Mejora la productividad pero al inicio se puede regenerar manualmente. |
| NH6 | Interfaz web (frontend React/TypeScript) para gestión visual. | Útil pero no crítico; la API REST y CLI son suficientes al inicio. |
| NH7 | Generación de 90 cortos mensuales a pleno rendimiento. | Objetivo a medio plazo, no para el prototipo inicial. |

---

## 4. No-scope (qué NO se construirá en esta fase)

| ID | Elemento excluido | Motivo |
|----|-------------------|--------|
| NS1 | Presentaciones de imágenes estáticas o cómics animados. | El objetivo es movimiento real, no presentaciones. |
| NS2 | Dependencia de un único proveedor de GPU (Vultr, RunPod, Modal). | Violaría el principio de independencia de proveedores. |
| NS3 | Acoplamiento directo de la aplicación a WanGP. | Debe haber una capa de integración intercambiable. |
| NS4 | Almacenar modelos o datos exclusivamente en la instancia GPU. | Debe haber almacenamiento persistente independiente. |
| NS5 | Generar un único secuenciado de 90 segundos sin dividir en planos. | No es viable con modelos de vídeo actuales. |
| NS6 | Frontend web complejo (React/TypeScript) en la fase inicial. | Complejidad prematura; la API REST y CLI son suficientes para el PoC. |
| NS7 | Autenticación de usuarios compleja con OAuth, SSO, etc. | Proyecto micro; autenticación simple o ausente en PoC. |

---

## 5. Riesgos técnicos identificados

| ID | Riesgo | Impacto | Probabilidad | Mitigación |
|----|--------|---------|--------------|------------|
| RT1 | Wan 2.2 no logra movimiento real convincente de personajes hablando y caminando. | Alto | Alta | Probar con clips cortos (4-8 segundos) en Colab gratuito antes de comprometerse. |
| RT2 | Nano Banana o SDXL no mantienen la identidad del personaje entre generaciones. | Alto | Alta | Usar múltiples imágenes de referencia (frente, perfil, cuerpo_entero) y IP-Adapter si está disponible. |
| RT3 | Sincronización labial inexistente o deficiente en modelos de código abierto. | Alto | Media | Usar herramientas de lip-sync (Wav2Lip, SadTalker) como capa adicional o aceptar sincronización aproximada. |
| RT4 | Coste de GPU cloud demasiado alto para 90 cortos mensuales. | Alto | Alta | Medir coste por corto en el prototipo; usar modelos locales cuando sea posible; apagar GPU cuando no se use. |
| R5 | Generar localizaciones de Oviedo reconocibles con IA es difícil. | Medio | Alta | Usar imágenes reales de referencia de Oviedo y estilizar con IA en lugar de generar desde cero. |
| R6 | Colas de generación se saturan con 90 cortos mensuales. | Medio | Media | Diseñar sistema de colas y priorización desde el inicio; procesar por lotes. |
| R7 | Licencias de modelos no permiten uso comercial. | Alto | Baja | Verificar licencias de SDXL, IP-Adapter, modelos de voz antes de usar comercialmente. |
| R8 | Memoria VRAM insuficiente en GPU T4 para SDXL o Wan 2.2. | Medio | Alta | Usar cuantificación, modelos más ligeros (SD 1.5 para pruebas), o GPU superior (A100/L40S). |

---

## 6. Suposiciones y restricciones

| ID | Suposición / Restricción | Detalle |
|----|-------------------------|---------|
| S1 | El usuario proporciona guiones narrativos detallados o descripciones de escenas. | El sistema no escribe guiones desde cero; los transforma en instrucciones técnicas. |
| S2 | La generación de imágenes de referencia se hace inicialmente con Nano Banana (API de Google AI Studio). | Es más rápido que entrenar modelos locales al inicio. |
| S3 | La generación de vídeo se hace inicialmente con Wan 2.2 en GPU alquilada o Colab. | Es el modelo más avanzado disponible para vídeo a partir de texto/imagen. |
| S4 | El VPS se usa como servidor de gestión, almacenamiento y gestor de peticiones, no como motor de generación de IA. | El VPS no tiene GPU; la generación se hace en cloud o Colab. |
| S5 | Los archivos pesados (modelos, vídeos, imágenes) no se almacenan en PostgreSQL. | Se guardan rutas y metadatos en BD; los archivos en sistema de archivos o S3. |

---

## 6. RESTRICCIONES Y GUARDRAILS (verificables SÍ/NO)

| # | Restricción | Verificación | SÍ / NO |
|---|-------------|--------------|---------|
| R1 | Todo en `127.0.0.1` en el PoC. | Ningún servicio expuesto a internet. | [ ] |
| R2 | No exponer puertos a internet. | Solo túneles SSH para acceso externo. | [ ] |
| R3 | No hardcodear secretos. | Uso de `.env` con permisos `600`. | [ ] |
| R4 | No escribir código de producto. | Solo documentación, contratos, esquemas, modelos de datos y arquitecturas. | [ ] |
| R5 | No inventar puertos/credenciales fuera de `/home/ubuntu/vps-config/`. | Todos los puertos y servicios listados en HOWTO-VPS-CONFIG.md. | [ ] |
| R6 | Proyecto micro: sin Taiga. | Gestión solo en `TODO.md`. | [ ] |
| R7 | No instalar dependencias pesadas de generación de imágenes en el VPS sin autorización. | Ningún modelo de varios GB descargado sin "adelante" del cliente. | [ ] |
| R8 | No descargar modelos de varios GB sin autorización del cliente. | Ninguna descarga de modelos >1GB sin aprobación escrita. | [ ] |

---

## 7. PRÓXIMO SUBAGENTE RECOMENDADO

**Se recomienda lanzar el subagente de contrato de API (Fase 4) como siguiente.**

Justificación: Con el alcance de requisitos definido (must-have, nice-to-have, no-scope, riesgos), el siguiente paso lógico es definir los contratos de API REST y el modelo de datos. Esto permite establecer cómo se gestionarán personajes, escenas, planos, trabajos de generación y recursos audiovisuales antes de diseñar la arquitectura completa.

---

**Fin del documento. No se ha escrito código.**