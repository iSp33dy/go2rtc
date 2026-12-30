# Real-Time Messaging Protocol

Dieses Modul bietet die folgenden Funktionen für das RTMP-Protokoll:

- Streaming-Eingang – [RTMP-Client](#rtmp-client)
- Streaming-Ausgang und Ingest im Format `rtmp` – [RTMP-Server](#rtmp-server)
- Streaming-Ausgang und Ingest im Format `flv` – [FLV-Server](#flv-server)

## RTMP-Client

Sie können einen Stream von einem RTMP-Server beziehen, zum Beispiel [Nginx mit nginx-rtmp-module](https://github.com/arut/nginx-rtmp-module).

### Client-Konfiguration

```yaml
streams:
  rtmp_stream: rtmp://192.168.1.123/live/camera1
```

## RTMP-Server

[`neu in v1.8.0`](https://github.com/AlexxIT/go2rtc/releases/tag/v1.8.0)

Streaming-Ausgang eines Streams im Format `rtmp`:

```shell
ffplay rtmp://localhost:1935/camera1
```

Streaming-Ingest eines Streams im Format `rtmp`:

```shell
ffmpeg -re -i BigBuckBunny.mp4 -c copy -f flv rtmp://localhost:1935/camera1
```

### Server-Konfiguration

Standardmäßig ist der RTMP-Server deaktiviert.

```yaml
rtmp:
  listen: ":1935"  # by default - disabled!
```

## FLV-Server

Streaming-Ausgang im Format `flv`.

```shell
ffplay http://localhost:1984/stream.flv?src=camera1
```

Streaming-Ingest im Format `flv`.

```shell
ffmpeg -re -i BigBuckBunny.mp4 -c copy -f flv http://localhost:1984/api/stream.flv?dst=camera1
```

## Getestete Clients

| Von    | An                              | Kommentar |
|--------|---------------------------------|-----------|
| go2rtc | Reolink RLC-520A fw. v3.1.0.801 | OK        |

**go2rtc.yaml**

```yaml
streams:
  rtmp-reolink1: rtmp://192.168.10.92/bcs/channel0_main.bcs?channel=0&stream=0&user=admin&password=password
  rtmp-reolink2: rtmp://192.168.10.92/bcs/channel0_sub.bcs?channel=0&stream=1&user=admin&password=password
  rtmp-reolink3: rtmp://192.168.10.92/bcs/channel0_ext.bcs?channel=0&stream=1&user=admin&password=password
```

## Getesteter Server

| Von                    | An     | Kommentar           |
|------------------------|--------|---------------------|
| OBS 31.0.2             | go2rtc | OK                  |
| OpenIPC 2.5.03.02-lite | go2rtc | OK                  |
| FFmpeg 6.1             | go2rtc | OK                  |
| GoPro Black 12         | go2rtc | OK, 1080p, 5000kbps |

**go2rtc.yaml**

```yaml
rtmp:
  listen: :1935
streams:
  tmp:
```

**OBS**
 
Einstellungen > Stream:

- Dienst: Benutzerdefiniert
- Server: rtmp://192.168.10.101/tmp
- Stream-Schlüssel: `<empty>`
- Authentifizierung verwenden: `<disabled>`

**OpenIPC**

WebUI > Majestic > Einstellungen > Ausgehend

- Aktivieren
- Adresse: rtmp://192.168.10.101/tmp
- Speichern
- Neustart

**FFmpeg**

```shell
ffmpeg -re -i bbb.mp4 -c copy -f flv rtmp://192.168.10.101/tmp
```

**GoPro**

GoPro Quik > Kamera > Übertragung > Sonstige
