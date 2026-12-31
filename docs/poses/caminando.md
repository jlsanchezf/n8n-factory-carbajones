# 🚶 Pose: `caminando`

## Descripción
En medio de un paso, una pierna adelante, brazos en movimiento natural. Cuerpo en movimiento.

## Uso típico
- Escenas de calle de Oviedo (Calle Uría, Calle Mon, Campo San Francisco)
- Tránsito del personaje entre escenarios
- Movimiento real en video (image-to-video con Wan 2.2)

## Prompt adicional

```
View: full-body standing pose, walking mid-step
Expression: neutral or slight smile, focused forward
Pose: walking, one leg forward, arms swinging naturally
Background: Oviedo street scene (optional, transparent background preferred)
```

## Parámetros recomendados

| Parámetro | Valor |
|-----------|-------|
| IP-Adapter scale | 0.60 (usar frontal_neutral como referencia) |
| Pasos de inferencia | 30-45 |
| Guidance scale | 7.5 |
| Resolución | 832×1216 (vertical, mejor para cuerpo entero) |

## Notas
Este es el mejor tipo de imagen para usar como primer frame en generación de video con Wan 2.2 I2V, ya que ya tiene movimiento implícito.

---
