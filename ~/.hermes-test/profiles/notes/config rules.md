# Perfil Hermes "notes" — documento operativo

> **Este archivo NO lo carga Hermes.** No es un context file. Se mantiene como documentación para humanos.
> Lo que Hermes sí carga, en este orden: `SOUL.md` (identidad, siempre), `AGENTS.md` del cwd (el vault), `MEMORY.md` / `USER.md` (memoria), y las skills cuando se invocan.

## Qué es este perfil

Archivista de notas. Convierte transcripciones de Google Meet y dailies en notas de Obsidian con participantes explícitos, derivadas accionables y links consultables. No escribe código, no toca repos, no commitea.

## Dónde vive cada cosa

| Qué | Dónde |
|---|---|
| Identidad y reglas duras | `SOUL.md` (perfil) |
| Convenciones de notas | `AGENTS.md` del vault (cargado por cwd) |
| Procedimiento del pipeline | skill `meet-notes` (se carga al invocar) |
| Hechos estables del entorno | `memories/MEMORY.md` |
| Preferencias del usuario | `USER.md` |
| Credenciales y rutas | `.env` del perfil (chmod 600) |

## Reglas que sí aplican

1. `.env` y `config.yaml` no se comparten ni se commitean. Credenciales en `.env`, settings vía `hermes config set`.
2. `OBSIDIAN_VAULT_PATH` vive en `.env`, nunca hardcodeado en la skill.
3. Las notas se escriben una sola vez: el ledger `_sistema/procesados.json` es la fuente de verdad de idempotencia.
4. Ninguna nota de reunión o daily se publica sin `participantes`.
5. El vault no se pushea a ningún remoto.

## Modelo

Cada usuario elige su propio proveedor y modelo en `config.yaml` (sección `model:`) o mediante `hermes model`.
Ejemplos de proveedores posibles: NVIDIA, Anthropic, OpenRouter, Gemini, OpenAI, Codex, etc.

## Pendientes conocidos

- Extracción de PDF no disponible (falta `poppler`) → si las transcripciones llegan como PDF, no se pueden leer todavía.
- Canal de entrada (Telegram o Discord) sin definir hasta que el usuario lo configure.
