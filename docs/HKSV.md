# HomeKit Secure Video (HKSV) für Frigate

Dieser Fork von [go2rtc](https://github.com/AlexxIT/go2rtc) (Basis v1.11.0) ergänzt
**HomeKit Secure Video**-Aufnahmen im bestehenden go2rtc-HomeKit-Kameraexport. Er kann in
eine vorhandene Frigate-Installation eingesetzt werden — Frigate selbst wird nicht
verändert.

> 🇬🇧 [English](HKSV.en.md) · 🇩🇪 Deutsch

> **Status: experimenteller Community-Fork.** HKSV ist noch nicht in go2rtc gemergt
> (HKSV-PRs: [#2130](https://github.com/AlexxIT/go2rtc/pull/2130),
> [#56](https://github.com/skrashevich/go2rtc/pull/56)). Dieser Branch basiert auf go2rtc
> 1.11.0 plus den HKSV-Patches von `Mo3he/go2rtc` und unterstützt nur **Legacy-HKSV (H.264, max. 1080p)** — nicht
> HKSV3/H.265. Nutzung auf eigene Gefahr.

## Funktionsweise

Frigate startet go2rtc über `/usr/local/go2rtc/bin/go2rtc` — es sei denn, die Datei
`/config/go2rtc` existiert und ist ausführbar; dann wird diese verwendet. Die
HKSV-Unterstützung steckt in der go2rtc-Binary. „Frigate patchen“ heißt also: die
HKSV-Binary nach `/config/go2rtc` legen und HKSV in `/config/go2rtc_homekit.yml`
aktivieren. Die Binary liegt in `/config` und überlebt damit Frigate-Updates.
Rollback = `/config/go2rtc` löschen.

## Voraussetzungen

- Frigate-Installation — **native** (Debian/Proxmox-LXC, z. B. Community-Scripts) oder **Docker**.
- Frigate mit eingerichtetem go2rtc-HomeKit-Export (`/config/go2rtc_homekit.yml`), siehe
  [Frigate-HomeKit-Doku](https://docs.frigate.video/integrations/homekit). Das
  go2rtc-Run-Script muss den `/config/go2rtc`-Override unterstützen (Frigate 0.18.x tut das).
- Ein **Apple Home Hub** (Apple TV, HomePod oder iPad) im selben Netzwerk.
- Ein **iCloud+-Tarif** mit HomeKit Secure Video: 50 GB = 1 Kamera, 200 GB = 5 Kameras,
  2 TB und mehr = unbegrenzt.
- Kamerastreams: **H.264**, max. **1920x1080** (HKSV-Limit). AAC-Audio empfohlen. Kameras
  mit anderen Codecs/Auflösungen brauchen einen transkodierten/skalierten Restream (siehe
  Frigate-HomeKit-Doku: `ffmpeg:stream#video=h264#width=1280#height=720#audio=opus/16000`).

## Installation

**Als root im Frigate-Container** ausführen (native LXC: `pct exec <CTID> -- bash`;
Docker: `docker exec -it frigate bash`):

```bash
curl -fsSL https://github.com/iSp33dy/go2rtc/releases/latest/download/go2rtc-hksv-install.sh -o /tmp/install-frigate-hksv.sh
bash /tmp/install-frigate-hksv.sh
```

Bricht der Installer mit „… nicht gefunden“ ab, ist meist der go2rtc-HomeKit-Export in
Frigate noch nicht aktiv (erzeugt `/config/go2rtc_homekit.yml`) oder die Befehle wurden
außerhalb des Frigate-Containers ausgeführt. Zuerst HomeKit in Frigate einrichten
(siehe [Frigate-HomeKit-Doku](https://docs.frigate.video/integrations/homekit)), dann den
Installer als root im Container/LXC erneut ausführen.

Das Skript (deutsche Ausgabe):

1. prüft die Frigate/go2rtc-Einrichtung,
2. lädt die HKSV-Binary für die eigene Architektur aus dem neuesten Release dieses
   Repositories,
3. sichert `/config/go2rtc_homekit.yml` (`.bak-<Zeitstempel>`),
4. installiert die Binary nach `/config/go2rtc` (Modus 755),
5. ergänzt `hksv: true` und `motion: detect` bei jeder Kamera unter `homekit:` in
   `/config/go2rtc_homekit.yml` (vorhandene Schlüssel und Pairings bleiben erhalten),
6. startet go2rtc neu.

Bei Docker anschließend außerhalb des Containers `docker restart frigate` (der Installer
findet keinen systemd-Dienst und weist darauf hin).

Optionen:

```text
--motion detect|continuous|api|onvif   Bewegungsmodus für neu hinzugefügte Kameras (Standard: detect)
--binary PATH                          lokale Binary statt Download verwenden
--no-restart                           go2rtc nicht neu starten
--rollback                             neuestes Config-Backup wiederherstellen und /config/go2rtc entfernen
```

Nach der Installation / dem Neustart bleiben vorhandene Kameras gepaart (Device-ID,
privater Schlüssel und Pairing-Einträge sind unverändert wie im Upstream-go2rtc). In der
Home-App die Kamera öffnen → **Einstellungen → Aufnahmeoptionen** (iCloud+ und Home Hub
erforderlich). Zeigt eine Kamera keine Aufnahmeoptionen, sie aus Apple Home entfernen und
mit ihrem Setup-Code erneut paaren.

Die Kameranamen in go2rtc sind die Schlüssel unter `homekit:`; jeder Schlüssel muss einem
go2rtc-Streamnamen entsprechen. `homekit:` **nicht** in Frigates config.yml schreiben —
Pairing-Daten müssen in `/config/go2rtc_homekit.yml` liegen (Frigate erzeugt den Rest der
Konfiguration bei jedem Start neu).

## Konfiguration

`/config/go2rtc_homekit.yml`:

```yaml
homekit:
  front_door:
    name: Front Door
    pin: "12345678"        # 8 Ziffern; triviale PINs wie 12345678 vermeiden
    hksv: true             # HomeKit Secure Video aktivieren
    motion: detect         # detect | continuous | api | onvif
    # motion_threshold: 2.0   # Empfindlichkeit für motion: detect (Standard 2.0)
    # motion_hold_time: 30    # Sekunden, die Bewegung nach dem Auslösen gehalten wird (Standard 30)
    # recording_resolution: 1280x720  # für Kameras mit nicht-16:9-Sensor
    # speaker: true          # Zwei-Wege-Audio (falls unterstützt)
    # onvif_url: onvif://user:pass@192.168.1.123  # nur für motion: onvif
    # onvif_topic: ObjectAnalytics/Device1Scenario1  # ONVIF-Ereignis (auch als Liste)
  backyard:
    name: Backyard
    pin: "66699666"
    hksv: true
    motion: api            # Bewegung extern auslösen, z. B. aus Frigate
```

Bewegungsmodi:

- `detect` — automatische Bewegungserkennung über die Analyse von H.264-P-Frame-Größen.
  Funktioniert mit jeder H.264-Quelle, ohne Frigate-Anbindung und ohne zusätzliche
  CPU-Dekodierung. Feinabstimmung über `motion_threshold`
  (1.0 = sehr empfindlich, 2.0 Standard, 3.0–5.0 für belebte Außenbereiche).
- `continuous` — MotionDetected ist immer wahr; der Home Hub entscheidet, was aufgezeichnet
  wird.
- `api` — Bewegung wird extern über die go2rtc-API ausgelöst:

  ```bash
  curl -X POST "http://<frigate>:1984/api/homekit/motion?id=backyard"    # Bewegung an
  curl -X DELETE "http://<frigate>:1984/api/homekit/motion?id=backyard"  # Bewegung aus
  curl   "http://<frigate>:1984/api/homekit/motion?id=backyard"          # Status
  ```

  Das lässt sich an Frigate-Events (MQTT/Automation) koppeln, um nur bei
  Objekterkennungen aufzuzeichnen.
- `onvif` — go2rtc wertet ONVIF-Bewegungsereignisse aus (`onvif_url:` optional). Mit
  `onvif_topic:` lässt sich ein bestimmtes Ereignis (z. B. Kamera-Analytics) als
  Teilstring wählen, auch als Liste mehrerer Topics; `onvif_items:` greift ein, wenn eine
  Kamera die Ereignisse unter anderen Namen meldet.

Pairing-Einträge (`pairings:`) werden von go2rtc zurückgeschrieben; nicht manuell bearbeiten.

## Prüfung

- `curl http://127.0.0.1:1984/api/homekit` listet die Kameras (`paired`, `device_id`, …).
- `curl http://127.0.0.1:1984/api/homekit?id=<camera>` zeigt Verbindungen.
- In der Home-App sollte die Kamera Aufnahmeoptionen anbieten und Clips in iCloud anlegen,
  wenn Bewegung gemeldet wird.

## Rollback

Automatisch:

```bash
bash /tmp/install-frigate-hksv.sh --rollback
```

Manuell:

```bash
ls -1t /config/go2rtc_homekit.yml.bak-* | head -1
cp -a /config/go2rtc_homekit.yml.bak-<Zeitstempel> /config/go2rtc_homekit.yml
rm -f /config/go2rtc
systemctl restart go2rtc    # oder den Frigate-Container neu starten
```

## Aus dem Quellcode bauen

```bash
git clone -b hksv https://github.com/iSp33dy/go2rtc.git
cd go2rtc
CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -trimpath -ldflags "-s -w" -o go2rtc-hksv-linux-amd64 .
```

Benötigt Go 1.24 oder neuer.

## H.265 und HKSV3

Dieser Fork implementiert **nur Legacy-HKSV mit H.264 (max. 1080p)**. **H.265/HEVC wird
nicht unterstützt** — weder als Kamera-Codec für die HKSV-Aufnahme noch als „HKSV3“.

- **HKSV3** (der H.265-Nachfolger, eingeführt mit iOS 27) beruht auf einem anderen Stack
  (WebRTC-Livebild, HEVC-Tiers, CMAF-Aufnahme-Upload, Developer Preview „17.99“) und ist
  hier nicht implementiert. Vorhandene Ansätze (z. B.
  [go2rtc-PR #2343](https://github.com/AlexxIT/go2rtc/pull/2343)) sind experimentell und
  nicht veröffentlicht; HKSV3 setzt außerdem voraus, dass **alle Home-Hubs** (Apple TV,
  HomePod) auf Version 27 laufen.
- Quellen, die nur **H.265** liefern, müssen für Legacy-HKSV auf **H.264 (max. 1080p)**
  heruntergerechnet werden (FFmpeg-Transcode), z. B.:

  ```yaml
  streams:
    cam_hksv:
      - ffmpeg:cam#video=h264#hardware#width=1280#height=720
  ```

  go2rtc reduziert solche Streams also nicht von selbst — der H.264-Restream muss
  konfiguriert werden. Das kostet CPU-/GPU-Leistung; auf älteren oder schwachen Hosts
  (z. B. älteren Intel-Core-Systemen) ist das nicht empfehlenswert — dort lieber eine
  H.264-Quelle der Kamera verwenden.
- **Empfehlung:** H.265/HKSV3 erst nutzen, wenn die Implementierung ausgereift und in
  go2rtc veröffentlicht ist; bis dahin bleibt H.264 das unterstützte Format.

## Grenzen / Hinweise

- Nur Legacy-HKSV (H.264, ≤1080p). HKSV3 (iOS 27, H.265) ist nicht enthalten.
- Basiert auf go2rtc 1.11.0 (HKSV-Code und HomeKit-Fixes aus dem HKSV-Branch von
  [Mo3he/go2rtc](https://github.com/Mo3he/go2rtc/tree/hksv), der die Upstream-Releases
  laufend nachzieht).
- Nicht ins Upstream gemergt. Der HKSV-Code stammt von
  [skrashevich/go2rtc](https://github.com/skrashevich/go2rtc/tree/hksv) und
  [Mo3he/go2rtc](https://github.com/Mo3he/go2rtc/tree/hksv-fold) (PR #56).
- Das HKSV-Accessoire ergänzt Services am HomeKit-Accessoire; manche Home-App-Versionen
  zeigen Aufnahmeoptionen erst nach Entfernen und erneutem Hinzufügen der Kamera.
- Die Bewegungserkennung im Modus `detect` basiert auf P-Frame-Größen, nicht auf
  Objekterkennung.

## Danksagung / Lizenz

go2rtc © AlexxIT und Mitwirkende — MIT. HKSV-Implementierung © Sergei „svk“ Krashevich
(skrashevich) und Mitwirkende; Fixes von Mo3he. Dieser Fork ist MIT-lizenziert, siehe
[LICENSE](../LICENSE).
