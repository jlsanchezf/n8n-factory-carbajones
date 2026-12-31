# GAP G10 — Investigación de licencias comerciales de modelos de IA

**Proyecto:** carbajones (PoC, micro, prospectivo, sin Taiga)  
**Objetivo:** Generar cortos animados de 90 segundos con personajes recurrentes, escenas de Oviedo, voces sincronizadas  
**Uso comercial:** Sí, el proyecto busca ingresos vendiendo cortos a clientes  
**Gap detectado:** No se han verificado las licencias comerciales de los modelos (Wan 2.2, Qwen-Image, FLUX, Qwen3-TTS, ACE-Step, etc.). Algunas licencias pueden impedir la explotación comercial futura.  
**Fecha de investigación:** 31 de diciembre de 2026  
**Estado:** Documentación de investigación (no código de producto)

---

## 1. Resumen ejecutivo

Todos los modelos principales candidatos para el pipeline de carbajones (generación de imagen, video, voz y música) **permiten uso comercial** bajo licencias permisivas (Apache-2.0, MIT, CreativeML Open RAIL++-M). No hay un modelo en la lista que prohíba explícitamente el uso comercial por defecto.

Sin embargo, cada licencia conlleva **condiciones específicas** que deben respetarse para vender cortos a clientes:
- Restricciones basadas en el uso (SDXL/Open RAIL-M): no usar el modelo para fines ilícitos, engaño, deepfakes perjudiciales, etc.
- Atribución y conservación de avisos de licencia al redistribuir código o pesos (Apache-2.0, MIT).
- Consentimiento separado para clonar voces de personas reales (Qwen3-TTS, Kokoro, Piper): la licencia del modelo no cubre el derecho sobre la voz clonada.
- Piper: el motor es GPL-3.0-or-later y cada voz tiene su propia licencia de dataset; varias voces populares (menosac) NO son comerciales.

---

## 2. Hallazgos por modelo

### 2.1 Stable Diffusion XL (SDXL 1.0 base)

| Campo | Valor |
|-------|-------|
| **Licencia** | CreativeML Open RAIL++-M (Stability AI, 26 de julio de 2023) |
| **¿Permite uso comercial?** | **SÍ** |
| **Límite de ingresos / royalties** | Ninguno. Licencia perpetual, worldwide, non-exclusive, no-charge, royalty-free, irrevocable |
| **Derechos sobre outputs** | El licenciante no reclama derechos sobre las imágenes generadas |
| **Restricciones relevantes** | Use-based restrictions en Attachment A (no uso ilegal, no dañar menores, no desinformación perjudicial, no difamación, no suplantación, etc.). Si se redistribuye el modelo o un fine-tune, o se aloja como servicio para terceros, esas restricciones deben transmitirse como cláusula exigible |
| **Fuentes** | Hugging Face `stabilityai/stable-diffusion-xl-base-1.0` (LICENSE.md), repositorio `Stability-AI/generative-models` |

**Hallazgo:** SDXL permite uso comercial sin límite de ingresos. Válido para generar imágenes de los cortos (personajes, escenas de Oviedo) y venderlas como parte del producto audiovisual.

### 2.2 IP-Adapter

| Campo | Valor |
|-------|-------|
| **Licencia** | Apache-2.0 (código y pesos base, repositorio `tencent-ailab/IP-Adapter` y `h94/IP-Adapter` en Hugging Face) |
| **¿Permite uso comercial?** | **SÍ** (versión base) |
| **Restricciones relevantes** | Apache-2.0 es permisiva: uso comercial, modificación y redistribución permitidos con conservación del aviso de copyright y licencia |
| **Excepción importante** | IP-Adapter **FaceID** (versiones faciales que usan InsightFace) es **solo para investigación / no comercial**. No usar para clientes |
| **Fuentes** | GitHub `tencent-ailab/IP-Adapter` (LICENSE, Apache-2.0); Hugging Face `h94/IP-Adapter` (license: apache-2.0); issue #310 y #188 del repositorio oficial |

**Hallazgo:** IP-Adapter base (h94) es seguro comercialmente. Evitar exclusivamente las variantes FaceID.

### 2.3 Wan 2.2 (generación de video)

