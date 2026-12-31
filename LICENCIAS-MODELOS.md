# LICENCIAS-MODELOS.md — Proyecto carbajones

## Propósito y alcance

Este fichero documenta las licencias de todos los modelos de IA utilizados o considerados en el proyecto carbajones, y verifica si permiten uso comercial.

**Proyecto:** carbajones (PoC, micro, prospectivo, sin Taiga)  
**Dominio:** D10 — Licencias de modelos de IA  
**Estado:** diseño únicamente / no se escribe código  
**Fecha:** 30 de diciembre de 2026  
**Responsable:** Jefe de Proyecto (JP) del proyecto  
**VPS base:** `/home/ubuntu/vps-config/` (única fuente de verdad de puertos, servicios y credenciales)

---

## 1. Tabla de licencias de modelos

| Modelo | Licencia | Uso comercial permitido | Restricciones notables | Veredicto |
|--------|----------|-------------------------|------------------------|-----------|
| Stable Diffusion XL 1.0 | CreativeML Open RAIL-M | **Sí** | No deepfakes, no desinformación, no suplantación de identidad (Admisión A) | ✅ APROBADO |
| IP-Adapter (base h94) | Apache-2.0 | **Sí** | Atribución requerida | ✅ APROBADO |
| IP-Adapter FaceID | No especificado / restrictiva | **NO** | No apto para uso comercial | ❌ RECHAZADO |
| Wan 2.2 | Apache-2.0 | **Sí** | Atribución requerida | ✅ APROBADO |
| Qwen3-TTS | Apache-2.0 | **Sí** | Atribución requerida | ✅ APROBADO |
| Kokoro-82M | Apache-2.0 | **Sí** | Atribución requerida, voces CC BY | ✅ APROBADO |
| Piper | GPL-3.0 + licencias por voz | **Parcial** | GPL-3.0 es viral (copyleft fuerte), voces pueden tener licencias propias | ⚠️ REVISAR |
| ACE-Step 1.5 | MIT | **Sí** | Atribución requerida | ✅ APROBADO |
| Wav2Lip | No especificada claramente | **⚠️ Dudosa** | Verificar licencia antes de uso comercial | ⚠️ REVISAR |
| SadTalker | No especificada claramente | **⚠️ Dudosa** | Verificar licencia antes de uso comercial | ⚠️ REVISAR |
| MuseTalk | MIT | **Sí** | Atribución requerida | ✅ APROBADO |
| Nano Banana / Gemini Image (Google AI Studio) | Términos de servicio de Google | **Sí** (según ToS de Google) | Sujeto a términos de servicio de Google AI Studio | ✅ APROBADO (con ToS) |

---

## 2. Requisitos de atribución y cumplimiento

| Modelo | Atribución requerida | Aviso de licencia requerido | Otras obligaciones |
|--------|---------------------|---------------------------|-------------------|
| SDXL | Sí | Sí, incluir NOTICE y LICENSE | No deepfakes, no desinformación, no suplantación |
| IP-Adapter | Sí | Sí, incluir NOTICE y LICENSE | Ninguna adicional |
| Wan 2.2 | Sí | Sí, incluir NOTICE y LICENSE | Ninguna adicional |
| Qwen3-TTS | Sí | Sí, incluir NOTICE y LICENSE | Ninguna adicional |
| Kokoro-82M | Sí | Sí, incluir NOTICE y LICENSE | Voces bajo licencia CC BY |
| Piper | Sí | Sí, incluir NOTICE y LICENSE | Voces con licencias propias diversas |
| ACE-Step | Sí | Sí, incluir NOTICE y LICENSE | Ninguna adicional |
| MuseTalk | Sí | Sí, incluir NOTICE y LICENSE | Ninguna adicional |
| Nano Banana / Gemini Image | Según ToS de Google | Según ToS de Google | Según Términos de Servicio de Google AI Studio |

---

## 3. Reglas de uso comercial

| Regla | Descripción |
|-------|-------------|
| **Consentimiento para clonar voces** | La licencia del modelo TTS no cubre derechos sobre la voz. Si se clona la voz de una persona real, se necesita consentimiento por escrito de esa persona. |
| **Prohibición de deepfakes** | SDXL (RAIL-M) prohíbe explícitamente deepfakes, desinformación y suplantación de identidad. Aplicar a todos los modelos de imagen y vídeo. |
| **Atribución obligatoria** | Todos los modelos con licencia Apache-2.0, MIT o CreativeML requieren incluir NOTICE y LICENSE en la distribución del software. |
| **No sublicencia implícita** | Ninguna de las licencias revisadas otorga derechos de patente implícitos más allá de lo explícitamente declarado. |

---

## 4. Reglas de uso prohibido

| Prohibición | Fundamento | Aplicación en carbajones |
|-------------|------------|--------------------------|
| Deepfakes de personas reales | SDXL RAIL-M, ethical use policies | No generar imágenes o vídeos de personas reales sin consentimiento |
| Desinformación | SDXL RAIL-M | No generar contenido que pueda ser confundido con noticias reales |
| Suplantación de identidad | SDXL RAIL-M, leyes de muchos países | No generar imágenes o vídeos que se hagan pasar por personas reales sin consentimiento |
| Contenido violento o sexual explícito | Políticas de la mayoría de modelos de IA | No generar contenido que viole las políticas de uso de los modelos |

---

## 5. Recomendación

**PROCEDER con condiciones:**

1. Usar modelos con licencia Apache-2.0, MIT o CreativeML Open RAIL-M (permiten uso comercial con atribución).
2. Evitar IP-Adapter FaceID (licencia no clara para uso comercial).
3. Evitar Piper GPL-3.0 si se quiere evitar copyleft viral, o verificar licencias de voces individuales.
4. Incluir NOTICE y LICENSE de todos los modelos usados en la documentación del proyecto.
5. Obtener consentimiento por escrito para clonar voces de personas reales.
6. No generar deepfakes, desinformación o suplantación de identidad.
7. Mantener registro de versiones y licencias de todos los componentes de IA usados.

---

**Fin del documento. No se ha escrito código de producto.**