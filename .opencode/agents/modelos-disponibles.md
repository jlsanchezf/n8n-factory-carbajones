# modelos-disponibles.md — Proyecto n8n-factory-agentes

**Proyecto:** n8n-factory-agentes (submódulo de n8n-factory)  
**Estado:** listo para uso  
**Fecha:** 30 de diciembre de 2026  
**Responsable:** Jefe de Proyecto (JP)

---

## 1. Propósito

Lista de modelos disponibles en el entorno OpenCode, con su coste estimado. El instalador global usa esta lista para hacer match con los `modelos_recomendados` de cada agente y seleccionar el **más económico que haga match**.

---

## 2. Modelos disponibles

| ID | Coste | Etiqueta | Contexto típico | Notas |
|----|-------|----------|-----------------|-------|
| `ollama/llama3.1:8b` | bajo | local-gratis | 128k | Modelo local vía Ollama en `127.0.0.1`. Coste cero. |
| `openai/gpt-4o-mini` | medio-bajo | cloud-barato | 128k | Modelo cloud ligero, económico. |
| `anthropic/claude-sonnet-4` | alto | cloud-caro | 200k | Modelo potente, para tareas complejas. |
| `ollama/qwen2.5:7b` | bajo | local-gratis | 32k | Alternativa local ligera. |

---

## 3. Reglas de selección

1. Leer `modelos_recomendados` del fichero `.md` origen del agente.
2. Filtrar solo los IDs presentes en esta lista.
3. De los que hacen match, elegir el de **coste más bajo**.
4. Escribir ese ID en `modelo_por_defecto` del fichero `.md` destino.

---

## 4. Próximo paso

Crear el `instalador-global.sh` que lea este fichero y cada `.md` de `agentes/origen/`, haga el match y escriba los `.md` destino en `~/.opencode/agents/`.

---
**Fin del documento. No se ha escrito código de producto.**
