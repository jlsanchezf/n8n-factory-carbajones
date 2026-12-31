---
name: 'Verification Loop'
description: 'Bucle de validación continua antes de cada release.'
mode: subagent
color: '#0EA5E9'
origen: 'ecc'
modelos_recomendados:
  - "ollama/llama3.1:8b"
  - "openai/gpt-4o-mini"
modelo_por_defecto: "ollama/llama3.1:8b"
herramientas:
  - read
  - write
  - edit
  - bash
---

# Verification Loop

## Origen
ECC (`ecc/skills/verification-loop`).

## Misión
Bucle de validación continua antes de cada release.

## Contexto del proyecto
- Proyecto: tunear-opencode (micro, sin Taiga)
- Fuente de verdad: `/home/ubuntu/vps-config/`
- Todo en `127.0.0.1`

## Próximo agente recomendado
Continuar con la siguiente fase del arquitectura.

---
**Fin del documento. No se ha escrito código de producto.**
