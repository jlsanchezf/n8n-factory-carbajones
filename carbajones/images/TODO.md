# TODO - Generación de Imágenes con Google AI

## Tareas pendientes

### Configuración inicial
- [x] Crear script Python para generación de imágenes
- [x] Configurar lectura de API key desde .env
- [x] Configurar lectura de prompt desde prompt.txt
- [x] Soporte para imágenes de referencia
- [x] Crear archivos de ejemplo (.env.example, prompt.txt.example)
- [x] Documentación en README.md

### Pruebas
- [ ] Probar generación básica con prompt simple
- [ ] Probar generación con modelo gratuito (gemini-2.5-flash-image)
- [ ] Probar generación con Nano Banana 2 (gemini-3.1-flash-image)
- [ ] Probar edición con imagen de referencia
- [ ] Verificar guardado de imágenes en output/

### Siguientes pasos
- [ ] Crear workflow de n8n para automatización
- [ ] Documentar en Wiki.js
- [ ] Crear tarea en Taiga (si es micro-proyecto, se desiste de Taiga)

## Comentarios
- El script está listo para usar. Necesitas:
  1. API key de Google AI Studio
  2. Prompt escrito en el archivo prompt.txt