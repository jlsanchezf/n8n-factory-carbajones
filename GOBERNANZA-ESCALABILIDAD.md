# GOBERNANZA-ESCALABILIDAD.md — Proyecto carbajones

Este fichero define los guardrails, criterios de parada y reglas de gobernanza del proyecto de generación de cortos animados con IA. Establece los límites dentro de los cuales se puede operar antes de escribir código.

**Proyecto:** carbajones (PoC, micro, prospectivo, sin Taiga)  
**Dominio:** D2 — Gobernanza y escalabilidad  
**Estado:** diseño únicamente / no se escribe código  
**Fecha:** 30 de diciembre de 2026  
**Responsable:** Jefe de Proyecto (JP) del proyecto  
**VPS base:** `/home/ubuntu/vps-config/` (única fuente de verdad de puertos, servicios y credenciales)

---

## 1. Principios de gobernanza

| Principio | Descripción |
|-----------|-------------|
| Independencia de proveedores | La aplicación, los datos, los prompts, los modelos y los activos deben mantenerse independientes del proveedor de infraestructura (Vultr, RunPod, Modal u otro). Los proveedores externos son únicamente infraestructura de ejecución. |
| Modularidad | Arquitectura separada en aplicación principal, motor de IA, adaptadores de modelos e infraestructura. Cada módulo con responsabilidades claras y acoplamiento mínimo. |
| Portabilidad | Todo el sistema debe poder trasladarse a otro proveedor GPU o servidor propio sin reconstruir el proyecto, conservando configuraciones, modelos, referencias, prompts e historial. |
| Propiedad de activos | Los prompts, personajes, escenarios, referencias visuales, fichas de personajes, voces, guiones, configuraciones de generación, flujos de trabajo, historial de producción y recursos audiovisuales generados permanecen siempre en nuestro sistema. |
| No escribir código hasta validar | Los subagentes entregan diseños, contratos, esquemas, modelos de datos y arquitecturas. No se escribe código de producto hasta que el criterio de parada de la fase esté cumplido. |
| TODO.md como fuente de verdad | Cada conclusión se traduce en tareas con checkboxes (`[ ]` / `[x]`). Nada queda en el aire ni sin responsable asignado. |
| Todo en localhost | Durante la prospección y el PoC, todo corre en `127.0.0.1`, acceso por túnel SSH. Ningún servicio expuesto a internet. |
| Sin secretos hardcodeados | Cero contraseñas, tokens o claves en código. Usar variables de entorno o ficheros `.env` con permisos `600`. |
| Control de costes | Medir coste por imagen, por plano y por corto. Optimizar sin sacrificar el nivel de calidad mínimo. |
| No confundir imagen con vídeo | El objetivo es producir movimiento real (personajes caminando, hablando, gesticulando), no presentaciones de imágenes estáticas ni cómics animados. |

---

## 2. Criterios de parada por fase

| Fase | Criterio de parada | ¿Quién autoriza el avance? |
|------|-------------------|---------------------------|
| Fase 0 | README.md, CONSUMO-VPS.md y TODO.md creados y actualizados | JP |
| Fase 1 | MAPA-PREGUNTAS-ABIERTAS.md con dominios y preguntas ordenadas | JP |
| Fase 2 | GOBERNANZA-ESCALABILIDAD.md con guardrails y criterios de parada definidos | JP |
| Fase 3 | ALCANCE-REQUISITOS.md con perfiles de usuario, must-have, nice-to-have y riesgos | Cliente |
| Fase 4 | CONTRATO-API.md con endpoints, esquemas, versionado y seguridad | Equipo de arquitectura |
| Fase 5 | ARQUITECTURA-DOMINIOX-GESTION-OFICINA.md con motor, integración y tablas | Equipo de arquitectura |
| Fase 6 | PRODUCTO-DOMINIOX-APIFICADO.md con precios, despliegue y marca blanca | Cliente |
| Fase 7 | INTELIGENCIA-DOMINIOX-MERCADO.md con indicadores y módulos vendibles | Cliente |
| Fase 8 | TENDENCIAS-DOMINIO1-OTROS-SECTORES.md con patrones UX y validación de propuesta de valor | Cliente |
| Fase 9 | ANALISIS-GAPS-EQUIPO.md con organización del equipo y corresponsabilidad | JP |
| Ciclo (a) | HLD, LLD, análisis funcional y análisis técnico validados | Equipos especializados |
| Ciclo (b) | Todos los roles expertos conformes con la propuesta | JP |
| Ciclo (c) | Equipo de desarrollo conforme con los documentos de diseño | Equipo de desarrollo |
| Ciclo (d) | OK de arquitectura, seguridad, QA y legal | Equipos correspondientes |
| Criterio final | PROPUESTA-SOLUCIÓN.md compilada y presentada al cliente | Cliente da "adelante" |

