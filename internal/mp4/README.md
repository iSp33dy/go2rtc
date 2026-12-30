# MP4

Dieses Modul bietet mehrere Funktionen:

1. MSE-Stream (fMP4 über WebSocket)
2. Kamera-Snapshots im MP4-Format (Einzelbild), können an [Telegram](#snapshot-an-telegram) gesendet werden
3. HTTP-Progressive-Streaming (MP4-Dateistream) – schlechtes Format für Streaming wegen hoher Startverzögerung. Dieses Format funktioniert nicht in allen Safari-Browsern, aber go2rtc leitet es in diesem Fall automatisch zu HLS/fMP4 um.

## API-Beispiele

- MP4-Snapshot: `http://192.168.1.123:1984/api/frame.mp4?src=camera1` (H264, H265)
- MP4-Stream: `http://192.168.1.123:1984/api/stream.mp4?src=camera1` (H264, H265, AAC)
- MP4-Datei: `http://192.168.1.123:1984/api/stream.mp4?src=camera1` (H264, H265*, AAC, OPUS, MP3, PCMA, PCMU, PCM)
    - Sie können die Parameter `mp4`, `mp4=flac` und `mp4=all` für Codec-Filter verwenden
    - Sie können den Parameter `duration` in Sekunden verwenden (z. B. `duration=15`)
    - Sie können den Parameter `filename` verwenden (z. B. `filename=record.mp4`)
    - Sie können den Parameter `rotate` mit den Werten `90`, `180` oder `270` verwenden
    - Sie können den Parameter `scale` mit positiven ganzzahligen Werten verwenden (z. B. `scale=4:3`)

Mehr zu [Codec-Filtern](../../README.md#codec-filter).

**PS.** Die Parameter zum Drehen und Skalieren verwenden keine Transkodierung und ändern das Video über Metadaten.

## Snapshot an Telegram

Dieses Beispiel gilt für die Home-Assistant-[Telegram-Bot](https://www.home-assistant.io/integrations/telegram_bot/)-Integration.

- Ändern Sie `url` auf Ihre go2rtc-Web-API (`http://localhost:1984/` für die meisten Nutzer)
- Ändern Sie `target` auf Ihre Telegram-Chat-ID (Liste wird unterstützt)
- Ändern Sie `src=camera1` auf Ihren Stream-Namen aus der go2rtc-Konfiguration

**Wichtig.** Der Snapshot ist für die meisten Kameras und viele Quellen nahezu sofort verfügbar, außer bei der Quelle `ffmpeg`. Denn es dauert lange, bis ffmpeg mit dem Streaming von Video beginnt, selbst wenn Sie `#video=copy` verwenden. Auch bei Kameras, die den Stream nicht mit einem Keyframe beginnen, kann es zu Verzögerungen kommen.

### Snapshot von H264- oder H265-Kamera

```yaml
service: telegram_bot.send_video
data:
  url: http://localhost:1984/api/frame.mp4?src=camera1
  target: 123456789
```

### Aufnahme von H264- oder H265-Kamera

Aufnahme ab dem Dienstaufruf in die Zukunft. Unterstützt kein Loopback.

- `mp4=flac` – fügt Unterstützung für die PCM-Audiofamilie hinzu
- `filename=record.mp4` – legt den Namen für die heruntergeladene Datei fest

```yaml
service: telegram_bot.send_video
data:
  url: http://localhost:1984/api/stream.mp4?src=camera1&mp4=flac&duration=5&filename=record.mp4  # duration in seconds
  target: 123456789
```

### Snapshot von JPEG- oder MJPEG-Kamera

Dieses Beispiel funktioniert über das [mjpeg](../mjpeg/README.md)-Modul.

```yaml
service: telegram_bot.send_photo
data:
  url: http://localhost:1984/api/frame.jpeg?src=camera1
  target: 123456789
```
