# Apple HomeKit

Dieses Modul unterstützt sowohl Client als auch Server für das [Apple HomeKit](https://www.apple.com/home-app/accessories/)-Protokoll.

## HomeKit-Client

**Wichtig:**

- Sie können HomeKit-Kameras **ohne Apple-Geräte** (iPhone, iPad usw.) verwenden; es ist einfach ein weiteres Protokoll
- Ein HomeKit-Gerät kann nur mit einem Ökosystem gekoppelt werden. Wenn Sie es also mit einem iPhone (Apple Home) gekoppelt haben, können Sie es nicht mit Home Assistant oder go2rtc koppeln. Oder wenn Sie es mit go2rtc gekoppelt haben, können Sie es nicht mit einem iPhone koppeln
- Das HomeKit-Gerät sollte sich im selben Netzwerk befinden, mit funktionierendem [mDNS](https://en.wikipedia.org/wiki/Multicast_DNS) zwischen dem Gerät und go2rtc

go2rtc unterstützt den Import gekoppelter HomeKit-Geräte aus [Home Assistant](../hass/README.md).
So können Sie eine HomeKit-Kamera gleichzeitig mit Home Assistant und go2rtc verwenden.
Wenn Sie Home Assistant verwenden, empfehle ich, Geräte damit zu koppeln; das gibt Ihnen mehr Optionen.

Sie können ein Gerät auf der HomeKit-Seite mit go2rtc koppeln. Wenn Sie Ihre Geräte nicht sehen, laden Sie die Seite neu.
Versuchen Sie außerdem, Ihr HomeKit-Gerät neu zu starten (auszuschalten). Wenn Sie es immer noch nicht sehen, haben Sie ein Problem mit mDNS.

Wenn Sie ein Gerät sehen, es aber keine Kopplungstaste hat, ist es mit einem Ökosystem gekoppelt (Apple Home, Home Assistant, HomeBridge usw.). Sie müssen das Gerät aus diesem Ökosystem löschen, dann steht es zur Kopplung zur Verfügung. Wenn Sie das Gerät nicht entkoppeln können, müssen Sie es zurücksetzen.

**Wichtig:**

- HomeKit-Audio verwendet einen sehr nicht standardmäßigen **AAC-ELD**-Codec mit sehr nicht standardmäßigen Parametern und Spezifikationsverletzungen
- Audio kann in `VLC` und wahrscheinlich in keinem anderen Player abgespielt werden
- Audio sollte für die Verwendung mit MSE, WebRTC usw. transkodiert werden

### Client-Konfiguration

Empfohlene Einstellungen für die Verwendung einer HomeKit-Kamera mit WebRTC, MSE, MP4, RTSP:

```yaml
streams:
  aqara_g3:
    - hass:Camera-Hub-G3-AB12
    - ffmpeg:aqara_g3#audio=aac#audio=opus
```

RTSP-Link mit „normalem“ Audio für jeden Player: `rtsp://192.168.1.123:8554/aqara_g3?video&audio=aac`

**Diese Quelle befindet sich in aktiver Entwicklung!** Nur mit [Aqara Camera Hub G3](https://www.aqara.com/eu/product/camera-hub-g3) getestet (sowohl EU- als auch CN-Versionen).

## HomeKit-Server

[`neu in v1.7.0`](https://github.com/AlexxIT/go2rtc/releases/tag/v1.7.0)

Das HomeKit-Modul kann in zwei Modi arbeiten:

- jede H264-Kamera nach Apple HomeKit exportieren
- jede Apple-HomeKit-Kamera (Aqara, Eve, Eufy usw.) transparent als Proxy zurück nach Apple HomeKit leiten, sodass Sie alle Kamerafunktionen in Apple Home haben und außerdem RTSP/WebRTC/MP4/usw. von Ihrer HomeKit-Kamera erhalten

**Wichtig**

- HomeKit-Kameras unterstützen nur H264-Video und OPUS-Audio

### Server-Konfiguration

**Minimale Konfiguration**

```yaml
streams:
  dahua1: rtsp://admin:password@192.168.1.123/cam/realmonitor?channel=1&subtype=0
homekit:
  dahua1:  # same stream ID from streams list, default PIN - 19550224
```

**Vollständige Konfiguration**

```yaml
streams:
  dahua1:
    - rtsp://admin:password@192.168.1.123/cam/realmonitor?channel=1&subtype=0
    - ffmpeg:dahua1#video=h264#hardware  # if your camera doesn't support H264, important for HomeKit
    - ffmpeg:dahua1#audio=opus           # only OPUS audio supported by HomeKit

homekit:
  dahua1:                   # same stream ID from streams list
    pin: 12345678           # custom PIN, default: 19550224
    name: Dahua camera      # custom camera name, default: generated from stream ID
    device_id: dahua1       # custom ID, default: generated from stream ID
    device_private: dahua1  # custom key, default: generated from stream ID
    speaker: true           # enable 2-way audio (default: false, enable only if camera has a speaker)
```

### HKSV (HomeKit Secure Video)

go2rtc kann jede Kamera als HomeKit Secure Video (HKSV)-Kamera bereitstellen. Dadurch kann Apple Home Videoclips in iCloud aufzeichnen, wenn Bewegung erkannt wird.

**Anforderungen:**
- Apple Home Hub (Apple TV, HomePod oder iPad) im selben Netzwerk
- iCloud-Speichertarif mit Unterstützung für HomeKit Secure Video
- Kameraquelle mit H264-Video (AAC-Audio empfohlen)

**Zum Aktivieren bei einer bereits gekoppelten Kamera ist keine erneute Kopplung nötig.** Andere
Anleitungen besagen, dass Sie ein bereits gekoppeltes Zubehör nach dem Einschalten von `hksv: true` entfernen und erneut hinzufügen müssen, weil ein gekoppelter Home Hub `/accessories` nur dann neu liest, wenn sich die mDNS-Konfigurationsnummer (`c#`) ändert, und ein Festwert `1` bedeutet, dass dies nie geschieht. Dieser Fork leitet `c#` stattdessen aus einem Hash der Zubehör-Datenbank ab, sodass sie sich immer dann ändert, wenn sich die Datenbank ändert – einschließlich in dem Moment, in dem Sie `hksv: true` einschalten – und der Hub die neuen Aufnahmedienste von selbst übernimmt.

**Minimale HKSV-Konfiguration**

```yaml
streams:
  outdoor: rtsp://admin:password@192.168.1.123/stream1

homekit:
  outdoor:
    hksv: true           # enable HomeKit Secure Video
    motion: continuous   # always report motion, Home Hub decides what to record
```

**Vollständige HKSV-Konfiguration**

```yaml
streams:
  outdoor:
    - rtsp://admin:password@192.168.1.123/stream1
    - ffmpeg:outdoor#video=h264#hardware  # transcode to H264 if needed
    - ffmpeg:outdoor#audio=aac            # AAC-LC audio for HKSV recording

homekit:
  outdoor:
    pin: 12345678
    name: Outdoor Camera
    hksv: true
    motion: api          # motion triggered via API
```

**Nicht-16:9-Sensoren (Hochformat-Türklingeln, ungewöhnliche Seitenverhältnisse)**

Standardmäßig bewirbt das Zubehör die standardmäßigen 1920x1080- und 1280x720-Querformat-Konfigurationen. Eine Kamera, deren Sensor nicht 16:9 entspricht – am häufigsten eine Hochformat-Türklingel – benötigt ihre eigene:

```yaml
homekit:
  front_door:
    hksv: true
    recording_resolution: 1200x1600  # match your sensor's aspect ratio
```

Dies ändert nur, was das Zubehör *bewirbt* – es skaliert, beschneidet oder transkodiert nichts. Die Videoquelle bleibt in jedem Fall unangetastet.

Diese Unterscheidung ist wichtig wegen dessen, was tatsächlich mit einem echten Home Hub beobachtet wurde: HKSV toleriert die Aufnahme einer **größeren Querformat**-Auflösung, als beworben wird, ohne Beanstandung (eine 4K-Quelle gegenüber einer beworbenen 1920x1080/1280x720-Konfiguration zeichnet problemlos auf, ohne Transkodierung) – aber eine **Hochformat**-Quelle gegenüber nur im Querformat beworbenen Konfigurationen bleibt stillschweigend stehen. Der Hub wählt eine Selected Configuration und öffnet dann einfach nie einen DataStream, ohne Fehler irgendwo. Daher ist `recording_resolution` normalerweise nur nötig, um die *Orientierungs*abweichung zu beheben, nicht die Größe – setzen Sie es auf eine beliebige Hochformatgröße, sogar eine, die viel kleiner ist als Ihr tatsächlicher Sensor, und der Passthrough der echten (größeren) Auflösung funktioniert trotzdem.

**HKSV-Türklingel-Konfiguration**

```yaml
homekit:
  front_door:
    category_id: doorbell
    hksv: true
    motion: api
```

**Bewegungsmodi:**

- `continuous` — MotionDetected ist immer wahr; der Home Hub erhält kontinuierlich Video und entscheidet, was er speichert. Einfachste Einrichtung, aber siehe die Warnung unten – Clips einer statischen Szene werden hochgeladen und dann stillschweigend verworfen, was genau wie eine kaputte Aufnahme aussieht.
- `detect` — automatische Bewegungserkennung durch Analyse von H264-P-Frame-Größen. Keine externen Abhängigkeiten und keine CPU-intensive Dekodierung. Funktioniert mit jeder H264-Quelle und Auflösung. Vergleicht jede P-Frame-Größe mit einer adaptiven Basislinie mittels EMA (exponentieller gleitender Mittelwert). Wenn ein P-Frame das Schwellenverhältnis überschreitet, wird Bewegung mit einer Haltezeit von 30 s und einer Abklingzeit von 5 s ausgelöst.
- `onvif` — abonniert die ONVIF-PullPoint-Bewegungsereignisse der Kamera selbst, sodass die Erkennung in der Kamera stattfindet, statt aus dem Video abgeleitet zu werden. Meist die genaueste Option und kostet nichts extra, wenn die Kamera sie unterstützt.
- `api` — Bewegung wird extern über die HTTP API ausgelöst. Verwenden Sie dies mit Frigate, einer ONVIF-Brücke, die Sie bereits betreiben, oder jedem anderen Bewegungserkennungssystem.

**Warnung: Bei `continuous` kann „es erscheinen keine Aufnahmen“ bedeuten, dass tatsächlich nichts
aufgezeichnet wurde, und nicht, dass etwas kaputt ist.** Apple analysiert jeden Clip, den HKSV hochlädt,
und einer, der eine statische, leere Szene zeigt, wird verworfen – stillschweigend, mit null Fehlern
auf Zubehör- oder Hub-Seite. Fragmente werden trotzdem geflusht, der DataStream öffnet und schließt sich
weiterhin sauber, die gesamte Pipeline sieht durchgehend völlig gesund aus.
Bevor Sie „die Aufnahme funktioniert nicht“ debuggen, bestätigen Sie, dass sich im geprüften Zeitfenster
tatsächlich etwas vor der Kamera bewegt hat. `detect`, `onvif` und `api` haben dieses Problem nicht,
da sie nur bei echter Aktivität auslösen.

**Bewegungserkennungs-Konfiguration:**

```yaml
homekit:
  outdoor:
    hksv: true
    motion: detect
    motion_threshold: 1.0  # P-frame size / baseline ratio to trigger motion (default: 2.0)
```

Die `motion_threshold` steuert die Empfindlichkeit – sie ist das Verhältnis der P-Frame-Größe zur adaptiven Basislinie. Wenn ein P-Frame `baseline × threshold` überschreitet, wird Bewegung ausgelöst.

| Szenario | Schwellenwert | Anmerkungen |
|---|---|---|
| Ruhige Innenraumszene | 1,3–1,5 | Geringes Rauschen, stabile Basislinie, auch kleine Bewegungen sind sichtbar |
| Standardkamera (Garten, Flur) | 2,0 (Standard) | Guter Kompromiss zwischen Empfindlichkeit und Fehlauslösungen |
| Außenbereich mit Bäumen/Schatten/Wind | 2,5–3,0 | Wind und Schatten erzeugen mittlere P-Frames, benötigen Spielraum |
| Belebte Straße / komplexe Szene | 3,0–5,0 | Viele Hintergrundbewegungen, reagieren Sie nur auf große Ereignisse |

Werte unter 1,0 sind sinnlos (löst bei jedem Frame aus). Werte über 5,0 erfordern sehr große Bewegung (eine Person, die die Hälfte des Bildes füllt).

**Vorgehen zum Abstimmen:** Setzen Sie `log.level: trace` und beobachten Sie die Zeilen `motion: status` – sie zeigen das aktuelle `ratio`. Gehen Sie vor die Kamera und notieren Sie die Ratio-Werte:

```
motion: status baseline=5000 ratio=0.95  ← quiet
motion: status baseline=5000 ratio=3.21  ← person walked by
motion: status baseline=5000 ratio=1.40  ← shadow/wind
```

Setzen Sie den Schwellenwert zwischen „Rauschen“ und „echter Bewegung“. In diesem Beispiel ist 2,0 eine gute Wahl (ignoriert 1,4, erfasst 3,2).

Die obige Tabelle ist ein Ausgangspunkt, kein Ersatz für die Abstimmung pro Kamera anhand
realer Daten – Rauschgrenzen variieren zwischen einzelnen Kameras weit stärker als nach Szenentyp.
Zwei Fehlerarten, die man kennen sollte, da kein Schwellenwert eine davon behebt:

- **Eine flache Rauschgrenze**: Manche Kameras (eine reflektierende Oberfläche, ein Display, IR-
  Interferenz) liegen ständig nahe der Auslöselinie und erzeugen Dutzende Fehlauslösungen pro Stunde
  ohne Tageszeitmuster. Hier hilft nur ein deutlich höherer Schwellenwert, und es lohnt sich zu prüfen,
  *warum* die Rauschgrenze erhöht ist, statt nur die Zahl zu erhöhen.
- **Ein Dämmerungs-Anstieg**: Je heller oder dunkler eine Szene wird, kann die P-Frame-Größe über mehrere
  Minuten schneller steigen oder fallen, als die EMA-Basislinie (`motionAlphaSlow`) sie nachverfolgen
  kann, was zu einer anhaltenden Serie von Fehlauslösungen führt – keine diskreten Ereignisse, sondern
  ein stetig steigendes Verhältnis über viele aufeinanderfolgende Auslösungen in einem Fenster.
  Ein Schwellenwert, der hoch genug ist, um das zu überstehen, ist für die tatsächliche Erkennung den
  Rest des Tages zu hoch. `onvif` oder `api` vermeiden diese Fehlerart vollständig, da sie Bewegung
  überhaupt nicht aus der Framegröße ableiten.

**Bewegung über ONVIF:**

```yaml
homekit:
  outdoor:
    hksv: true
    motion: onvif
    onvif_url: onvif://user:pass@192.168.1.123:80  # optional - auto-discovered
                                                     # from the stream's sources
                                                     # if omitted
    motion_hold_time: 30  # seconds motion stays "true" after the last event
                           # (default: 30)
```

Abonniert den ONVIF-PullPoint-Ereignisdienst der Kamera und leitet echte Bewegungsereignisse weiter,
statt sie aus dem Video abzuleiten. Erfordert speziell die ONVIF-*Zugangsdaten* der Kamera – manche
Kameras (insbesondere Axis) verwenden einen separaten ONVIF-Benutzer, der in den Einstellungen der Kamera
selbst konfiguriert wird, getrennt vom Admin-Login für RTSP und die Weboberfläche, sodass dasselbe
Passwort, das überall sonst funktioniert, hier trotzdem mit einem SOAP-`NotAuthorized`-Fault abgelehnt
werden kann. Erfordert außerdem einen `http://`-ONVIF-Dienst – eine HTTPS-only-Kamera-Weboberfläche wird
vom ONVIF-Client noch nicht unterstützt.

**Bewegungs-API:**

```bash
# Get motion status
curl "http://localhost:1984/api/homekit/motion?id=outdoor"
# → {"id":"outdoor","motion":false}

# Trigger motion start
curl -X POST "http://localhost:1984/api/homekit/motion?id=outdoor"

# Clear motion
curl -X DELETE "http://localhost:1984/api/homekit/motion?id=outdoor"

# Trigger doorbell ring
curl -X POST "http://localhost:1984/api/homekit/doorbell?id=front_door"

# Dump the exact fMP4 (init segment + fragments) the HKSV consumer would send
# to the controller - useful for checking what a clip actually looks like when
# something is being delivered but not appearing as a recording
curl "http://localhost:1984/api/homekit/recording.mp4?src=outdoor&wait=15" -o clip.mp4
```

**HomeKit-Kamera als Proxy**

- Der Videostream von der HomeKit-Kamera zu einem Apple-Gerät (iPhone, Apple TV) wird direkt übertragen
- Der Videostream von der HomeKit-Kamera zu RTSP/WebRTC/MP4/usw. wird über go2rtc übertragen

```yaml
streams:
  aqara1:
    - homekit://...
    - ffmpeg:aqara1#audio=aac#audio=opus  # optional audio transcoding

homekit:
  aqara1:  # same stream ID from streams list
```
