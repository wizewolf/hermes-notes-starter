# Hermes Notes — Perfil Archivista de Reuniones

Perfil de Hermes que convierte transcripciones de Google Meet en notas de Obsidian con participantes explícitos, notas derivadas (temas, decisiones, tareas, próximos pasos, blockers) y links consultables.

Cada usuario elige su propio proveedor de modelos (NVIDIA, Anthropic, OpenRouter, Gemini, OpenAI, Codex, etc.) y su propio gateway de mensajería (Discord, Telegram, WhatsApp o ninguno).

---

## Estructura del repositorio

| Carpeta / Archivo | Qué contiene |
|---|---|
| `setup-notes-profile.sh` | Script interactivo que crea el perfil `notes` en tu directorio de Hermes |
| `config.yaml` | Template de configuración del perfil (modelo vacío, tú eliges) |
| `.env.example` | Placeholders de claves y variables de entorno |
| `SOUL.md` | Identidad y reglas duras del perfil (cargado por Hermes) |
| `USER.md` | Template de preferencias del usuario |
| `config rules.md` | Documentación operativa (no lo carga Hermes) |
| `memories/MEMORY.md` | Hechos estables del entorno (cargado por Hermes) |
| `vault-template/` | Estructura vacía del vault de Obsidian con `AGENTS.md` |
| `docs/` | Documentación completa (8 archivos `.md`) |

---

## Requisitos previos

- [Hermes](https://github.com/opencode-ai/hermes) instalado y funcional
- Una carpeta de Google Drive con notas de Gemini Meet (o las transcripciones que quieras procesar)
- Un vault de Obsidian (o usar el `vault-template/` incluido)
- Una cuenta de proveedor de modelos con su API key (tú eliges cuál)

---

## Instalación rápida

```bash
# 1. Clonar o descomprimir este repositorio
cd hermes-note-install

# 2. Ejecutar el script de setup
./setup-notes-profile.sh
```

El script te preguntará:

1. **Directorio base de Hermes** (por defecto `~/.hermes`).
2. **Gateway de mensajería** que quieras activar:
   - `1) Ninguno` — solo usás `hermes -p notes chat` desde terminal.
   - `2) Discord` — necesitás `DISCORD_BOT_TOKEN` y `DISCORD_HOME_CHANNEL`.
   - `3) Telegram` — necesitás `TELEGRAM_BOT_TOKEN`.
   - `4) WhatsApp` — usás `hermes whatsapp` para emparejar.
3. **Proveedor de modelos** (opcional en este paso, se configura después).

Luego:

```bash
# 3. Editar .env con tus claves
nano ~/.hermes/profiles/notes/.env

# 4. Configurar tu modelo (ejemplo con Anthropic)
hermes -p notes model

# 5. Probar el perfil
hermes -p notes chat

# 6. Si activaste Discord/Telegram, iniciar el gateway
hermes -p notes gateway setup
hermes -p notes gateway start
```

---

## Configurar el modelo de LLM

Este template **no impone ningún proveedor**. En `config.yaml` la sección `model:` viene vacía para que la completes:

```yaml
model:
  default: anthropic/claude-sonnet-4   # o el que prefieras
  provider: anthropic
  base_url: https://api.anthropic.com
  api_mode: chat_completions
```

O configúralo interactivamente:

```bash
hermes -p notes model
```

También podés usar `hermes config set` para ajustar otros parámetros.

---

## Uso diario

Desde terminal:

```bash
hermes -p notes chat -z "Procesá la meet de ayer"
hermes -p notes chat -z "Dame el resumen del equipo esta semana"
hermes -p notes chat -z "Pasame la idea que tuve para este proyecto"
```

Desde Discord (si activaste el gateway):

```
@Pepper procesá la meet de ayer
```

Desde Telegram (si activaste el gateway):

```
/procesá la meet de ayer
```

El perfil carga automáticamente la skill `meet-notes`, que escanea tu carpeta de Drive, consulta el ledger de procesados (`_sistema/procesados.json`) para no reescribir notas existentes, y escribe en el vault siguiendo las convenciones de `AGENTS.md`.

---

## Documentación incluida

Todos los archivos en `docs/`:

| Archivo | Qué explica |
|---|---|
| `README.md` | Este archivo |
| `01 - Instrucciones.md` | Cómo usar el perfil, comandos y frases para copiar |
| `02 - Arquitectura.md` | Cómo está armado el perfil, modelo, credenciales, rutas |
| `03 - Pipeline.md` | Las 6 etapas de `meet-notes`, fuentes, deduplicación |
| `04 - Taxonomia del vault.md` | Carpetas, frontmatter, ideas, personas, links, consultas |
| `05 - Errores y soluciones.md` | Síntoma → causa → solución, OAuth, modelos, trampas |
| `06 - Registro.md` | Bitácora de decisiones y descartes |
| `07 - Pendientes.md` | Bloqueantes, decisiones abiertas, mejoras futuras |

---

## Solución de problemas rápidos

| Síntoma | Qué hacer |
|---|---|
| `No puedo leer Google Drive` | Verificar que `google_token.json` exista en el perfil y ejecutar `setup.py --check-live` |
| El bot de Discord no responde | Mencionarlo: `@Pepper hola`. Verificar `Message Content Intent` en Developer Portal |
| Mensajes denegados en Discord | Agregar `DISCORD_ALLOW_ALL_USERS=true` en `.env` |
| Modelo no responde | Verificar API key en `.env` y proveedor en `config.yaml` |
| Links rotos en el vault | Ejecutar el chequeo de integridad de `05 - Errores y soluciones.md` |

---

## Licencia

Creado por Matías Parra con licencia MIT. Úsalo, modifícalo y distribúyelo libremente.