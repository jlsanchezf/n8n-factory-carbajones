#!/bin/bash
# Script para subir todo a tu repo privado en GitHub
# Ejecuta: cd /home/ubuntu/proyectos/carbajones && bash scripts/subir_a_github.sh

set -e

echo "🚀 Subiendo a carbajones en GitHub..."

# Configurar remote
git remote set-url origin https://github.com/jlsanchezf/n8n-factory-google-collab.git

# Crear/actualizar rama
git checkout -B carbajones

# Añadir todos los archivos
git add -A

# Commit
git commit -m "Proyecto carbajones: Generación de imágenes con Google AI y NanoBanana

Proyecto para generar imágenes usando Google AI Studio y modelo NanoBanana.

Incluye:
- Script de generación de imágenes (generate_image.py)
- Archivo de configuración (.env.example, .env)
- Archivo de prompt (prompt.txt, prompt.txt.example)
- Documentación (README.md, TODO.md)
- Soporte para imágenes de referencia
- Soporte para prompt por parámetro con --append" 2>/dev/null || echo "Commit vacío"

# Push
git push origin carbajones --set-upstream

echo "✅ ¡Subida completa a GitHub!"
echo "🌐 Repo: https://github.com/jlsanchezf/n8n-factory-google-collab/tree/carbajones"
