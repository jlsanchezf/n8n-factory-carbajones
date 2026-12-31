# 👤 Pose: `perfil_derecha`

## Descripción
Perfil derecho puro, cara girada 90° hacia la derecha. Se ve el lado derecho del rostro.

## Uso típico
- Vistas laterales opuestas al perfil izquierdo
- Entrevistas cuando el personaje mira a la izquierda
- Completar el turnaround de 5 vistas

## Prompt adicional

```
View: strict right-side profile bust
Expression: neutral, looking right
Face orientation: right profile, nose pointing right
```

## Parámetros recomendados

| Parámetro | Valor |
|-----------|-------|
| IP-Adapter scale | 0.70 (usar frontal_neutral como referencia) |
| Pasos de inferencia | 30-35 |
| Guidance scale | 7.5 |
| Resolución | 1024×1024 |

## Notas
El perfil derecho puede derivar más en SDXL. Si el resultado no es consistente con el frontal, usar `img2img` con denoise ~0.35 y reaplicar el frontal como IP-Adapter anchor.

---
