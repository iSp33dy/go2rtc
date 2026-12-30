#!/usr/bin/env bash
# install-frigate-hksv.sh
#
# Installiert die HKSV-fähige go2rtc-Binary in eine vorhandene Frigate-Installation und
# aktiviert HomeKit Secure Video in /config/go2rtc_homekit.yml.
#
# Für native Frigate-Installationen (Debian/Proxmox-LXC, z. B. Community-Scripts) oder Docker.
# Als root ausführen:
#   native LXC:  pct exec <CTID> -- bash
#   Docker:      docker exec -it frigate bash
# danach:
#   bash install-frigate-hksv.sh
#
# Details, Voraussetzungen und Grenzen: docs/HKSV.md
set -Eeuo pipefail

REPO="${HKSV_REPO:-iSp33dy/go2rtc}"
ASSET_PREFIX="${HKSV_ASSET_PREFIX:-go2rtc-hksv-linux}"
CONFIG="${HKSV_CONFIG:-/config/go2rtc_homekit.yml}"
TARGET="${HKSV_TARGET:-/config/go2rtc}"
RUN_SCRIPT="${HKSV_RUN_SCRIPT:-/opt/frigate/docker/main/rootfs/etc/s6-overlay/s6-rc.d/go2rtc/run}"

MOTION="detect"
LOCAL_BINARY=""
RESTART=1
ACTION="install"
TMP_BIN=""
trap 'rm -f "${TMP_BIN:-}"' EXIT

die() { echo "FEHLER: $*" >&2; exit 1; }
info() { echo "==> $*" >&2; }
warn() { echo "WARNUNG: $*" >&2; }

usage() {
    cat <<EOF
Verwendung: $0 [Optionen]

Optionen:
  --motion MODUS     Bewegungsmodus für neu konfigurierte Kameras:
                     detect | continuous | api | onvif   (Standard: detect)
  --binary PFAD      Lokale go2rtc-Binary statt Download verwenden.
  --no-restart       go2rtc nach der Installation nicht neu starten.
  --rollback         Neuestes Backup von /config/go2rtc_homekit.yml wiederherstellen,
                     $TARGET entfernen und go2rtc neu starten.
  -h, --help         Diese Hilfe anzeigen.

Umgebungsvariablen: HKSV_REPO, HKSV_ASSET_PREFIX, HKSV_CONFIG, HKSV_TARGET.
EOF
}

while (($#)); do
    case "$1" in
        --motion)    MOTION="${2:?Wert für --motion fehlt}"; shift 2 ;;
        --binary)    LOCAL_BINARY="${2:?Wert für --binary fehlt}"; shift 2 ;;
        --no-restart) RESTART=0; shift ;;
        --rollback|--uninstall) ACTION="rollback"; shift ;;
        -h|--help)   usage; exit 0 ;;
        *)           die "unbekannte Option: $1 (--help für Hilfe)" ;;
    esac
done

case "$MOTION" in
    detect|continuous|api|onvif) ;;
    *) die "ungültiges --motion '$MOTION' (detect|continuous|api|onvif)" ;;
esac

[ "$(id -u)" = "0" ] || die "muss als root ausgeführt werden"

restart_go2rtc() {
    if [ "$RESTART" != "1" ]; then
        info "Neustart übersprungen (--no-restart). go2rtc bitte manuell neu starten."
        return 0
    fi
    if command -v systemctl >/dev/null 2>&1 && systemctl list-unit-files 2>/dev/null | grep -q '^go2rtc\.service'; then
        info "starte go2rtc.service neu"
        systemctl restart go2rtc
    else
        warn "kein systemd go2rtc.service gefunden (z. B. Docker). Bitte go2rtc manuell neu starten:"
        warn "  native: systemctl restart go2rtc   Docker: docker restart frigate"
    fi
}

check_setup() {
    [ -f "$CONFIG" ] || die "$CONFIG nicht gefunden. Ist der go2rtc-HomeKit-Export konfiguriert? Siehe https://docs.frigate.video/integrations/homekit"
    grep -q '^homekit:' "$CONFIG" || die "$CONFIG enthält keinen Abschnitt 'homekit:'"
    if [ -f "$RUN_SCRIPT" ] && ! grep -q 'config_path}/go2rtc' "$RUN_SCRIPT"; then
        die "das go2rtc-Run-Script dieser Frigate-Version unterstützt $TARGET nicht. Bitte eine Frigate-0.18.x-(oder neuere)-Installation verwenden."
    fi
    if [ ! -f "$RUN_SCRIPT" ]; then
        warn "go2rtc-Run-Script nicht gefunden unter $RUN_SCRIPT; nehme an, dass $TARGET unterstützt wird."
    fi
}