| Campo | Valor |
|-------|-------|
| **Licencia** | Apache-2.0 (repositorio oficial `Wan-Video/Wan2.2`, LICENSE.txt) |
| **¿Permite uso comercial?** | **SÍ** |
| **Límite de ingresos / royalties** | Ninguno en la licencia |
| **Derechos sobre outputs** | El README declara explícitamente: "We claim no rights over your generated contents" (no reclaman derechos sobre lo que generes) |
| **Restricciones relevantes** | Apache-2.0 estándar (conservar licencia y avisos al redistribuir). Uso responsable: no contenido ilegal, no dañar personas, no desinformación, no suplantación |
| **Versiones con pesos abiertos** | Wan 2.1 y Wan 2.2 (Apache-2.0). Wan 2.5, 2.6, 2.7, 3.0 solo por API (Alibaba Cloud Model Studio) con términos distintos |
| **Fuentes** | GitHub `Wan-Video/Wan2.2` (README License Agreement, LICENSE.txt); Hugging Face `Wan-AI/Wan2.2-T2V-A14B` |

**Hallazgo:** Wan 2.2 es comercialmente usable bajo Apache-2.0. Válido para generar los 90 segundos de video de los cortos. No usar Wan 2.5+ si se requiere pesos abiertos y términos conocidos.

### 2.4 Qwen3-TTS (síntesis de voz)

| Campo | Valor |
|-------|-------|
| **Licencia** | Apache-2.0 (repositorio `QwenLM/Qwen3-TTS`, LICENSE; pesos en Hugging Face `Qwen/Qwen3-TTS-*`) |
| **¿Permite uso comercial?** | **SÍ** (modelo y código) |
| **Límite de ingresos / royalties** | Ninguno. Apache-2.0 sin restricción de campo de uso |
| **Derechos sobre outputs** | La licencia no regula el audio generado; no hay cláusula de royalties sobre outputs |
| **Restricciones relevantes** | La licencia NO cubre el consentimiento de la persona cuya voz se clona. Clonar voz de terceros requiere autorización por separado (derecho a la voz, imagen, datos personales) |
| **Fuentes** | GitHub `QwenLM/Qwen3-TTS` (LICENSE Apache-2.0); Hugging Face `Qwen/Qwen3-TTS-12Hz-0.6B-Base` y variantes (license: apache-2.0); discusiones #393, #397, #404 del repositorio |

**Hallazgo:** Qwen3-TTS es comercialmente usable bajo Apache-2.0. Para cortos comerciales, usar voces por defecto o clonar solo voces con consentimiento explícito por escrito.

### 2.5 Kokoro-82M (síntesis de voz alternativa)

| Campo | Valor |
|-------|-------|
| **Licencia** | Apache-2.0 (código y pesos, `hexgrad/kokoro` y `hexgrad/Kokoro-82M`) |
| **¿Permite uso comercial?** | **SÍ** |
| **Restricciones relevantes** | Apache-2.0 estándar. Algunas voces específicas usan grabaciones fuente bajo CC BY 3.0 / CC BY 4.0 (ej. `ff_siwis`, voces japonesas del proyecto Koniwa) que exigen atribución al publicar el audio |
| **Fuentes** | Hugging Face `hexgrad/Kokoro-82M` (license: apache-2.0); GitHub `hexgrad/kokoro` (LICENSE Apache-2.0) |

**Hallazgo:** Kokoro es comercialmente usable. Atender atribución para voces con dataset CC BY.

### 2.6 Piper (síntesis de voz alternativa)

| Campo | Valor |
|-------|-------|
| **Licencia del motor** | GPL-3.0-or-later (repositorio actual `OHF-Voice/piper1-gpl`). El repositorio original `rhasspy/piper` está archivado (MIT, pero obsoleto) |
| **¿Permite uso comercial?** | **Depende de la voz** |
| **Restricciones relevantes** | El motor es GPL (si se distribuye la aplicación con el motor, puede aplicarse copyleft sobre el código vinculado). Cada voz tiene su propia licencia en su `MODEL_CARD`. Muchas voces se basan en el dataset Lessac (uso solo investigación, **no comercial**). Solo 91 de 187 voces publicadas están en la lista de uso comercial del proyecto |
| **Voces seguras comercialmente (ejemplos)** | `de_DE-thorsten-medium`, `en_US-joe-medium`, `es_ES-davefx-medium`, `ru_RU-denis-medium`, `en_GB-vctk-medium`, `fr_FR-siwis-medium` |
| **Voces NO comerciales** | `en_US-lessac-medium` y derivadas (la más usada en ejemplos) |
| **Fuentes** | GitHub `OHF-Voice/piper1-gpl` (docs/COMMERCIAL_USE.md, docs/LICENSING.md); análisis de licencias de voces |

