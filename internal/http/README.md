# HTTP

Diese Quelle unterstützt den Empfang eines Streams über einen HTTP-Link.

Sie kann das Quellformat anhand des HTTP-Headers `Content-Type` bestimmen:

- **HTTP-JPEG** (`image/jpeg`) - Kamera-Snapshot-Link, kann von go2rtc in einen MJPEG-Stream umgewandelt werden
- **HTTP-MJPEG** (`multipart/x-mixed-replace`) - Eine fortlaufende Folge von JPEG-Frames (mit HTTP-Headern).
- **HLS** (`application/vnd.apple.mpegurl`) - Ein beliebtes [HTTP Live Streaming](https://en.wikipedia.org/wiki/HTTP_Live_Streaming)-Format (HLS), das nicht für die Echtzeit-Übertragung von Medien konzipiert ist.

> [!WARNING]
> Das HLS-Format ist nicht für Echtzeit konzipiert und wird nur recht schlecht unterstützt. Es wird empfohlen, es über die ffmpeg-Quelle mit aktiviertem Puffern (standardmäßig deaktiviert) zu verwenden.

## TCP

Die Quelle unterstützt auch HTTP- und TCP-Streams mit automatischer Erkennung verschiedener Formate:

- `adts` - Audiostream im [AAC](https://en.wikipedia.org/wiki/Advanced_Audio_Coding)-Codec mit Audio Data Transport Stream (ADTS)-Headern.
- `flv` - Das ältere, aber noch immer verwendete [Flash Video](https://en.wikipedia.org/wiki/Flash_Video)-Format.
- `h264` - AVC/H.264-Bitstream.
- `hevc` - HEVC/H.265-Bitstream.
- `mjpeg` - Eine fortlaufende Folge von JPEG-Frames (ohne HTTP-Header).
- `mpegts` - Das ältere [MPEG-Transportstream](https://en.wikipedia.org/wiki/MPEG_transport_stream)-Format.
- `wav` - Audiostream im [WAV](https://en.wikipedia.org/wiki/WAV)-Format.
- `yuv4mpegpipe` - Roher YUV-Frame-Stream mit YUV4MPEG-Header.

## Konfiguration

```yaml
streams:
  # [HTTP-FLV] stream in video/x-flv format
  http_flv: http://192.168.1.123:20880/api/camera/stream/780900131155/657617
  
  # [JPEG] snapshots from Dahua camera, will be converted to MJPEG stream
  dahua_snap: http://admin:password@192.168.1.123/cgi-bin/snapshot.cgi?channel=1

  # [MJPEG] stream will be proxied without modification
  http_mjpeg: https://mjpeg.sanford.io/count.mjpeg

  # [MJPEG or H.264/H.265 bitstream or MPEG-TS]
  tcp_magic: tcp://192.168.1.123:12345

  # Add custom header
  custom_header: "https://mjpeg.sanford.io/count.mjpeg#header=Authorization: Bearer XXX"
```

**PS.** Die Dahua-Kamera hat einen Fehler: Wenn du für den zweiten RTSP-Stream den MJPEG-Codec auswählst, funktioniert der Snapshot nicht.
