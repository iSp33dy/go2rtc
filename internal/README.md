# Module

go2rtc versucht, Formate, Protokolle und Codecs genauso zu benennen wie in FFmpeg.
Einige Formate und Protokolle unterstützt go2rtc exklusiv. Sie haben kein Äquivalent in FFmpeg.

- Die Module [`echo`], [`expr`], [`hass`] und [`onvif`] erhalten einen Link zu einem Stream. Sie kennen das Protokoll nicht im Voraus.
- Die Module [`exec`] und [`ffmpeg`] unterstützen viele Formate. Sie sind identisch mit dem Modul [`http`].
- Die Module [`api`], [`app`], [`debug`], [`ngrok`], [`pinggy`], [`srtp`], [`streams`] sind unterstützende Module.

**Module** implementieren Kommunikations-APIs: Autorisierung, Verschlüsselung, Befehlssatz, Struktur der Medienpakete.

**Formate** beschreiben die Struktur der übertragenen Daten.

**Protokolle** implementieren den Transport für die Datenübertragung.

| Modul          | Formate         | Protokolle       | Eingabe | Ausgabe | Ingest | Zweiwege |
|----------------|-----------------|------------------|---------|---------|--------|----------|
| [`alsa`]       | `pcm`           | `ioctl`          | ja      |         |        |          |
| [`bubble`]     | -               | `http`           | ja      |         |        |          |
| [`doorbird`]   | `mulaw`         | `http`           | ja      |         |        | ja       |
| [`dvrip`]      | -               | `tcp`            | ja      |         |        | ja       |
| [`echo`]       | *               | *                | ja      |         |        |          |
| [`eseecloud`]  | `rtp`           | `http`           | ja      |         |        |          |
| [`exec`]       | *               | `pipe`, `rtsp`   | ja      |         |        | ja       |
| [`expr`]       | *               | *                | ja      |         |        |          |
| [`ffmpeg`]     | *               | `pipe`, `rtsp`   | ja      |         |        |          |
| [`flussonic`]  | `mp4`           | `ws`             | ja      |         |        |          |
| [`gopro`]      | `mpegts`        | `udp`            | ja      |         |        |          |
| [`hass`]       | *               | *                | ja      |         |        |          |
| [`hls`]        | `mpegts`, `mp4` | `http`           |         | ja      |        |          |
| [`homekit`]    | `srtp`          | `hap`            | ja      | ja      |        | nein     |
| [`http`]       | `adts`          | `http`, `tcp`    | ja      |         |        |          |
| [`http`]       | `flv`           | `http`, `tcp`    | ja      |         |        |          |
| [`http`]       | `h264`          | `http`, `tcp`    | ja      |         |        |          |
| [`http`]       | `hevc`          | `http`, `tcp`    | ja      |         |        |          |
| [`http`]       | `hls`           | `http`, `tcp`    | ja      |         |        |          |
| [`http`]       | `mjpeg`         | `http`, `tcp`    | ja      |         |        |          |
| [`http`]       | `mpjpeg`        | `http`           | ja      |         |        |          |
| [`http`]       | `mpegts`        | `http`, `tcp`    | ja      |         |        |          |
| [`http`]       | `wav`           | `http`, `tcp`    | ja      |         |        |          |
| [`http`]       | `yuv4mpegpipe`  | `http`, `tcp`    | ja      |         |        |          |
| [`isapi`]      | `alaw`, `mulaw` | `http`           |         |         |        | ja       |
| [`ivideon`]    | `mp4`           | `ws`             | ja      |         |        |          |
| [`kasa`]       | `h264`, `mulaw` | `http`           | ja      |         |        |          |
| [`mjpeg`]      | `ascii`         | `http`           |         | ja      |        |          |
| [`mjpeg`]      | `jpeg`          | `http`           |         | ja      |        |          |
| [`mjpeg`]      | `mpjpeg`        | `http`           |         | ja      | ja     |          |
| [`mjpeg`]      | `yuv4mpegpipe`  | `http`           |         | ja      |        |          |
| [`mp4`]        | `mp4`           | `http`, `ws`     |         | ja      |        |          |
| [`mpeg`]       | `adts`          | `http`           |         | ja      |        |          |
| [`mpeg`]       | `mpegts`        | `http`           |         | ja      | ja     |          |
| [`multitrans`] | `rtp`           | `tcp`            |         |         |        | ja       |
| [`nest`]       | `srtp`          | `rtsp`, `webrtc` | ja      |         |        | nein     |
| [`onvif`]      | `rtp`           | *                | ja      | ja      |        |          |
| [`ring`]       | `srtp`          | `webrtc`         | ja      |         |        | ja       |
| [`roborock`]   | `srtp`          | `webrtc`         | ja      |         |        | ja       |
| [`rtmp`]       | `flv`           | `rtmp`           | ja      | ja      | ja     |          |
| [`rtmp`]       | `flv`           | `http`           |         | ja      | ja     |          |
| [`rtsp`]       | `rtsp`          | `rtsp`           | ja      | ja      | ja     | ja       |
| [`tapo`]       | `mpegts`        | `http`           | ja      |         |        | ja       |
| [`tuya`]       | `srtp`          | `webrtc`         | ja      |         |        | ja       |
| [`v4l2`]       | `rawvideo`      | `ioctl`          | ja      |         |        |          |
| [`webrtc`]     | `srtp`          | `webrtc`         | ja      | ja      | ja     | ja       |
| [`webtorrent`] | `srtp`          | `webrtc`         | ja      | ja      |        |          |
| [`wyoming`]    | `pcm`           | `tcp`            |         | ja      |        |          |
| [`wyze`]       | -               | `tutk`           | ja      |         |        | ja       |
| [`xiaomi`]     | -               | `cs2`, `tutk`    | ja      |         |        | ja       |
| [`yandex`]     | `srtp`          | `webrtc`         | ja      |         |        |          |

[`alsa`]: alsa/README.md
[`api`]: api/README.md
[`app`]: app/README.md
[`bubble`]: bubble/README.md
[`debug`]: debug/README.md
[`doorbird`]: doorbird/README.md
[`dvrip`]: dvrip/README.md
[`echo`]: echo/README.md
[`eseecloud`]: eseecloud/README.md
[`exec`]: exec/README.md
[`expr`]: expr/README.md
[`ffmpeg`]: ffmpeg/README.md
[`flussonic`]: flussonic/README.md
[`gopro`]: gopro/README.md
[`hass`]: hass/README.md
[`hls`]: hls/README.md
[`homekit`]: homekit/README.md
[`http`]: http/README.md
[`isapi`]: isapi/README.md
[`ivideon`]: ivideon/README.md
[`kasa`]: kasa/README.md
[`mjpeg`]: mjpeg/README.md
[`mp4`]: mp4/README.md
[`mpeg`]: mpeg/README.md
[`multitrans`]: multitrans/README.md
[`nest`]: nest/README.md
[`ngrok`]: ngrok/README.md
[`onvif`]: onvif/README.md
[`pinggy`]: pinggy/README.md
[`ring`]: ring/README.md
[`roborock`]: roborock/README.md
[`rtmp`]: rtmp/README.md
[`rtsp`]: rtsp/README.md
[`srtp`]: srtp/README.md
[`streams`]: streams/README.md
[`tapo`]: tapo/README.md
[`tuya`]: tuya/README.md
[`v4l2`]: v4l2/README.md
[`webrtc`]: webrtc/README.md
[`webtorrent`]: webtorrent/README.md
[`wyoming`]: wyze/README.md
[`wyze`]: wyze/README.md
[`xiaomi`]: xiaomi/README.md
[`yandex`]: yandex/README.md