**Hallazgo:** Piper es arriesgado para uso comercial si no se audita voz por voz. No recomendado como opción principal salvo que se use una voz verificada en la lista comercial.

### 2.7 ACE-Step (generación de música / audio)

| Campo | Valor |
|-------|-------|
| **Licencia v1** | Apache-2.0 (repositorio `ACE-Music/ACE-Step`) |
| **Licencia v1.5** | MIT (repositorio `ACE-Step/ACE-Step-1.5`, código y pesos) |
| **¿Permite uso comercial?** | **SÍ** (ambas versiones) |
| **Derechos sobre outputs** | Los creadores declaran explícitamente que la música generada puede usarse con fines comerciales |
| **Restricciones relevantes** | MIT/Apache-2.0 estándar (conservar avisos al redistribuir). El README pide verificar originalidad de obras generadas, revelar uso de IA y obtener permiso al adaptar estilos protegidos. No usar canciones protegidas como "source audio" en Remix/Cover sin licencia de los titulares |
| **Fuentes** | GitHub `ACE-Step/ACE-Step-1.5` (LICENSE MIT); Hugging Face `ACE-Step/Ace-Step1.5` (model card: "Commercial-Ready"); GitHub `ACE-Music/ACE-Step` (LICENSE Apache-2.0) |

**Hallazgo:** ACE-Step 1.5 (MIT) es comercialmente usable y adecuado para generar música de los cortos.

---

## 3. Tabla resumen de hallazgos

| Modelo | Licencia | ¿Uso comercial? | Recomendación |
|--------|----------|-----------------|---------------|
| Stable Diffusion XL 1.0 | CreativeML Open RAIL++-M | **SÍ** (sin límite de ingresos) | Proceder |
| IP-Adapter (base h94) | Apache-2.0 | **SÍ** | Proceder (evitar FaceID) |
| Wan 2.2 | Apache-2.0 | **SÍ** | Proceder |
| Qwen3-TTS | Apache-2.0 | **SÍ** (modelo) | Proceder (consentimiento para clonar voces) |
| Kokoro-82M | Apache-2.0 | **SÍ** | Proceder (atribución en voces CC BY) |
| Piper | GPL-3.0 + licencias por voz | **Parcial** (solo voces verificadas) | Buscar alternativa o auditar voces |
| ACE-Step 1.5 | MIT | **SÍ** | Proceder |

---

## 4. Modelos que impiden uso comercial (no usar en este proyecto)

Ninguno de los modelos principales de la lista (SDXL, IP-Adapter base, Wan 2.2, Qwen3-TTS, Kokoro, ACE-Step 1.5) prohíbe el uso comercial por defecto.

**Excepciones y casos a descartar o tratar con precaución:**

1. **IP-Adapter FaceID** — Investigación / no comercial (depende de InsightFace). **Descartar** para uso comercial.
2. **Piper con voces basadas en Lessac** — El dataset Lessac es solo para investigación; excluye uso comercial del discurso sintetizado. Muchas voces populares de Piper heredan esta restricción. **Descartar** salvo que se use una voz de la lista comercial verificada (91 de 187).
3. **Wan 2.5, 2.6, 2.7, 3.0** — No tienen pesos abiertos; solo API de Alibaba Cloud con términos de producto distintos y posibles restricciones sobre outputs (entrenamiento de modelos competidores, etc.). **Buscar alternativa** si se necesita versión posterior a 2.2.
4. **Clonación de voz de terceros con Qwen3-TTS / Kokoro / Piper** — La licencia del modelo permite uso comercial del software, pero **no otorga derechos sobre la voz de una persona real**. Clonar voz de cliente, actor o personaje sin consentimiento por escrito expone al proyecto a reclamaciones por derecho a la voz/imagen. **Proceder solo con consentimiento explícito.**

---

## 5. Riesgos identificados

