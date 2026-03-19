#!/usr/bin/env bash
# =============================================================================
# Tailscale VPN Setup – sicherer Zugriff von überall (auch außerhalb zu Hause)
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

if [[ $EUID -ne 0 ]]; then
  error "Dieses Script muss als root ausgeführt werden: sudo $0"
fi

info "=== Tailscale VPN Setup ==="
echo ""
echo "Tailscale erstellt ein sicheres privates Netzwerk zwischen"
echo "deinem Rechner und deinem Handy — ohne Port-Forwarding im Router."
echo ""

# 1. Tailscale installieren
step "1/4 Installiere Tailscale..."
curl -fsSL https://tailscale.com/install.sh | sh

# 2. Tailscale starten
step "2/4 Starte Tailscale-Dienst..."
systemctl enable tailscaled
systemctl start tailscaled

# 3. Gerät anmelden
step "3/4 Melde diesen Rechner bei Tailscale an..."
echo ""
warn "Ein Browser-Link wird angezeigt. Öffne ihn, um dich anzumelden."
echo "Du kannst ein kostenloses Konto bei tailscale.com verwenden."
echo ""
tailscale up

# 4. Tailscale-IP anzeigen
TAILSCALE_IP=$(tailscale ip -4 2>/dev/null || echo "noch nicht verfügbar")

step "4/4 Setup abgeschlossen!"
echo ""
info "=== Tailscale VPN aktiv ==="
echo ""
echo "  Tailscale-IP dieses Rechners: ${TAILSCALE_IP}"
echo ""
echo "  Nächste Schritte auf dem Handy:"
echo "  1. Tailscale App installieren (Android/iOS)"
echo "  2. Mit demselben Konto anmelden"
echo "  3. SSH-App (z.B. Termius) öffnen"
echo "     -> Host: ${TAILSCALE_IP}  Port: 22"
echo ""
warn "Tipp: Mit Tailscale SSH kannst du direkt verbinden:"
echo "  tailscale ssh $(whoami)@${TAILSCALE_IP}"
