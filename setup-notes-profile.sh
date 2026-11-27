#!/bin/bash
# =============================================================================
# setup-notes-profile.sh
# Crea el perfil Hermes "notes" (archivista de reuniones) para un nuevo usuario.
# Pregunta por gateway y claves; no guarda secretos en el script.
# =============================================================================

set -e

echo "=============================================="
echo "  Setup del perfil Hermes 'notes' (archivista)"
echo "=============================================="
echo

# -----------------------------------------------------------------------------
# 1. Directorio base de Hermes
# -----------------------------------------------------------------------------
DEFAULT_HERMES_HOME="$HOME/.hermes"

# Si HERMES_HOME ya está exportada, úsala directamente sin preguntar
if [ -n "${HERMES_HOME:-}" ]; then
  echo "Usando HERMES_HOME desde el entorno: $HERMES_HOME"
else
  # Solo preguntar si hay TTY interactivo; si no, usar el default
  if [ -t 0 ]; then
    read -p "Directorio base de Hermes [$DEFAULT_HERMES_HOME]: " HERMES_HOME_INPUT
    HERMES_HOME="${HERMES_HOME_INPUT:-$DEFAULT_HERMES_HOME}"
  else
    HERMES_HOME="$DEFAULT_HERMES_HOME"
    echo "Sin TTY interactivo. Usando default: $HERMES_HOME"
  fi
fi

PROFILE_DIR="$HERMES_HOME/profiles/notes"

if [ -d "$PROFILE_DIR" ]; then
  echo "⚠️  Ya existe $PROFILE_DIR."
  if [ -t 0 ]; then
    read -p "¿Sobrescribir? (y/N): " confirm
    [[ "$confirm" == "y" ]] || exit 1
  else
    echo "Sin TTY interactivo. No se sobrescribirá automáticamente."
    exit 1
  fi
fi

# -----------------------------------------------------------------------------
# 2. Copiar plantillas del perfil
# -----------------------------------------------------------------------------
mkdir -p "$PROFILE_DIR"
mkdir -p "$PROFILE_DIR/memories"
mkdir -p "$PROFILE_DIR/vault-template"

cp ./config.yaml "$PROFILE_DIR/config.yaml"
cp ./SOUL.md "$PROFILE_DIR/SOUL.md"
cp ./USER.md "$PROFILE_DIR/USER.md"
cp ./config\ rules.md "$PROFILE_DIR/config rules.md"
cp ./memories/MEMORY.md "$PROFILE_DIR/memories/MEMORY.md"

