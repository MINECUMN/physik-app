#!/usr/bin/env bash
# =============================================================================
# SSH-Key vom Handy zum Rechner hinzufügen
# =============================================================================
set -euo pipefail

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

info()  { echo -e "${GREEN}[INFO]${NC} $*"; }
warn()  { echo -e "${YELLOW}[WARN]${NC} $*"; }
error() { echo -e "${RED}[ERROR]${NC} $*"; exit 1; }

AUTHORIZED_KEYS="$HOME/.ssh/authorized_keys"

echo ""
echo "=== SSH-Key vom Handy hinzufügen ==="
echo ""
echo "Voraussetzung: Erzeuge auf dem Handy einen SSH-Key in der Termius-App"
echo "oder einer anderen SSH-App (z.B. JuiceSSH, Blink Shell)."
echo ""
echo "Füge den PUBLIC Key (beginnt mit 'ssh-ed25519' oder 'ssh-rsa') hier ein."
echo "Drücke ENTER und dann Ctrl+D zum Abschließen:"
echo ""

# Public Key einlesen
KEY=$(cat)

if [[ -z "$KEY" ]]; then
  error "Kein Key eingegeben."
fi

# Validierung: muss mit ssh- beginnen
if [[ "$KEY" != ssh-* ]] && [[ "$KEY" != ecdsa-* ]]; then
  error "Ungültiges Format. Der Key muss mit 'ssh-ed25519', 'ssh-rsa' oder 'ecdsa-' beginnen."
fi

# .ssh-Verzeichnis sicherstellen
mkdir -p "$HOME/.ssh"
chmod 700 "$HOME/.ssh"
touch "$AUTHORIZED_KEYS"
chmod 600 "$AUTHORIZED_KEYS"

# Prüfen ob Key bereits vorhanden
if grep -qF "$KEY" "$AUTHORIZED_KEYS" 2>/dev/null; then
  warn "Dieser Key ist bereits hinterlegt."
else
  echo "$KEY" >> "$AUTHORIZED_KEYS"
  info "SSH-Key erfolgreich hinzugefügt!"
fi

echo ""
info "Gespeicherte SSH-Keys (authorized_keys):"
cat -n "$AUTHORIZED_KEYS"
