# 🎬 Paso 5: Montaje final y conclusiones del POC

## Objetivo

Montar las imágenes generadas en un vídeo de 30-60 segundos y documentar los resultados del POC de generación de imágenes con Google AI (Nano Banana / Gemini Image).

## Estructura de los 3 vídeos

| Video | Duración | Contenido | Descripción |
|-------|----------|-----------|-------------|
| Vídeo 1 | ~20 segundos | Lucas en diferentes situaciones cotidianas | Lucas caminando por la calle, tomando café, estudiando |
| Vídeo 2 | ~40 segundos | Lucas con amigos | Lucas y sus amigos en el parque, actividades grupales |
| Vídeo 3 | ~60 segundos | Lucas en diferentes escenarios | Lucas en la cafetería, biblioteca, parque, estudio |

## Estructura del montaje final

```
output/
├── video_corto_20s.mp4    (Lucas en situaciones cotidianas)
├── video_corto_40s.mp4    (Lucas con amigos en el parque)
└── video_corto_60s.mp4    (Lucas en diferentes escenarios de Oviedo)
```

## Pasos para el montaje final

1. **Seleccionar las mejores imágenes** generadas en el paso 3
2. **Organizar por escenas** según el storyboard definido
3. **Crear el montaje** usando ffmpeg u otro editor de vídeo
4. **Añadir música de fondo** (libre de derechos)
5. **Exportar en formato MP4** con resolución 1080p

## Ejemplo de script de montaje (opcional)

```bash
# Crear lista de imágenes para vídeo 1 (20 segundos ≈ 30 imágenes a 2 fps)
echo "output/lucas_01.jpg" > lista_imagenes.txt
echo "output/lucas_02.png" >> lista_imagenes.txt
# ... añadir más imágenes

# Crear vídeo con ffmpeg
ffmpeg -framerate 2 -i "output/lucas_%02d.png" -c:v libx264 -crf 23 -pix_fmt yuv420p output/video_corto_20s.mp4
```

## Evaluación de resultados

| Criterio | Estado | Observaciones |
|----------|--------|---------------|
| Identidad visual de Lucas | [ ] Pendiente | ¿Mantiene el pelo castaño, ojos azules, camiseta amarilla? |
| Calidad de generación | [ ] Pendiente | ¿Calidad suficiente para uso en producción? |
| Consistencia entre imágenes | [ ] Pendiente | ¿Mantiene coherencia entre diferentes escenas? |
| Calidad de vídeo | [ ] Pendiente | ¿Es fluido el movimiento entre imágenes? |

## 💰 Coste estimado del POC

| Concepto | Coste estimado |
|----------|----------------|
| API Google AI Studio (Nano Banana) | $10 - $30 |
| GPU en Vultr (si se usa localmente) | $50 - $100 |
| Almacenamiento en Vultr | $5 - $10 |
| **Total estimado** | **$150 - $310** |

## 📋 Siguientes pasos tras este POC

1. **Evaluar calidad** de las imágenes generadas
2. **Decidir si continuar** con el proyecto completo (90 cortos mensuales)
3. **Ajustar prompts** si es necesario para mejorar la identidad visual
4. **Planificar automatización** con n8n si el resultado es satisfactorio

---

**📋 Estado del POC: Listo para empezar**

El proyecto carbajones está listo para comenzar la generación de imágenes con Google AI (Nano Banana) desde el VPS.

🔗 [Volver al índice principal del POC](poc-1-carbajones)