---

## 3. Límites de presupuesto y recursos

| Recurso | Límite inicial | Notas |
|---------|---------------|-------|
| Presupuesto GPU mensual | 200 € (estimado) | Para pruebas en Vultr/RunPod durante Fase 1 y PoC |
| Cuota API Google AI Studio | Según plan gratuito | Para generación de imágenes de referencia (Nano Banana) |

> [!IMPORTANT] Definir cuántas imágenes por mes se pueden generar con la cuota gratuita y cuándo se paga.


> [!IMPORTANT] Definir cuántas imágenes por mes se pueden generar con la cuota gratuita y cuándo se paga.


> [!IMPORTANT] Definir cuántas imágenes por mes se pueden generar con la cuota gratuita y cuándo se paga.

| Cuota GPU Google Colab | Gratuita con limitaciones | Para pruebas de Wan 2.2 |
| Almacenamiento persistente | 100 GB | Para modelos, referencias, proyectos y activos |
| Tiempo de generación por corto | < 4 horas | Objetivo de producción medio |
| Porcentaje de regeneración aceptable | < 30% | Planos que necesitan regeneración por defectos de calidad |

---

## 4. Reglas de funcionamiento

### 4.1 Un subagente a la vez
Nunca lanzar varios subagentes dependientes en paralelo. Lanzar uno, esperar su resultado, y decidir el siguiente.

### 4.2 Diálogo multidireccional
Si el subagente B detecta algo que ajusta o invalida lo del subagente A, se vuelve a llamar a A con la nueva información para que refine su entrega.

### 4.3 Contexto acumulativo
Cada subagente recibe explícitamente el resumen de lo concluido hasta el momento (no solo su propia instrucción).

### 4.4 Rol claro por subagente
Cada subagente tiene un rol definido (negocio, técnico, legal, UX, producto, etc.) para no superponer responsabilidades.

### 4.5 Corresponsabilidad transversal
Cuando alguien (A) solicita o sugiere algo, el Jefe de Proyecto decide **quién** evalúa ese impacto y se lo reenvía. Ese rol evalúa y responde. Luego el JP deriva a los ejecutores concretos. Cada derivación se traduce en una tarea con checkbox en el `TODO.md`, asignada a un responsable concreto.

### 4.6 Sin código hasta validar
Los subagentes entregan diseños, contratos, esquemas, modelos de datos y arquitecturas. No se escribe código de producto hasta que el criterio de parada esté cumplido.

---

## 5. RESTRICCIONES Y GUARDRAILS (verificables SÍ/NO)

| # | Restricción | Verificación | SÍ / NO |
|---|-------------|--------------|---------|
| G1 | Todo en `127.0.0.1` en el PoC. | Ningún servicio expuesto a internet. | [ ] |
| G2 | No exponer puertos a internet. | Solo túneles SSH para acceso externo. | [ ] |
| G3 | No hardcodear secretos. | Uso de `.env` con permisos `600`. | [ ] |
| G4 | No escribir código de producto. | Solo documentación, contratos, esquemas, modelos de datos y arquitecturas. | [ ] |
| G5 | No inventar puertos/credenciales fuera de `/home/ubuntu/vps-config/`. | Todos los puertos y servicios listados en HOWTO-VPS-CONFIG.md. | [ ] |
| G6 | Proyecto micro: sin Taiga. | Gestión solo en `TODO.md`. | [ ] |
| G7 | Modelo más económico que haga match. | Instalador aplica M3 por defecto (cuando se use). | [ ] |
| G8 | Cada entregable tiene plantilla obligatoria. | Título, proyecto, dominio, estado, fecha, responsable, VPS base. | [ ] |
| G9 | Cada recomendación se traduce en tareas con checkboxes en `TODO.md`. | `TODO.md` actualizado tras cada entregable. | [ ] |
| G10 | No instalar dependencias pesadas de generación de imágenes en el VPS sin autorización. | Ningún modelo de varios GB descargado sin "adelante" del cliente. | [ ] |

---

## 6. PRÓXIMO SUBAGENTE RECOMENDADO

**Se recomienda lanzar el subagente de alcance de requisitos (Fase 3) como siguiente.**

Justificación: Con la gobernanza y escalabilidad definidas, el siguiente paso lógico es definir el alcance de requisitos: perfiles de usuario, must-have, nice-to-have y riesgos. Esto permite saber qué se construye y qué no, antes de definir contratos de API y arquitectura.

---

**Fin del documento. No se ha escrito código.**
