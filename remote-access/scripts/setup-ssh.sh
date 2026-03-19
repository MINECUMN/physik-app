#!/usr/bin/env bash
# =============================================================================
# SSH Server Setup für Remote-Zugriff
# =============================================================================
set -euo pipefail

YELLOW='\033[1;33m'
GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m'

info()    { echo -e "${GREEN}[INFO]${NC} $*"; }
warn()    { echo -e "${YELLOW}[WARN]${NC} $*"; }
error()   { echo -e "${RED}[ERROR]${NC} $*"; exit 1; }

# Root-Check
if [[ $EUID -ne 0 ]]; then
  error "Dieses Script muss als root ausgeführt werden: sudo $0"
fi

info "=== SSH Server Setup ==="

# 1. OpenSSH installieren
info "Installiere OpenSSH Server..."
apt-get update -qq
apt-get install -y openssh-server

# 2. SSH-Dienst starten & aktivieren
info "Starte SSH-Dienst..."
systemctl enable ssh
systemctl start ssh

# 3. Sichere SSH-Konfiguration
SSH_CONFIG="/etc/ssh/sshd_config.d/99-remote-access.conf"
info "Schreibe sichere SSH-Konfiguration nach $SSH_CONFIG..."
cat > "$SSH_CONFIG" <<'EOF'
# Sichere SSH-Konfiguration für Remote-Zugriff

# Nur SSH-Protocol 2 erlauben
Protocol 2

# Port (Standard: 22; ändern für mehr Sicherheit, z.B. 2222)
Port 22

# Root-Login verbieten
PermitRootLogin no

# Passwort-Login deaktivieren (empfohlen nach SSH-Key-Setup)
# PasswordAuthentication no

# Maximale Anmeldeversuche
MaxAuthTries 3

# Leerlauf-Timeout (300 Sekunden = 5 Minuten)
ClientAliveInterval 300
ClientAliveCountMax 2

# X11-Weiterleitung deaktivieren (nicht benötigt)
X11Forwarding no

# Nur bestimmte Benutzer erlauben (Zeile entkommentieren & anpassen)
# AllowUsers deinbenutzername
EOF

# 4. SSH neu laden
info "Lade SSH-Konfiguration neu..."
systemctl reload ssh

# 5. SSH-Key für aktuellen Benutzer einrichten
REAL_USER="${SUDO_USER:-$USER}"
USER_HOME=$(getent passwd "$REAL_USER" | cut -d: -f6)
SSH_DIR="$USER_HOME/.ssh"

if [[ ! -d "$SSH_DIR" ]]; then
  mkdir -p "$SSH_DIR"
  chown "$REAL_USER:$REAL_USER" "$SSH_DIR"
  chmod 700 "$SSH_DIR"
fi

if [[ ! -f "$SSH_DIR/authorized_keys" ]]; then
  touch "$SSH_DIR/authorized_keys"
  chown "$REAL_USER:$REAL_USER" "$SSH_DIR/authorized_keys"
  chmod 600 "$SSH_DIR/authorized_keys"
fi

# 6. Status anzeigen
LOCAL_IP=$(hostname -I | awk '{print $1}')
info "=== SSH Setup abgeschlossen ==="
echo ""
echo "  Lokale IP-Adresse : $LOCAL_IP"
echo "  SSH-Port          : 22"
echo ""
echo "  Verbindung vom Handy (z.B. mit Termius App):"
echo "  -> Host: $LOCAL_IP  Port: 22  User: $REAL_USER"
echo ""
warn "NÄCHSTER SCHRITT: SSH-Key vom Handy hinterlegen (empfohlen):"
echo "  Füge den Public Key deines Handys in diese Datei ein:"
echo "  $SSH_DIR/authorized_keys"
echo ""
warn "Für Zugriff über das Internet: setup-tailscale.sh ausführen"
