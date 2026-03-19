# Remote-Zugriff einrichten – Anleitung

Mit dieser Anleitung kannst du deinen Linux-Rechner sicher vom Handy aus
bedienen. Es gibt drei Optionen, die sich auch kombinieren lassen.

---

## Übersicht der Optionen

| Option | Für wen? | Was braucht man? |
|--------|----------|-----------------|
| **SSH** | Entwickler, Terminal | SSH-App (Termius) |
| **Tailscale** | Zugriff von außerhalb | Kostenloses Konto |
| **code-server** | VS Code im Browser | Nur Browser |

---

## Option 1: SSH (Terminal-Zugriff)

SSH erlaubt dir, ein Terminal auf deinem Rechner vom Handy aus zu öffnen.

### Einrichtung auf dem Rechner

```bash
sudo ./scripts/setup-ssh.sh
```

### App auf dem Handy

- **Android:** [Termius](https://play.google.com/store/apps/details?id=com.server.auditor.ssh.client) (empfohlen) oder JuiceSSH
- **iOS:** [Termius](https://apps.apple.com/app/termius-ssh-client/id549039908) oder Blink Shell

### Verbindung herstellen

1. App öffnen → Neues Profil → Host: `<IP-Adresse>`, Port: `22`, User: dein Benutzername
2. Beim ersten Start: SSH-Key in der App erzeugen und zum Rechner hinzufügen:

```bash
./scripts/add-phone-ssh-key.sh
```

> **Tipp:** Die lokale IP findest du mit `hostname -I`

---

## Option 2: Tailscale (Zugriff von überall)

Tailscale baut ein sicheres VPN zwischen Rechner und Handy — auch wenn du
unterwegs bist (nicht im Heimnetz). Kein Port-Forwarding nötig!

### Einrichtung auf dem Rechner

```bash
sudo ./scripts/setup-tailscale.sh
```

### App auf dem Handy

- [Tailscale für Android](https://play.google.com/store/apps/details?id=com.tailscale.ipn)
- [Tailscale für iOS](https://apps.apple.com/app/tailscale/id1470499037)

### So funktioniert es

1. `setup-tailscale.sh` öffnet einen Link → Konto anlegen/einloggen
2. Tailscale App auf dem Handy installieren → Mit demselben Konto einloggen
3. Beide Geräte erscheinen jetzt im selben privaten Netzwerk
4. SSH-App auf Handy: Host = Tailscale-IP des Rechners (z.B. `100.x.x.x`)

---

## Option 3: code-server (VS Code im Browser)

code-server startet VS Code als Webserver. Du öffnest es einfach im Browser
deines Handys — keine App nötig, keine Konfiguration.

### Einrichtung auf dem Rechner

```bash
sudo ./scripts/setup-code-server.sh
```

### Zugriff vom Handy

- Im Heimnetz: `http://<lokale-IP>:8080`
- Von überall (mit Tailscale): `http://<tailscale-IP>:8080`
- Passwort: wird beim Setup angezeigt (in `~/.config/code-server/config.yaml`)

### Als App auf dem Handy speichern (PWA)

In Chrome/Safari: Menü → "Zum Startbildschirm hinzufügen" → App-Icon erscheint

---

## Empfohlene Kombination

Für komfortables Arbeiten von überall:

```
Rechner: SSH + Tailscale + code-server
Handy:   Tailscale App + Termius App (oder Browser für code-server)
```

1. `sudo ./scripts/setup-ssh.sh`
2. `sudo ./scripts/setup-tailscale.sh`
3. `sudo ./scripts/setup-code-server.sh`

---

## Sicherheitshinweise

- SSH-Keys statt Passwörtern verwenden (das Script richtet dies ein)
- Tailscale verschlüsselt alle Verbindungen automatisch (WireGuard)
- code-server nur über Tailscale erreichbar machen (nicht direkt ins Internet öffnen)
- Regelmäßige System-Updates: `sudo apt update && sudo apt upgrade`