# Copiar plantillas del vault (estructura vacía, sin notas personales)
cp -r ./vault-template/* "$PROFILE_DIR/vault-template/"

echo "✓ Plantillas del perfil copiadas a $PROFILE_DIR"

# -----------------------------------------------------------------------------
# 3. .env interactivo (placeholders, sin valores reales)
# -----------------------------------------------------------------------------
cat > "$PROFILE_DIR/.env" <<EOF
# =============================================================================
# Hermes Notes Profile - generado por setup-notes-profile.sh
# Llene los valores que necesite. Deje en blanco lo que no use.
# =============================================================================

# LLM / Proveedor de modelos
# Configure su proveedor y modelo en config.yaml (sección model:)
# O use 'hermes model' para elegirlo interactivamente.
# Ejemplos de proveedores: NVIDIA, Anthropic, OpenRouter, Gemini, OpenAI, Codex, etc.
# API key del proveedor (según el que elija):
LLM_API_KEY=

# Vault de Obsidian (ajustar a su ruta)
OBSIDIAN_VAULT_PATH="$HOME/Documents/Obsidian Vault"

# Carpeta de Google Drive con las transcripciones de Meet
# Busca en Google Drive: compartir → copiar el ID de la URL
# Ejemplo: https://drive.google.com/drive/folders/1MSln3Gbi-ukLQU_hyQrXiyBcTPcrNFFj
GOOGLE_DRIVE_FOLDER_ID=

# =============================================================================
# GATEWAY DE MENSAJERÍA
# Elija SOLO una plataforma. Deje en blanco las que no use.
# =============================================================================

# --- Discord ---
DISCORD_BOT_TOKEN=
DISCORD_HOME_CHANNEL=
DISCORD_ALLOW_ALL_USERS=true

# --- Telegram ---
TELEGRAM_BOT_TOKEN=
TELEGRAM_HOME_CHANNEL=

# --- WhatsApp (opcional) ---
# WHATSAPP_ENABLED=false

# --- Slack / Teams / otros (opcional) ---
# SLACK_BOT_TOKEN=
# TEAMS_CLIENT_ID=

# Gateway-wide: permitir todos los usuarios sin allowlist (default: false = denegar)
# GATEWAY_ALLOW_ALL_USERS=false
EOF

chmod 600 "$PROFILE_DIR/.env"
echo "✓ .env creado (sin claves reales)"

# -----------------------------------------------------------------------------
# 3.7. Identidad del usuario para Hermes
# -----------------------------------------------------------------------------
echo
if [ -t 0 ]; then
  read -p "Tu nombre para el perfil de Hermes (deje en blanco para configurar después): " user_name
else
  user_name=""
  echo "Sin TTY interactivo. Dejando nombre de usuario en blanco para configurar después."
fi

# -----------------------------------------------------------------------------
# 3.8. Carpeta de Google Drive con las transcripciones de Meet
# -----------------------------------------------------------------------------
echo
if [ -t 0 ]; then
  read -p "ID de la carpeta de Google Drive con las notas de Meet (deje en blanco para configurar después): " drive_folder_id
else
  drive_folder_id=""
  echo "Sin TTY interactivo. Dejando carpeta de Drive en blanco para configurar después."
fi

# Rellenar USER.md con los datos proporcionados
if [ -n "$user_name" ]; then
  sed -i "s|^- Nombre:|- Nombre: $user_name|" "$PROFILE_DIR/USER.md"
fi

if [ -n "$drive_folder_id" ]; then
  sed -i "s|^- Carpeta de Drive de Meet (ID):|- Carpeta de Drive de Meet (ID): $drive_folder_id|" "$PROFILE_DIR/USER.md"
  sed -i "s|^GOOGLE_DRIVE_FOLDER_ID=$|GOOGLE_DRIVE_FOLDER_ID=$drive_folder_id|" "$PROFILE_DIR/.env"
  echo "✓ Carpeta de Drive configurada: $drive_folder_id"
fi

# -----------------------------------------------------------------------------
# 4. Elegir gateway
# -----------------------------------------------------------------------------
echo
echo "¿Qué gateway de mensajería quiere activar?"
echo "  1) Ninguno (solo terminal: hermes -p notes chat)"
echo "  2) Discord"
echo "  3) Telegram"
echo "  4) WhatsApp"
if [ -t 0 ]; then
  read -p "Opción [1]: " gw_choice
else
  gw_choice="1"
  echo "Sin TTY interactivo. Usando default: $gw_choice (Ninguno)"
fi
gw_choice="${gw_choice:-1}"

case $gw_choice in
  2)
    echo "Gateway seleccionado: Discord."
    echo "  Complete DISCORD_BOT_TOKEN y DISCORD_HOME_CHANNEL en $PROFILE_DIR/.env"
    echo "  Luego ejecute: hermes -p notes gateway setup"
    echo "                 hermes -p notes gateway start"
    ;;
  3)
    echo "Gateway seleccionado: Telegram."
    echo "  Complete TELEGRAM_BOT_TOKEN en $PROFILE_DIR/.env"
    echo "  Luego ejecute: hermes -p notes gateway setup"
    echo "                 hermes -p notes gateway start"
    ;;
  4)
    echo "Gateway seleccionado: WhatsApp."
    echo "  Ejecute: hermes whatsapp (para emparejar el teléfono)"
    ;;
  *)
    echo "Sin gateway. Usará terminal (hermes -p notes chat)."
    ;;
esac

# -----------------------------------------------------------------------------
# 5. Modelo de LLM
# -----------------------------------------------------------------------------
echo
echo "¿Qué proveedor de modelos quiere usar?"
echo "  Ejemplos: nvidia, anthropic, openrouter, gemini, openai, codex, etc."
if [ -t 0 ]; then
  read -p "Nombre del proveedor (deje en blanco para configurar después): " llm_provider
else
  llm_provider=""
  echo "Sin TTY interactivo. Dejando proveedor en blanco para configurar después."
fi
if [ -n "$llm_provider" ]; then
  echo "  Recuerde configurar modelo.default en $PROFILE_DIR/config.yaml"
  echo "  o ejecutar: hermes -p notes model"
fi

# -----------------------------------------------------------------------------
# 6. Cron diario para procesar reuniones del día
# -----------------------------------------------------------------------------
echo
if [ -t 0 ]; then
  read -p "¿Configurar cron diario para procesar reuniones? (s/N): " cron_setup
else
  cron_setup="n"
  echo "Sin TTY interactivo. Saltando configuración de cron."
fi

if [ "$cron_setup" = "s" ] || [ "$cron_setup" = "S" ]; then
  if [ -t 0 ]; then
    read -p "Hora en formato 24hs (ej. 08:00, 14:30): " cron_time
  else
    cron_time="08:00"
    echo "Sin TTY interactivo. Usando default: $cron_time"
  fi

  # Validar formato HH:MM
  if echo "$cron_time" | grep -qE '^([01]?[0-9]|2[0-3]):[0-5][0-9]$'; then
    cron_hour=$(echo "$cron_time" | cut -d: -f1)
    cron_min=$(echo "$cron_time" | cut -d: -f2)

    # Eliminar entrada previa si existe para evitar duplicados
    (crontab -l 2>/dev/null | grep -v "hermes -p notes chat" ; echo "$cron_min $cron_hour * * * export HERMES_HOME=$HERMES_HOME && hermes -p notes chat -q \"Procesá las reuniones del día\" --oneshot >> $PROFILE_DIR/logs/cron-daily.log 2>&1") | crontab -

    echo "✓ Cron diario configurado: a las $cron_time se procesan las reuniones del día"
    echo "  Logs: $PROFILE_DIR/logs/cron-daily.log"
  else
    echo "⚠️  Formato de hora inválido: $cron_time. Se esperaba HH:MM (24hs). Cron no configurado."
  fi
else
  echo "Cron no configurado. Procesarás las reuniones manualmente."
fi

# -----------------------------------------------------------------------------
# 6. Documentación
# -----------------------------------------------------------------------------
echo
echo "=============================================="
echo "  ¡Listo! Siguiente pasos:"
echo "=============================================="
echo "1. Edite $PROFILE_DIR/.env y complete las claves que use."
echo "2. Configure su modelo en $PROFILE_DIR/config.yaml o con 'hermes -p notes model'."
echo "3. Pruebe el perfil: hermes -p notes chat"
echo "4. Si activó Discord/Telegram, inicie el gateway:"
echo "   hermes -p notes gateway setup"
echo "   hermes -p notes gateway start"
echo "5. La documentación completa está en docs/ (los 8 archivos .md)"
echo
echo "Perfil creado en: $PROFILE_DIR"