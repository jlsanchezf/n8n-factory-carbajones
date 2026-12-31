# Cartoon Character Generator — Generación de Cortos Animados con IA

## Propósito

Plataforma propia para generar cortos animados mediante inteligencia artificial, ambientados en la ciudad real de Oviedo (Asturias). Cada corto tiene una duración aproximada de 90 segundos, con movimiento real de personajes (caminando, hablando, gesticulando, interactuando), voces sincronizadas y movimientos de cámara. La estética es homogénea, de tipo cartoon, tomando como referencia visual una imagen proporcionada por el usuario.

## Responsable

Jefe de Proyecto (JP) — Agente OpenCode. Cliente: usuario de consola.

## Recursos del VPS consumidos

- Google AI Studio API (cuota de generación de imágenes Nano Banana/Gemini Image) — para generación de imágenes de referencia
- Python SDK google-genai — instalado globalmente en el VPS
- n8n (puerto 127.0.0.1:5678) — para automatización de flujos de producción (webhooks, colas de generación)
- Taiga (puerto 127.0.0.1:4021/4022) — gestión de tareas y sprints de producción (opcional, según fase)
- Wiki.js (puerto 127.0.0.1:3000) — documentación y wiki del proyecto bajo `proyectos/carbajones/`
- Almacenamiento local en `/home/ubuntu/proyectos/carbajones/storage/` — personajes, generaciones, referencias

## Cómo acceder

Todos los servicios web están en `127.0.0.1`. Para acceder desde fuera, usar túnel SSH:

```bash
ssh -i /ruta/a/clave-privada \
  -L 5678:127.0.0.1:5678 \
  -L 4021:127.0.0.1:4021 \
  -L 4022:127.0.0.1:4022 \
  -L 3000:127.0.0.1:3000 \
  ubuntu@<IP-de-tu-VPS>
```

Luego abrir en el navegador local:
- n8n: `http://localhost:5678`
- Taiga: `http://localhost:4022`
- Wiki.js: `http://localhost:3000`

Los archivos del proyecto viven en `/home/ubuntu/proyectos/carbajones/`.

## Pendientes

- [ ] Fase 0: Preparación y fuente de verdad (README, CONSUMO-VPS, TODO) — COMPLETADO
- [ ] Fase 1: Mapa de preguntas abiertas — EN GENERACIÓN
- [ ] Fase 2: Gobernanza y escalabilidad — PENDIENTE
- [ ] Fase 3: Alcance de requisitos — PENDIENTE
- [ ] Fase 4: Contrato de API y modelo de datos — PENDIENTE
- [ ] Fase 5: Arquitectura de oficina / motor Open Source — PENDIENTE
- [x] Fase 6: Producto apificado y modelo de negocio — COMPLETADO
- [ ] Fase 7: Inteligencia de mercado — PENDIENTE
- [ ] Fase 8: Tendencias de otros sectores — PENDIENTE
- [x] Fase 9: Análisis de gaps, mejoras y bloqueos — COMPLETADO
- [ ] CICLO (a): Visión expertos (HLD, LLD, Análisis funcional, Análisis técnico) — PENDIENTE
- [ ] CICLO (b): Visión técnicos — PENDIENTE
- [ ] CICLO (c): Visión desarrollo — PENDIENTE
- [ ] CICLO (d): Visión arquitectura — PENDIENTE
- [ ] PROPUESTA-SOLUCIÓN compilada — PENDIENTE
- [ ] Criterio de parada y "adelante" del cliente — PENDIENTE

## Notas

- Proyecto micro / prospectivo. Sin Taiga como fuente de verdad durante la prospección. Gestión de tareas en `TODO.md` local.
- Todo en `127.0.0.1` durante el PoC. Nada expuesto a internet.
- No hardcodear secretos. Usar variables de entorno o ficheros `.env` con permisos `600`.
- Fichero de prospección maestro: `PROMPT_MAESTRO.md` en la raíz del proyecto.
- No instalar dependencias pesadas de generación de imágenes directamente en el VPS sin autorización.
- No descargar modelos de varios GB sin autorización del cliente.

---

*Este fichero es la documentación principal del proyecto `carbajones`. Generado durante la fase de prospección de requisitos.*