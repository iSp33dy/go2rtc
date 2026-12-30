**HKSV für Frigate** — `@VERSION@` — HomeKit Secure Video für bestehende Frigate-Installationen.

## Assets

- `go2rtc-hksv-install.sh` — Installer (lädt die passende Binary und patcht `/config/go2rtc_homekit.yml`)
- `go2rtc-hksv-linux-amd64`
- `go2rtc-hksv-linux-arm64`

## Voraussetzung

- Frigate-Installation — **native** (Debian/Proxmox-LXC, z. B. Community-Scripts) oder **Docker**, jeweils mit go2rtc-HomeKit-Export (`/config/go2rtc_homekit.yml`).
- Installer als root **im** Frigate-LXC/Container ausführen (native: `pct exec <CTID> -- bash`, Docker: `docker exec -it frigate bash`).

## Installation (native, empfohlen — als root im Frigate-LXC)

```bash
curl -fsSL https://github.com/iSp33dy/go2rtc/releases/latest/download/go2rtc-hksv-install.sh -o /tmp/install-frigate-hksv.sh
bash /tmp/install-frigate-hksv.sh
```

## Installation (Docker)

```bash
docker exec -it frigate bash
curl -fsSL https://github.com/iSp33dy/go2rtc/releases/latest/download/go2rtc-hksv-install.sh -o /tmp/install-frigate-hksv.sh
bash /tmp/install-frigate-hksv.sh
exit
docker restart frigate
```

Die Docker-Installation ist optional; `/config` muss als Volume gemountet sein (Frigate-Standard).

Optionen: `--motion` (Bewegungsmodus), `--binary` (Binary-Pfad), `--no-restart`, `--rollback`.

Doku: https://github.com/iSp33dy/go2rtc/blob/hksv/docs/HKSV.md

## Hinweis

- Nur **Legacy-HKSV**: H.264, max. 1080p. **H.265/HKSV3 ist nicht implementiert.**
