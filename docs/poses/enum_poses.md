# 🎭 Enum de Poses — Carbajones

Este documento define el **enum de poses válidas** para los personajes del proyecto carbajones. Cada valor del enum tiene un archivo `.md` asociado en este mismo directorio que explica exactamente qué implica en el prompt de generación de imagen.

## Valores del Enum

| Valor | Descripción | Uso típico |
|-------|-------------|------------|
| `frontal_neutral` | Mirando al frente, expresión neutral, cuerpo al frente | Retrato base, referencia principal |
| `perfil_izquierda` | Perfil izquierdo puro, cara girada 90° a la izquierda | Vistas laterales, perfil para animación |
| `perfil_derecha` | Perfil derecho puro, cara girada 90° a la derecha | Vistas laterales opuestas |
| `entrevista_escucha` | Escuchando atentamente, cabeza ligeramente inclinada hacia el interlocutor | Escenas de entrevista, personaje entrevistado |
| `entrevista_habla` | Hablando, gesticulando levemente con la mano derecha | Escenas de entrevista, personaje hablando |
| `entrevista_piensa` | Mano en barbilla o cerca de la boca, expresión reflexiva, mirada ligeramente hacia arriba | Personaje pensando antes de responder |
| `entrevista_asiente` | Cabeza ligeramente inclinada hacia adelante, expresión de asentimiento | Confirmación, acuerdo en entrevista |
| `entrevista_sonrisa` | Sonrisa amable, ojos ligeramente entrecerrados, expresión acogedora | Saludo, momento positivo en entrevista |
| `sentado_relax` | Sentado, postura relajada, manos en regazo o sobre los muslos | Escenas en cafetería, banco, sala de espera |
| `de_pie_brazos_cruzados` | De pie, brazos cruzados sobre el pecho, expresión segura | Actitud cerrada, autoridad, seguridad |
| `caminando` | En medio de un paso, una pierna adelante, brazos en movimiento natural | Escenas de calle, tránsito por Oviedo |
| `manos_en_bolsillos` | De pie, manos dentro de los bolsillos del pantalón, postura casual | Escenas informales, calle, rato libre |

## Cómo usar

### En el CSV / JSON de personajes
Cada personaje tiene el campo `pose_default` que indica su pose por defecto:

```csv
id,nombre,...,pose_default,...
P001,Lucas,...,frontal_neutral,...
P002,Elena,...,entrevista_escucha,...
```

### En el script de generación
```bash
bash scripts/generate_character.sh P001 --pose entrevista_escucha
bash scripts/generate_character.sh P002 --pose perfil_izquierda
```

Si no se especifica `--pose`, se usa el `pose_default` del JSON del personaje.

## Archivos asociados

Cada valor del enum tiene su propio archivo `.md` en este directorio:

```
docs/poses/
├── enum_poses.md              ← Este archivo (catálogo)
├── frontal_neutral.md
├── perfil_izquierda.md
├── perfil_derecha.md
├── entrevista_escucha.md
├── entrevista_habla.md
├── entrevista_piensa.md
├── entrevista_asiente.md
├── entrevista_sonrisa.md
├── sentado_relax.md
├── de_pie_brazos_cruzados.md
├── caminando.md
└── manos_en_bolsillos.md
```

---

**Fecha:** 31 de diciembre de 2026  
**Versión:** 1.0
