# Wyze

[`new in v1.9.14`](https://github.com/AlexxIT/go2rtc/releases/tag/v1.9.14) von [@seydx](https://github.com/seydx)

Diese Quelle ermöglicht das Streamen von [Wyze](https://wyze.com/)-Kameras über das native P2P-Protokoll, ohne die Wyze-App oder das SDK.

**Wichtig:**

1. **Erfordert ein Wyze-Konto**. Du musst dich einmal über die WebUI anmelden, um deine Kameras zu laden.
2. **Erfordert Firmware mit DTLS**. Nur Kameras mit DTLS-fähiger Firmware werden unterstützt.
3. Internetzugang wird nur benötigt, wenn du Kameras aus deinem Konto lädst. Danach findet das gesamte Streaming lokal über P2P statt.
4. Die Verbindung zur Kamera erfolgt nur lokal (direktes P2P zur Kamera-IP).

**Funktionen:**

- Unterstützung für die Videocodecs H.264 und H.265
- Unterstützung für die Audiocodecs AAC, G.711, PCM und Opus
- Unterstützung für Zweiwege-Audio (Intercom)
- Umschalten der Auflösung (HD/SD)

## Einrichtung

1. Hol dir deinen API-Key vom [Wyze Developer Portal](https://support.wyze.com/hc/en-us/articles/16129834216731)
2. Gehe zu go2rtc WebUI > Add > Wyze
3. Gib deine API-ID, deinen API-Key, deine E-Mail-Adresse und dein Passwort ein
4. Wähle die hinzuzufügenden Kameras aus - die Stream-URLs werden automatisch erzeugt

**Beispielkonfiguration**

```yaml
wyze:
  user@email.com:
    api_id: "your-api-id"
    api_key: "your-api-key"
    password: "yourpassword"    # or MD5 triple-hash with "md5:" prefix

streams:
  wyze_cam: wyze://192.168.1.123?uid=WYZEUID1234567890AB&enr=xxx&mac=AABBCCDDEEFF&model=HL_CAM4&dtls=true
```

## Stream-URL-Format

Die Stream-URL wird automatisch erzeugt, wenn du Kameras über die WebUI hinzufügst:

```
wyze://[IP]?uid=[P2P_ID]&enr=[ENR]&mac=[MAC]&model=[MODEL]&subtype=[hd|sd]&dtls=true
```

| Parameter | Beschreibung                                    |
|-----------|-------------------------------------------------|
| `IP`      | Lokale IP-Adresse der Kamera                    |
| `uid`     | P2P-Kennung (20 Zeichen)                        |
| `enr`     | Verschlüsselungsschlüssel für DTLS              |
| `mac`     | MAC-Adresse des Geräts                          |
| `model`   | Kameramodell (z. B. HL_CAM4)                    |
| `dtls`    | DTLS-Verschlüsselung aktivieren (Standard: true) |
| `subtype` | Kameraauflösung: `hd` oder `sd` (Standard: `hd`) |

## Konfiguration

### Auflösung

Du kannst die Auflösung der Kamera mit dem Parameter `subtype` ändern:

```yaml
streams:
  wyze_hd: wyze://...&subtype=hd
  wyze_sd: wyze://...&subtype=sd
```

### Zweiwege-Audio

Zweiwege-Audio (Intercom) wird automatisch unterstützt. Wenn ein Consumer Audio an den Stream sendet, wird es an den Lautsprecher der Kamera übertragen.

## Kamerakompatibilität

| Name                        | Modell         | Firmware     | Protokoll | Verschlüsselung | Codecs     |
|-----------------------------|----------------|--------------|-----------|-----------------|------------|
| Wyze Cam v4                 | HL_CAM4        | 4.52.9.4188  | TUTK      | TransCode       | h264, aac  |
|                             |                | 4.52.9.5332  | TUTK      | HMAC-SHA1       | h264, aac  |
| Wyze Cam v3 Pro             |                |              | TUTK      |                 |            |
| Wyze Cam v3                 | WYZE_CAKP2JFUS | 4.36.14.3497 | TUTK      | TransCode       | h264, pcm  |
| Wyze Cam v2                 | WYZEC1-JZ      | 4.9.9.3006   | TUTK      | TransCode       | h264, pcmu |
| Wyze Cam v1                 |                |              | TUTK      |                 |            |
| Wyze Cam Pan v4             |                |              | Gwell*    |                 |            |
| Wyze Cam Pan v3             |                |              | TUTK      |                 |            |
| Wyze Cam Pan v2             |                |              | TUTK      |                 |            |
| Wyze Cam Pan v1             |                |              | TUTK      |                 |            |
| Wyze Cam OG                 |                |              | Gwell*    |                 |            |
| Wyze Cam OG Telephoto       |                |              | Gwell*    |                 |            |
| Wyze Cam OG (2025)          |                |              | Gwell*    |                 |            |
| Wyze Cam Outdoor v2         |                |              | TUTK      |                 |            |
| Wyze Cam Outdoor v1         |                |              | TUTK      |                 |            |
| Wyze Cam Floodlight Pro     |                |              | ?         |                 |            |
| Wyze Cam Floodlight v2      |                |              | TUTK      |                 |            |
| Wyze Cam Floodlight         |                |              | TUTK      |                 |            |
| Wyze Video Doorbell v2      | HL_DB2         | 4.51.3.4992  | TUTK      | TransCode       | h264, pcm  |
| Wyze Video Doorbell v1      |                |              | TUTK      |                 |            |
| Wyze Video Doorbell Pro     |                |              | ?         |                 |            |
| Wyze Battery Video Doorbell |                |              | ?         |                 |            |
| Wyze Duo Cam Doorbell       |                |              | ?         |                 |            |
| Wyze Battery Cam Pro        |                |              | ?         |                 |            |
| Wyze Solar Cam Pan          |                |              | ?         |                 |            |
| Wyze Duo Cam Pan            |                |              | ?         |                 |            |
| Wyze Window Cam             |                |              | ?         |                 |            |
| Wyze Bulb Cam               |                |              | ?         |                 |            |

_* Gwell-basierte Protokolle werden noch nicht unterstützt._
