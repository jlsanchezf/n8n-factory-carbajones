# 👤 Pose: `perfil_izquierda`

## Descripción
Perfil izquierdo puro, cara girada 90° hacia la izquierda. Se ve el lado izquierdo del rostro.

## Uso típico
- Vistas laterales para animación 2D (giro de cabeza)
- Perfil para entrevistas cuando el personaje mira a la derecha
- Construcción del volumen del rostro

## Prompt adicional

```
View: strict left-side profile bust
Expression: neutral, looking left
Face orientation: left profile, nose pointing left
```

## Parámetros recomendados

| Parámetro | Valor |
|-----------|-------|
| IP-Adapter scale | 0.75 (usar frontal_neutral como referencia) |
| Pasos de inferencia | 30-35 |
| Guidance scale | 7.5 |
| Resolución | 1024×1024 |

## Notas
El perfil izquierdo suele ser más estable en SDXL que el derecho. Usar siempre la imagen `frontal_neutral` como referencia IP-Adapter para mantener la identidad del rostro.

---
