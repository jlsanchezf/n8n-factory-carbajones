# 🤔 Pose: `entrevista_piensa`

## Descripción
Mano en barbilla o cerca de la boca, expresión reflexiva, mirada ligeramente hacia arriba. Pensando antes de responder.

## Uso típico
- Personaje entrevistado considerando una pregunta compleja
- Momentos de pausa reflexiva en el diálogo
- Añade profundidad al personaje

## Prompt adicional

```
View: front-facing bust portrait, thinking pose
Expression: thoughtful, reflective, pensive
Gesture: hand on chin or near mouth, fingers touching chin
Looking: slightly upward and left (contemplating)
```

## Parámetros recomendados

| Parámetro | Valor |
|-----------|-------|
| IP-Adapter scale | 0.60 (usar frontal_neutral como referencia) |
| Pasos de inferencia | 30-40 |
| Guidance scale | 7.5 |
| Resolución | 1024×1024 |

## Notas
La mano cerca de la boca puede interferir con la visibilidad del rostro. Si es necesario, usar `img2img` con denoise ~0.40 para ajustar la posición de la mano sin perder la identidad facial.

---
