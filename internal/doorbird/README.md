# Doorbird

[`new in v1.9.8`](https://github.com/AlexxIT/go2rtc/releases/tag/v1.9.8)

Dieser Quelltyp unterstützt [Doorbird](https://www.doorbird.com/)-Geräte einschließlich MJPEG-Stream, Audiostream sowie Zwei-Wege-Audio.

Es wird empfohlen, in Ihrer Doorbird-Einrichtung einen separaten Benutzer für go2rtc anzulegen. Die Mindestberechtigungen für den Benutzer sind:

- Immer beobachten
- API-Betreiber

## Konfiguration

```yaml
streams:
  doorbird1:
    - rtsp://admin:password@192.168.1.123:8557/mpeg/720p/media.amp  # RTSP stream
    - doorbird://admin:password@192.168.1.123?media=video           # MJPEG stream
    - doorbird://admin:password@192.168.1.123?media=audio           # audio stream
    - doorbird://admin:password@192.168.1.123                       # two-way audio
```
