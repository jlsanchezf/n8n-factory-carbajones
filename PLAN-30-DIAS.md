# 📅 PLAN DE 30 DÍAS — Proyecto carbajones (Generación de Imágenes con IA)

## Objetivo
Probar la viabilidad de generar imágenes de personajes cartoon (Lucas y otros) usando IA en 30 días, con un presupuesto de $250 en créditos de VPS/GPU cloud.

## Estrategia
- **Semana 1:** Instalación, pruebas de modelo de imagen, primera imagen generada
- **Semana 2:** Generación de múltiples imágenes, pruebas de consistencia de personaje
- **Semana 3:** Generación de vídeo (SDXL + IP-Adapter o Nano Banana), primer corto de prueba
- **Semana 4:** Documentar resultados, decidir si continúa o se ajusta

---

## 📅 Semana 1: Día 1-7 — Configuración y primera imagen

### Día 1: Configuración del entorno
- [ ] Crear cuenta en Vultr (usar crédito de $250)
- [ ] Desplegar instancia GPU (RTX 4090 o A100)
- [ ] Instalar Python, Python venv, pip
- [ ] Instalar dependencias: diffusers, transformers, accelerate, pillow
- [ ] Probar conexión a la instancia

### Día 2: Primera imagen con SDXL
- [ ] Descargar modelo SDXL 1.0 (base + refiner)
- [ ] Generar primera imagen de prueba ("Un gato robot futurista")
- [ ] Verificar tiempo de generación y consumo de GPU
- [ ] Guardar imagen en /storage/characters/lucas/reference.png

### Día 3: Variaciones del mismo personaje
- [ ] Generar 5 variaciones del mismo personaje con mismo prompt pero diferente semilla
- [ ] Evaluar consistencia visual
- [ ] Documentar cuántas imágenes son útiles vs descartadas

### Día 4: Optimización de prompts
- [ ] Probar diferentes prompts para el mismo personaje
- [ ] Documentar qué palabras clave funcionan mejor
- [ ] Crear plantilla de prompt para Lucas

### Día 5: Generación de imágenes de referencia
- [ ] Generar imagen frontal, perfil y cuerpo entero de Lucas
- [ ] Guardar en storage/characters/lucas/reference.png
- [ ] Verificar que se mantienen características clave (pelo castaño, ojos azules, camiseta amarilla)

### Día 6: Prueba de IP-Adapter o similar (si está disponible)
- [ ] Probar generación con imagen de referencia
- [ ] Evaluar si mantiene mejor la identidad que solo prompt

### Día 7: Revisión de la semana
- [ ] Revisar todas las imágenes generadas
- [ ] Calcular coste total de la semana
- [ ] Decidir si continuar con el mismo enfoque o ajustar

---

## 📅 Semana 2: Día 8-14 — Generación de múltiples personajes y escenas

### Día 8-9: Segundo personaje
- [ ] Crear segundo personaje (ej. "Marta", amiga de Lucas)
- [ ] Generar imágenes de referencia (frente, perfil, cuerpo)
- [ ] Verificar que mantiene identidad

### Día 10-11: Escenarios de Oviedo
- [ ] Generar imagen de la Catedral de Oviedo
- [ ] Generar imagen de la Calle Uría
- [ ] Generar imagen de la Plaza del Fontán
- [ ] Verificar que son reconocibles

### Día 11-12: Personaje + Escenario
- [ ] Generar Lucas en la Catedral de Oviedo
- [ ] Generar Lucas en la Calle Uría
- [ ] Verificar que el personaje se integra bien en el escenario

### Día 13-14: Revisión de semana 2
- [ ] Revisar todas las imágenes generadas
- [ ] Calcular coste acumulado
- [ ] Decidir si seguir con este enfoque o ajustar

---

## 📅 Semana 3: Día 15-21 — Generación de vídeo y primera imagen secuencial

### Día 15-16: Generación de vídeo simple
- [ ] Probar generación de vídeo corto (2-3 segundos) con SD Video o similar
- [ ] Verificar calidad y movimiento
- [ ] Si no hay GPU suficiente, usar nano-banana o similar

### Día 17-18: Historia corta de 3 escenas
- [ ] Escena 1: Lucas despierta en su habitación
- [ ] Escena 2: Lucas desayuna en la cocina
- [ ] Escena 3: Lucas sale de casa caminando por la calle
- [ ] Generar cada escena como imagen o vídeo corto

### Día 19-20: Montaje del primer corto
- [ ] Unir las 3 imágenes/vídeos en un video de 6-9 segundos
- [ ] Añadir música de fondo (libre de derechos)
- [ ] Exportar en formato MP4

### Día 21: Revisión de semana 3
- [ ] Ver el corto completo
- [ ] Evaluar calidad visual y narrativa
- [ ] Calcular coste total acumulado

---

## 📅 Semana 4: Día 22-30 — Optimización y decisión

### Día 22-24: Optimización de costes
- [ ] Analizar cuánto cuesta cada imagen generada
- [ ] Calcular cuántas imágenes se pueden generar con el presupuesto restante
- [ ] Optimizar prompts para reducir generación de imágenes descartadas

### Día 25-27: Prueba completa de un corto de 90 segundos (versión corta de prueba)
- [ ] Generar 5-6 escenas de 5-10 segundos cada una
- [ ] Ensamblar en un video de 30-45 segundos (prueba de concepto)
- [ ] Añadir voces (si hay presupuesto) o música de fondo libre de derechos

### Día 28-29: Revisión final y decisión
- [ ] Ver el corto completo
- [ ] Evaluar si la calidad es aceptable para el objetivo
- [ ] Calcular coste total del proyecto en estos 30 días
- [ ] Decidir si continuar, ajustar o abandonar

### Día 30: Informe final
- [ ] Documentar resultados (cuántas imágenes generadas, cuántas útiles, cuánto costó)
- [ ] Documentar lecciones aprendidas
- [ ] Decidir si seguir con el proyecto o buscar alternativa

---

## 💰 Presupuesto estimado (30 días)

| Concepto | Coste estimado (USD) |
|----------|---------------------|
| GPU GPU (Vultr RTX 4090 o A100) 30 días | $150 - $250 |
| API de Google AI Studio (Nano Banana) | $0 - $50 (depende de uso) |
| Almacenamiento de imágenes | $5 - $10 |
| **Total estimado** | **$150 - $310** |

> ⚠️ **Advertencia:** El presupuesto de $250 puede ser insuficiente si se usa mucho GPU cloud. Se recomienda usar modelos locales cuando sea posible y API de Google solo para pruebas específicas.

---

## 📋 Tareas pendientes (para implementar inmediatamente)

1. [ ] Crear cuenta en Vultr y desplegar instancia GPU
2. [ ] Instalar Python y dependencias (diffusers, transformers, accelerate, pillow)
3. [ ] Descargar modelo SDXL 1.0
4. [ ] Generar primera imagen de Lucas
5. [ ] Documentar resultados y costes

---

## 📊 Métricas de éxito

- [ ] Al menos 5 imágenes de Lucas que mantengan identidad visual
- [ ] Al menos 3 escenas de Oviedo reconocibles
- [ ] Al menos 1 corto de 30-45 segundos generado
- Coste total < $250
- Tiempo total de generación < 40 horas

---

**Estado:** Listo para empezar. El primer paso es crear cuenta en Vultr y desplegar la primera instancia GPU.