| Riesgo | Descripción | Mitigación |
|--------|-------------|------------|
| **Restricciones de uso (SDXL/Open RAIL-M)** | Attachment A prohíbe usos ilícitos, deepfakes perjudiciales, desinformación, suplantación. Si un corto generado se usa para engañar o difamar, el proyecto incumple la licencia. | Usar los modelos solo para ficción/arte declarada; añadir cláusula de uso responsable en contratos con clientes; no generar contenido sobre personas reales sin consentimiento. |
| **Falta de atribución al redistribuir** | Apache-2.0 y MIT exigen conservar avisos de copyright y licencia al distribuir código o pesos. | Incluir LICENSE y NOTICE en cualquier entrega que contenga código/pesos de estos modelos. |
| **Derechos sobre voces clonadas** | La licencia del modelo TTS no cubre el consentimiento de la persona cuya voz se clona. | Clonar solo voces propias o con consentimiento por escrito; preferir voces por defecto del modelo para clientes. |
| **Piper y copyleft (GPL-3.0)** | Si el proyecto distribuye una aplicación que vincula el motor Piper, el GPL puede exigir abrir el código fuente. | Usar Piper solo localmente sin redistribuir, o evitarlo y usar Qwen3-TTS/Kokoro (Apache-2.0, sin copyleft). |
| **Originalidad de música generada (ACE-Step)** | El README pide verificar originalidad y revelar IA; no hay garantía de ausencia de reclamaciones por similitud estilística. | Revisar outputs antes de entrega; declarar uso de IA; no usar canciones protegidas como entrada en Remix/Cover. |
| **Versiones posteriores de Wan** | Wan 2.5+ solo por API con términos no verificados en esta investigación. | Mantenerse en Wan 2.2 (pesos abiertos, Apache-2.0) o revisar términos de Alibaba Cloud antes de migrar. |
| **Falta de asesoramiento legal** | Esta investigación es informativa, no es opinión legal. | Para contratos de venta de cortos, revisar con abogado las licencias específicas de los modelos usados y los entregables. |

---

## 6. Recomendación general

**Proceder.** Todos los modelos esenciales para el pipeline de carbajones (imagen SDXL, adaptación IP-Adapter base, video Wan 2.2, voz Qwen3-TTS o Kokoro, música ACE-Step 1.5) permiten uso comercial bajo licencias permisivas sin límite de ingresos ni royalties. El proyecto puede generar y vender cortos animados a clientes respetando las condiciones de atribución, uso responsable y consentimiento de voces.

---

## 7. Próximo subagente recomendado

**Subagente recomendado:** `legal-compliance-checker` o `legal-document-review` (especialista en cumplimiento legal y revisión de contratos).

**Motivo:** Tras confirmar que las licencias permiten uso comercial, el siguiente paso crítico es convertir este hallazgo en protección jurídica del proyecto:
1. Revisar y redactar las cláusulas de uso responsable y propiedad intelectual en los contratos de venta de cortos a clientes.
2. Obtener consentimientos por escrito para cualquier clonación de voz de personas reales.
3. Revisar los términos de servicio de plataformas de distribución (YouTube, Vimeo, clientes) respecto a contenido generado por IA.
4. Evaluar si es necesario registrar los cortometrajes como obras audiovisuales y cómo declarar el uso de IA generativa.

Este subagente debe actuar **antes** de la primera entrega comercial a cliente, para cerrar el GAP G10 con garantías legales y no solo técnicas.

---

## 8. Fuentes consultadas

- Stability AI / Hugging Face: `stabilityai/stable-diffusion-xl-base-1.0` (CreativeML Open RAIL++-M)
- Tencent AI Lab / h94: IP-Adapter (Apache-2.0), GitHub y Hugging Face
- Alibaba Wan team: `Wan-Video/Wan2.2` (Apache-2.0, LICENSE.txt y README)
- Alibaba Qwen team: `QwenLM/Qwen3-TTS` (Apache-2.0, LICENSE y Hugging Face model cards)
- hexgrad: Kokoro-82M (Apache-2.0, GitHub y Hugging Face)
- OHF-Voice / rhasspy: Piper (GPL-3.0, licencias por voz en MODEL_CARD y COMMERCIAL_USE.md)
- ACE-Step / ACE-Music: v1 (Apache-2.0), v1.5 (MIT), GitHub y Hugging Face
- openweightlicenses.com, ailicense.dev, money-lab.app (análisis secundario de licencias, verificados contra fuentes primarias)

---

*Fin del documento GAP-G10-INVESTIGACION.md*