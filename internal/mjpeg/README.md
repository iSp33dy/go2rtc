# Motion JPEG

- Dieses Modul kann Streams im MJPEG-Format bereitstellen und empfangen.
- Dieses Modul ist auch für den Empfang von Snapshots im JPEG-Format zuständig.
- Dieses Modul unterstützt außerdem das Streaming auf die Serverkonsole (Terminal) im Format **animierte ASCII-Kunst**.

## MJPEG-Client

**Wichtig.** Für einen Stream im MJPEG-Format MUSS Ihre Quelle den MJPEG-Codec enthalten. Wenn Ihr Stream den MJPEG-Codec enthält, können Sie über die API einen **MJPEG-Stream** oder **JPEG-Snapshots** beziehen.

Sie können einen MJPEG-Stream auf verschiedene Arten beziehen:

- Einige Kameras unterstützen den MJPEG-Codec innerhalb eines [RTSP-Streams](../rtsp/README.md) (z. B. der zweite Stream bei Dahua-Kameras)
- Einige Kameras haben einen HTTP-Link mit [MJPEG-Stream](../http/README.md)
- Einige Kameras haben einen HTTP-Link mit Snapshots – go2rtc kann sie in einen [MJPEG-Stream](../http/README.md) umwandeln
- Sie können einen H264/H265-Stream Ihrer Kamera über die [FFmpeg-Integration](../ffmpeg/README.md) umwandeln

Mit diesem Beispiel hat Ihr Stream sowohl H264- als auch MJPEG-Codecs:

```yaml
streams:
  camera1:
    - rtsp://rtsp:12345678@192.168.1.123/av_stream/ch0
    - ffmpeg:camera1#video=mjpeg
```

## MJPEG-Server

### mpjpeg

Einen Stream im [MJPEG](https://en.wikipedia.org/wiki/Motion_JPEG)-Format ausgeben. In [FFmpeg](https://ffmpeg.org/) heißt dieses Format `mpjpeg`, weil es HTTP-Header enthält.

```
ffplay http://192.168.1.123:1984/api/stream.mjpeg?src=camera1
```

### jpeg

Empfang eines JPEG-Snapshots.

```
curl http://192.168.1.123:1984/api/frame.jpeg?src=camera1
```

- Sie können die Parameter `width`/`w` und/oder `height`/`h` verwenden.
- Sie können den Parameter `rotate` mit den Werten `90`, `180`, `270` oder `-90` verwenden.
- Sie können den Parameter `hardware`/`hw` verwenden, [mehr dazu](https://github.com/AlexxIT/go2rtc/wiki/Hardware-acceleration).
- Sie können den Parameter `cache` (`1m`, `10s` usw.) verwenden, um einen zwischengespeicherten Snapshot zu erhalten.
  - Der Snapshot wird nur zwischengespeichert, wenn er mit dem Parameter `cache` angefordert wird.
  - Ein zwischengespeicherter Snapshot wird verwendet, wenn sein Alter nicht größer ist als die im Parameter `cache` angegebene Zeit.
  - Der Parameter `cache` prüft nicht die Bildabmessungen aus dem Cache und jene aus der Abfrage.

### ascii

Stream als ASCII im Terminal. Dieses Format dient nur der Unterhaltung. Sie können vor Ihren Freunden angeben, dass Sie Kameras sogar auf die Serverkonsole ohne GUI streamen können.

[![](https://img.youtube.com/vi/sHj_3h_sX7M/mqdefault.jpg)](https://www.youtube.com/watch?v=sHj_3h_sX7M)

> Das Demo-Video zeigt eine Kombination mehrerer Einstellungen für dieses Format mit hinzugefügtem Audio. Natürlich unterstützt das Format Audio nicht ohne weiteres.

**Tipps**

- Diese Funktion funktioniert nur mit dem MJPEG-Codec (verwenden Sie Transkodierung)
- Wählen Sie eine niedrige Bildrate (FPS)
- Wählen Sie Breite und Höhe passend zu Ihrem Terminal
- Verschiedene Terminals unterstützen unterschiedliche Anzahlen von Farben (8, 256, rgb)
- URL-kodieren Sie den Parameter `text`
- Sie können jede Kamera oder Datei von der Festplatte streamen

**go2rtc.yaml** – Transkodierung zu MJPEG, Terminalgröße – 210x59 (16/9), fps – 10

```yaml
streams:
  gamazda: ffmpeg:gamazda.mp4#video=mjpeg#hardware#width=210#height=59#raw=-r 10
```

**API-Parameter**

- `color` – Vordergrundfarbe, Werte: leer, `8`, `256`, `rgb`, [SGR](https://en.wikipedia.org/wiki/ANSI_escape_code)
  - Beispiel: `30` (schwarz), `37` (weiß), `38;5;226` (gelb)
- `back` – Hintergrundfarbe, Werte: leer, `8`, `256`, `rgb`, [SGR](https://en.wikipedia.org/wiki/ANSI_escape_code)
  - Beispiel: `40` (schwarz), `47` (weiß), `48;5;226` (gelb)
- `text` – Zeichensatz, Werte: leer, ein Zeichen, `block`, Liste von Zeichen (in der Reihenfolge der Helligkeit)
  - Beispiel: `%20` (Leerzeichen), `block` (Schlüsselwort für Blockelemente), `ox` (zwei Zeichen)

**Beispiele**

```bash
% curl "http://192.168.1.123:1984/api/stream.ascii?src=gamazda"
% curl "http://192.168.1.123:1984/api/stream.ascii?src=gamazda&color=256"
% curl "http://192.168.1.123:1984/api/stream.ascii?src=gamazda&back=256&text=%20"
% curl "http://192.168.1.123:1984/api/stream.ascii?src=gamazda&back=8&text=%20%20"
% curl "http://192.168.1.123:1984/api/stream.ascii?src=gamazda&text=helloworld"
```

### yuv4mpegpipe

Rohdaten-[YUV](https://en.wikipedia.org/wiki/Y%E2%80%B2UV)-Framestream mit [YUV4MPEG](https://manned.org/yuv4mpeg)-Header.

```
ffplay http://192.168.1.123:1984/api/stream.y4m?src=camera1
```

## Streaming-Ingest

```shell
ffmpeg -re -i BigBuckBunny.mp4 -c mjpeg -f mpjpeg http://localhost:1984/api/stream.mjpeg?dst=camera1
```
