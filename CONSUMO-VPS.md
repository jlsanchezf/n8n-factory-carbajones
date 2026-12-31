# CONSUMO-VPS.md — Proyecto carbajones

## Índice rápido de consumo de recursos del VPS

Este fichero resume los recursos del VPS que consume el proyecto de generación de cortos animados con IA desde el proyecto `carbajones`.

## Proyecto

- Nombre: carbajones
- Carpeta local: `/home/ubuntu/proyectos/carbajones/`
- Ruta en Wiki.js: `proyectos/carbajones/`
- Tipo: micro / prospectivo (PoC)
- Fase actual: prospección de requisitos (sin código de producto)

## Servicios del VPS consumidos

| Servicio | Puerto | Uso en carbajones | Consumo estimado |
|----------|--------|-------------------|------------------|
| n8n | 127.0.0.1:5678 | Automatización de flujos de producción (webhooks, colas de generación, notificaciones) | Reservado; compartido con otros proyectos |
| Taiga | 127.0.0.1:4021/4022 | Gestión de tareas y sprints de producción (opcional, post-prospección) | Reservado; compartido |
| Wiki.js | 127.0.0.1:3000 | Documentación del proyecto bajo `proyectos/carbajones/` | Compartido; despreciable aislado |
| Roundcube | 127.0.0.1:8200 | No utilizado en esta fase | — |
| Servidor de correo | 25/465/587/143/993 | No utilizado en esta fase | — |
| PostgreSQL Taiga | 127.0.0.1:4020 | No utilizado en esta fase | — |
| PostgreSQL Wiki.js | 127.0.0.1:5434 | No utilizado en esta fase | — |
| SSH | 22 | Acceso remoto y túneles | Mínimo |

## Recursos locales del proyecto

| Recurso | Ruta | Consumo estimado |
|---------|------|------------------|
| Código y documentación | `/home/ubuntu/proyectos/carbajones/` | < 100 MB |
| Imágenes de referencia de personajes | `/home/ubuntu/proyectos/carbajones/storage/characters/` | < 50 MB (pendiente de poblar) |
| Imágenes generadas | `/home/ubuntu/proyectos/carbajones/storage/generations/` | < 1 GB (pendiente de poblar) |
| Entornos virtuales Python | `/home/ubuntu/proyectos/carbajones/venv/` | < 500 MB (opcional) |
| Modelos de IA | No instalados en el VPS | 0 MB (generación externa vía API o Colab) |

## Restricciones de consumo

- No instalar dependencias pesadas de generación de imágenes (Stable Diffusion, SDXL, etc.) directamente en el VPS sin autorización.
- No descargar modelos de varios GB sin autorización del cliente.
- La generación de imágenes se realiza vía API externa (Google AI Studio / Nano Banana) o en Google Colab (GPU gratuita), no en el VPS local.
- El VPS se usa como servidor principal de gestión, almacenamiento y gestor de peticiones, no como motor de generación de IA.

## Pendientes de consumo

- [ ] Definir cuota de API de Google AI Studio para Nano Banana
- [ ] Definir cuota de GPU de Google Colab para pruebas de generación de vídeo (Wan 2.2)
- [ ] Definir almacenamiento persistente para modelos y activos (Vultr u otro proveedor GPU)

---

*Índice rápido de consumo de recursos del VPS desde el proyecto carbajones. Generado durante la fase de prospección de requisitos.*