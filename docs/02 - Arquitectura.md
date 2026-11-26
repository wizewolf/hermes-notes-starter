# Arquitectura

> **Nota:** Este documento es un ejemplo basado en una implementación real. Algunos nombres de proyectos, personas, rutas y herramientas son específicos de ese caso. Adaptá los valores a tu propio contexto antes de usarlos.

Cómo está armado el perfil `notes` y por qué.

---

## Las tres capas

| Capa          | Mecanismo                    | Responde                                                   |
| ------------- | ---------------------------- | ---------------------------------------------------------- |
| **Identidad** | Hermes **profile** (`notes`) | ¿Con qué credenciales, memoria, modelo y sesiones trabajo? |
| **Rol**       | Agente / skills              | ¿Qué trabajo hago? (archivista, no programador)            |
| **Proyecto**  | `cwd` + `AGENTS.md`          | ¿Qué convenciones aplican?                                 |

El perfil `notes` existe separado de otros perfiles justamente para que la identidad no se mezcle: otro modelo, otras credenciales de Google, otra memoria, otras sesiones.

---

## Perfil `notes`

| Dato     | Valor (ejemplo)                                                                                                                                                         |
| -------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Home     | `/Users/tu_usuario/.hermes/profiles/notes` (macOS)<br>`/home/tu_usuario/.hermes/profiles/notes` (Linux)<br>`C:\Users\tu_usuario\.hermes\profiles\notes` (Windows)       |
| Modelo   | `tu_modelo_preferido` (ej: `anthropic/claude-sonnet-4`, `google/gemini-...`, `nvidia/nemotron-...`)                                                                     |
| Provider | tu proveedor (ej: `anthropic`, `nvidia`, `openrouter`, `google`)                                                                                                        |
| cwd      | `/Users/tu_usuario/Documents/Obsidian Vault` (macOS)<br>`/home/tu_usuario/Documents/Obsidian Vault` (Linux)<br>`C:\Users\tu_usuario\Documents\Obsidian Vault` (Windows) |

---

## Archivos del perfil

| Archivo                     | Qué es                                                                                                                               |
| --------------------------- | ------------------------------------------------------------------------------------------------------------------------------------ |
| `config.yaml`               | Modelo, fallback, cwd, base de datos, STT                                                                                            |
| `SOUL.md`                   | Identidad: archivista de notas. Se carga siempre.                                                                                    |
| `MEMORY.md`                 | Hechos durables del perfil (fuente de Drive, hallazgos del pipeline)                                                                 |
| `USER.md`                   | Preferencias del usuario                                                                                                             |
| `.env`                      | Copia del global + `OBSIDIAN_VAULT_PATH`. Permisos `600`                                                                             |
| `google_client_secret.json` | Cliente OAuth de escritorio de tu proyecto de Google Cloud                                                                           |
| `google_token.json`         | Token de acceso/refresh. Permisos `600`                                                                                              |
| `google_oauth_pending.json` | State + code_verifier del OAuth en curso                                                                                             |
| `config rules.md`           | Documentación. **Hermes NO lo carga**: los context files reales son `SOUL.md`, `HERMES.md`, `AGENTS.md`, `CLAUDE.md`, `.cursorrules` |

### Backup del material heredado

`~/.hermes/profiles/notes/backups/heredado-personal-YYYYMMDD/`

El perfil nació como clon literal de otro perfil. Se respaldaron `config rules.md`, `SOUL.md`, `MEMORY.md` y `USER.md` antes de reescribirlos.

---

## Credenciales de Google

Scopes autorizados (ejemplo):

```
gmail.readonly, gmail.send, gmail.modify, calendar, drive,
contacts.readonly, spreadsheets, documents
```

Verificación (ejemplo para macOS/Linux):

```bash
cd ~/.hermes/profiles/notes/skills/productivity/google-workspace
export HERMES_HOME=~/.hermes/profiles/notes
PYTHONPATH=~/.hermes/hermes-agent \
  ~/.hermes/hermes-agent/venv/bin/python scripts/setup.py --check-live
```

En Windows, usa las rutas equivalentes de tu carpeta de usuario.

Respuesta esperada: `LIVE_CHECK_OK: Real API call succeeded.`

---

## Skills instaladas

| Skill                           | Para qué                                                               |
| ------------------------------- | ---------------------------------------------------------------------- |
| `note-taking/meet-notes`        | El pipeline completo. Tiene los scripts `scan_drive.py` y `ledger.py`. |
| `productivity/google-workspace` | OAuth y llamadas a Drive/Docs. Tiene `setup.py` y `google_api.py`.     |

Verificado: el agente **carga `meet-notes` solo**, sin que se la nombren. Sabe que consulta el ledger primero, que escribe en `10 - Reuniones/<proyecto>/` y que no crea derivadas vacías.

---

## Por qué `HERMES_HOME` explícito

Los scripts de las skills resuelven el perfil **activo** si no se les pasa `HERMES_HOME`. Eso significa leer credenciales de Google del perfil equivocado y fallar de forma confusa.

Todo comando de script lleva:

```bash
export HERMES_HOME=~/.hermes/profiles/notes
export PYTHONPATH=~/.hermes/hermes-agent   # solo para setup.py
```

En Windows, usa las rutas equivalentes de tu carpeta de usuario.

`scan_drive.py` y `ledger.py` resuelven `PYTHONPATH` solos. `setup.py` no.

---

## Flujo de datos

```
Google Drive (carpeta "Google Meet")
        │
        │  scan_drive.py  →  recorre recursivo, devuelve JSON
        ▼
   filtro + dedupe
        │
        │  ledger.py check <file_id>:<modifiedTime>
        ▼
  descarga (export a text/plain)  →  90 - Transcripts/
        │
        │  el agente lee y clasifica
        ▼
  10 - Reuniones/<proyecto>/  (+ derivadas)
        │
        │  ledger.py mark
        ▼
  _sistema/procesados.json
```

El ledger es la memoria del pipeline: **la única cosa que evita reprocesar**. Vive en el vault, no en el perfil, porque describe el estado del vault.

---

## El vault

Ver `04 - Taxonomia del vault.md` para la estructura y el contrato completo. Acá solo el resumen:

```
Obsidian Vault/
  AGENTS.md          ← el contrato que el agente lee
  00 - Inbox/  10 - Reuniones/  20 - Daily/  30 - Personas/  40 - Proyectos/
  50 - Prompts/  60 - Ideas/  70 - Decisiones/  80 - Aprendizajes/  90 - Transcripts/
  _sistema/          ← plantillas, ledger
```

El `AGENTS.md` del vault se carga porque `terminal.cwd` apunta ahí, no porque se lance desde esa carpeta.
