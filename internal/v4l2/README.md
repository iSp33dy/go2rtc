# Video4Linux

[`new in v1.9.9`](https://github.com/AlexxIT/go2rtc/releases/tag/v1.9.9)

Was du über [V4L2](https://en.wikipedia.org/wiki/Video4Linux) wissen solltest:

- V4L2 (Video for Linux API Version 2) funktioniert nur unter Linux
- unterstützt USB-Kameras und andere ähnliche Geräte
- Ein Gerät kann nur gleichzeitig mit einer Software verbunden werden
- Kameras unterstützen eine feste Liste von Formaten, Auflösungen und Bildraten
- Einfache Kameras unterstützen nur RAW-(unkomprimierte) Pixelformate
- Reguläre Kameras unterstützen das MJPEG-Format (Reihe von JPEG-Frames)
- Fortgeschrittene Kameras unterstützen das H264-Format (MSE/MP4, WebRTC-kompatibel)
- Die Verwendung der Formate MJPEG und H264 (sofern die Kamera sie unterstützt) kostet dich keine CPU-Leistung
- Das Transcodieren von RAW in MJPEG oder H264 kostet dich erhebliche CPU-Leistung
- Das H265-(HEVC-)Format wird ebenfalls unterstützt (sofern die Kamera es unterstützt)

Tests zeigen, dass der einfache Keenetic-Router mit MIPS-Prozessor drei MJPEG-Kameras in den folgenden Auflösungen übertragen kann: 1600х1200 + 640х480 + 640х480. Die Bandbreite des USB-Busses reicht für größere Auflösungen nicht mehr aus. Die CPU-Auslastung beträgt nicht mehr als 5%.

Die unterstützten Formate deiner Kamera findest du hier: **Go2rtc > WebUI > Add > V4L2**.

## RAW-Format

Beispiel:

```yaml
streams:
  camera1: v4l2:device?video=/dev/video0&input_format=yuyv422&video_size=1280x720&framerate=10
```

Go2rtc unterstützt das integrierte Transcodieren von RAW in das MJPEG-Format. Dies muss nicht zusätzlich konfiguriert werden.

```
ffplay http://localhost:1984/api/stream.mjpeg?src=camera1
```

**Wichtig.** Du musst das RAW-Format nicht transcodieren, um es über das Netzwerk zu übertragen. Du kannst es im Format `y4m` streamen, das von ffmpeg hervorragend unterstützt wird. Es kostet dich keine CPU-Leistung. Es erfordert jedoch eine hohe Netzwerkbandbreite.

```
ffplay http://localhost:1984/api/stream.y4m?src=camera1
```
