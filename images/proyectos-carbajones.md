# Carbajones — Generación de Imágenes con IA

## Propósito

Script local para generar imágenes usando el SDK de Google GenAI (modelos NanoBanana/Gemini Image). Permite generar imágenes desde prompts de texto o editar imágenes existentes.

## Recursos del VPS consumidos

- Google AI Studio API (cuota de generación de imágenes)
- Python SDK google-genai (instalado globalmente)

## Cómo acceder

Los archivos están en `/home/ubuntu/proyectos/carbajones/images/`

### Primer uso:

1. Obtener API key en https://aistudio.google.com/app/apikey
2. Editar `images/.env` con tu API key
3. Editar `images/prompt.txt` con tu prompt
4. Ejecutar: `python3 images/generate_image.py`

## Pendientes

- [ ] Probar generación con imágenes de referencia
- [ ] Documentar flujo completo de uso
- [ ] Crear workflow de n8n para automatización

## Notas

- El script lee la API key del archivo .env
- El prompt se lee de prompt.txt
- Las imágenes se guardan en `images/output/`
- Soporte para edición con imágenes de referencia