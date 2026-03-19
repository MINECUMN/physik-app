#!/usr/bin/env bash
# =============================================================================
# code-server Setup – VS Code im Browser (ideal fürs Handy)
# =============================================================================
set -euo pipefail

YELLOW='\033[1;33m'
GREEN='\033[0;32m'
RED='\033[0;31m'
CYAN='\033[0;36m'
NC='\033[0m'

info()    { echo -e "${GREEN}[INFO]${NC} $*"; }
warn()    { echo -e "${YELLOW}[WARN]${NC} $*"; }
error()   { echo -e "${RED}[ERROR]${NC} $*"; exit 1; }
step()    { echo -e "${CYAN}[SCHRITT]${NC} $*"; }

REAL_USER="${SUDO_USER:-$USER}"
USER_HOME=$(getent passwd "$REAL_USER" | cut -d: -f6)

info "=== code-server Setup (VS Code im Browser) ==="
echo ""
echo "code-server lässt dich VS Code direkt im Browser deines Handys nutzen."
echo ""

# 1. code-server installieren
step "1/4 Installiere code-server..."
if [[ $EUID -eq 0 ]]; then
  sudo -u "$REAL_USER" bash -c 'curl -fsSL https://code-server.dev/install.sh | sh'
else
  curl -fsSL https://code-server.dev/install.sh | sh
fi

# 2. Passwort generieren
PASSWORD=$(openssl rand -base64 16)
CONFIG_DIR="$USER_HOME/.config/code-server"
CONFIG_FILE="$CONFIG_DIR/config.yaml"

mkdir -p "$CONFIG_DIR"
chown -R "$REAL_USER:$REAL_USER" "$CONFIG_DIR"

step "2/4 Schreibe Konfiguration..."
cat > "$CONFIG_FILE" <<EOF
bind-addr: 127.0.0.1:8080
auth: password
password: ${PASSWORD}
cert: false
EOF
chown "$REAL_USER:$REAL_USER" "$CONFIG_FILE"
chmod 600 "$CONFIG_FILE"

# 3. Systemd-Service einrichten
step "3/4 Richte Systemd-Service ein..."
systemctl enable --now code-server@"$REAL_USER" 2>/dev/null || \
  sudo -u "$REAL_USER" bash -c 'systemctl --user enable --now code-server@$USER'

sleep 2

# 4. Abschluss
LOCAL_IP=$(hostname -I | awk '{print $1}')
TAILSCALE_IP=$(tailscale ip -4 2>/dev/null || echo "Tailscale nicht aktiv")

step "4/4 Setup abgeschlossen!"
echo ""
info "=== code-server aktiv ==="
echo ""
echo "  Passwort (aufschreiben!): ${PASSWORD}"
echo ""
echo "  Zugriff im lokalen Netzwerk:"
echo "  -> http://${LOCAL_IP}:8080"
echo ""
if [[ "$TAILSCALE_IP" != "Tailscale nicht aktiv" ]]; then
  echo "  Zugriff über Tailscale (von überall):"
  echo "  -> http://${TAILSCALE_IP}:8080"
  echo ""
fi
warn "Passwort ist in $CONFIG_FILE gespeichert (nur du kannst es lesen)."
echo ""
echo "  Empfehlung: Öffne auf dem Handy den Browser und gib die URL ein."
echo "  Für komfortables Arbeiten: Als PWA (Vollbild-App) hinzufügen."
