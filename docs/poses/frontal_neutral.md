# 🎯 Pose: `frontal_neutral`

## Descripción
Mirando al frente, expresión neutral, cuerpo al frente. Es la **vista de referencia principal** de cada personaje.

## Uso típico
- Retrato base del personaje
- Referencia maestra para IP-Adapter (otras vistas se generan a partir de esta)
- Imagen de perfil del personaje en la biblia visual

## Prompt adicional (se inyecta en el bloque Face & Hair)

```
View: front-facing bust portrait
Expression: neutral, calm, relaxed facial features
```

## Parámetros recomendados

| Parámetro | Valor |
|-----------|-------|
| IP-Adapter scale | 0.0 (primera imagen, sin referencia previa) |
| Pasos de inferencia | 30-35 |
| Guidance scale | 7.5 |
| Resolución | 1024×1024 |

## Notas
Esta vista es el **ancla de identidad**. Todas las demás vistas del mismo personaje deben usar esta imagen como referencia IP-Adapter para mantener la consistencia del rostro.

---