patch_config() {
    command -v python3 >/dev/null 2>&1 || die "python3 wird benötigt, um $CONFIG zu bearbeiten"
    python3 - "$MOTION" "$CONFIG" <<'PY'
import sys
from collections.abc import MutableMapping

motion, path = sys.argv[1], sys.argv[2]

try:
    from ruamel.yaml import YAML
    yaml = YAML()
    yaml.preserve_quotes = True
    with open(path) as f:
        data = yaml.load(f)

    def save():
        with open(path, "w") as f:
            yaml.dump(data, f)
except ImportError:
    import yaml
    with open(path) as f:
        data = yaml.safe_load(f)

    def save():
        with open(path, "w") as f:
            yaml.safe_dump(data, f, sort_keys=False, allow_unicode=True)

homekit = data.get("homekit") if isinstance(data, MutableMapping) else None
if not isinstance(homekit, MutableMapping) or not homekit:
    sys.exit("kein 'homekit'-Abschnitt mit Kameras in " + path)

for name, cam in homekit.items():
    if not isinstance(cam, MutableMapping):
        continue
    cam["hksv"] = True
    if not cam.get("motion"):
        cam["motion"] = motion
    print(f"  {name}: hksv=true motion={cam['motion']}")

save()
PY
}

download_binary() {
    local arch tmp url
    case "$(uname -m)" in
        x86_64|amd64)  arch="amd64" ;;
        aarch64|arm64) arch="arm64" ;;
        *) die "nicht unterstützte Architektur: $(uname -m)" ;;
    esac
    tmp="$(mktemp /tmp/go2rtc-hksv.XXXXXX)"
    TMP_BIN="$tmp"
    if [ -n "$LOCAL_BINARY" ]; then
        [ -f "$LOCAL_BINARY" ] || die "Binary nicht gefunden: $LOCAL_BINARY"
        cp "$LOCAL_BINARY" "$tmp"
    else
        url="https://github.com/${REPO}/releases/latest/download/${ASSET_PREFIX}-${arch}"
        info "lade $url herunter"
        command -v curl >/dev/null 2>&1 || die "curl wird benötigt"
        curl -fsSL --retry 3 --connect-timeout 15 "$url" -o "$tmp" \
            || die "Download fehlgeschlagen. Prüfe https://github.com/${REPO}/releases (ist ein Release veröffentlicht?)"
    fi
    chmod 0755 "$tmp"
    "$tmp" --version >/dev/null 2>&1 || die "die heruntergeladene Datei ist keine funktionierende go2rtc-Binary"
    printf '%s' "$tmp"
}

do_rollback() {
    local backup
    backup="$(ls -1t "${CONFIG}".bak-* 2>/dev/null | head -1 || true)"
    [ -n "$backup" ] || die "kein Backup ${CONFIG}.bak-* gefunden"
    info "stelle $backup wieder her"
    cp -a "$backup" "$CONFIG"
    info "entferne $TARGET (es wird wieder die mitgelieferte go2rtc verwendet)"
    rm -f "$TARGET"
    restart_go2rtc
    info "Rollback abgeschlossen."
}

do_install() {
    local tmp
    check_setup
    info "installiere HKSV-go2rtc für Frigate"
    tmp="$(download_binary)"

    info "sichere $CONFIG"
    cp -a "$CONFIG" "${CONFIG}.bak-$(date +%Y%m%d-%H%M%S)"

    info "installiere $TARGET"
    install -m 0755 "$tmp" "$TARGET"

    info "aktiviere HKSV in $CONFIG"
    patch_config

    restart_go2rtc

    cat <<EOF

Fertig.

Nächste Schritte:
  1. Prüfe, ob die Kamera in der Apple Home App Aufnahmeoptionen anbietet
     (Kameraeinstellungen -> Aufnahmeoptionen). Home Hub und iCloud+ sind nötig.
  2. Falls keine Aufnahmeoptionen erscheinen, die Kamera aus Apple Home entfernen und
     mit ihrem Setup-Code neu pairen. Die bestehenden Pairings bleiben sonst erhalten.
  3. Prüfen: curl http://127.0.0.1:1984/api/homekit
  4. Rollback: bash $0 --rollback

Doku: https://github.com/${REPO}/blob/hksv/docs/HKSV.md
EOF
}

case "$ACTION" in
    rollback) do_rollback ;;
    install)  do_install ;;
esac
