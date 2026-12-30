# Hinweise

go2rtc versucht, Formate, Protokolle und Codecs genauso zu benennen wie in FFmpeg.
Einige Formate und Protokolle unterstützt go2rtc exklusiv. Sie haben kein Äquivalent in FFmpeg.

## Produzenten (Eingabe)

- Der Initiator der Verbindung kann go2rtc sein - **Quellprotokolle**
- Der Initiator der Verbindung kann ein externes Programm sein - **Ingress-Protokolle**
- Codecs können eingehend sein - **Empfänger-Codecs**
- Codecs können ausgehend sein (Zwei-Wege-Audio) - **Sender-Codecs**

| Gruppe      | Format       | Protokolle      | Ingress | Empfänger-Codecs                | Sender-Codecs      | Beispiel      |
|-------------|--------------|-----------------|---------|---------------------------------|---------------------|---------------|
| Geräte      | alsa         | pipe            |         |                                 | pcm                 | `alsa:`       |
| Geräte      | v4l2         | pipe            |         |                                 |                     | `v4l2:`       |
| Dateien     | adts         | http, tcp, pipe | http    | aac                             |                     | `http:`       |
| Dateien     | flv          | http, tcp, pipe | http    | h264, aac                       |                     | `http:`       |
| Dateien     | h264         | http, tcp, pipe | http    | h264                            |                     | `http:`       |
| Dateien     | hevc         | http, tcp, pipe | http    | hevc                            |                     | `http:`       |
| Dateien     | hls          | http            |         | h264, h265, aac, opus           |                     | `http:`       |
| Dateien     | mjpeg        | http, tcp, pipe | http    | mjpeg                           |                     | `http:`       |
| Dateien     | mpegts       | http, tcp, pipe | http    | h264, hevc, aac, opus           |                     | `http:`       |
| Dateien     | wav          | http, tcp, pipe | http    | pcm_alaw, pcm_mulaw             |                     | `http:`       |
| Netz (öff.)  | mpjpeg       | http, tcp, pipe | http    | mjpeg                           |                     | `http:`       |
| Netz (öff.)  | onvif        | rtsp            |         |                                 |                     | `onvif:`      |
| Netz (öff.)  | rtmp         | rtmp            | rtmp    | h264, aac                       |                     | `rtmp:`       |
| Netz (öff.)  | rtsp         | rtsp, ws        | rtsp    | h264, hevc, aac, pcm*, opus     | pcm*, opus          | `rtsp:`       |
| Netz (öff.)  | webrtc*      | webrtc          | webrtc  | h264, pcm_alaw, pcm_mulaw, opus | pcm_alaw, pcm_mulaw | `webrtc:`     |
| Netz (öff.)  | yuv4mpegpipe | http, tcp, pipe | http    | rawvideo                        |                     | `http:`       |
| Netz (priv.) | bubble       | http            |         | h264, hevc, pcm_alaw            |                     | `bubble:`     |
| Netz (priv.) | doorbird     | http            |         |                                 |                     | `doorbird:`   |
| Netz (priv.) | dvrip        | tcp             |         | h264, hevc, pcm_alaw, pcm_mulaw | pcm_alaw            | `dvrip:`      |
| Netz (priv.) | eseecloud    | http            |         |                                 |                     | `eseecloud:`  |
| Netz (priv.) | gopro        | udp             |         | TODO                            |                     | `gopro:`      |
| Netz (priv.) | hass         | webrtc          |         | TODO                            |                     | `hass:`       |
| Netz (priv.) | homekit      | hap             |         | h264, eld*                      |                     | `homekit:`    |
| Netz (priv.) | isapi        | http            |         |                                 | pcm_alaw, pcm_mulaw | `isapi:`      |
| Netz (priv.) | kasa         | http            |         | h264, pcm_mulaw                 |                     | `kasa:`       |
| Netz (priv.) | nest         | rtsp, webrtc    |         | TODO                            |                     | `nest:`       |
| Netz (priv.) | ring         | webrtc          |         |                                 |                     | `ring:`       |
| Netz (priv.) | roborock     | webrtc          |         | h264, opus                      | opus                | `roborock:`   |
| Netz (priv.) | tapo         | http            |         | h264, pcma                      | pcm_alaw            | `tapo:`       |
| Netz (priv.) | tuya         | webrtc          |         |                                 |                     | `tuya:`       |
| Netz (priv.) | vigi         | http            |         |                                 |                     | `vigi:`       |
| Netz (priv.) | webtorrent   | webrtc          | TODO    | TODO                            | TODO                | `webtorrent:` |
| Netz (priv.) | xiaomi*      | cs2, tutk       |         |                                 |                     | `xiaomi:`     |
| Dienste     | flussonic    | ws              |         |                                 |                     | `flussonic:`  |
| Dienste     | ivideon      | ws              |         | h264                            |                     | `ivideon:`    |
| Dienste     | yandex       | webrtc          |         |                                 |                     | `yandex:`     |
| Sonstige    | echo         | *               |         |                                 |                     | `echo:`       |
| Sonstige    | exec         | pipe, rtsp      |         |                                 |                     | `exec:`       |
| Sonstige    | expr         | *               |         |                                 |                     | `expr:`       |
| Sonstige    | ffmpeg       | pipe, rtsp      |         |                                 |                     | `ffmpeg:`     |
| Sonstige    | stdin        | pipe            |         |                                 | pcm_alaw, pcm_mulaw | `stdin:`      |

- **eld** - seltene Variante des AAC-Codecs
- **pcm** - pcm_alaw pcm_mulaw pcm_s16be pcm_s16le
- **webrtc** - webrtc/kinesis, webrtc/openipc, webrtc/milestone, webrtc/wyze, webrtc/whep

## Konsumenten (Ausgabe)

| Format       | Protokoll | Sende-Codecs                    | Empfangs-Codecs           | Beispiel                              |
|--------------|-----------|---------------------------------|---------------------------|---------------------------------------|
| adts         | http      | aac                             |                           | `GET /api/stream.adts`                |
| ascii        | http      | mjpeg                           |                           | `GET /api/stream.ascii`               |
| flv          | http      | h264, aac                       |                           | `GET /api/stream.flv`                 |
| hls/mpegts   | http      | h264, hevc, aac                 |                           | `GET /api/stream.m3u8`                |
| hls/fmp4     | http      | h264, hevc, aac, pcm*, opus     |                           | `GET /api/stream.m3u8?mp4`            |
| homekit      | hap       | h264, opus                      |                           | Apple HomeKit App                     |
| mjpeg        | ws        | mjpeg                           |                           | `{"type":"mjpeg"}` -> `/api/ws`       |
| mpjpeg       | http      | mjpeg                           |                           | `GET /api/stream.mjpeg`               |
| mp4          | http      | h264, hevc, aac, pcm*, opus     |                           | `GET /api/stream.mp4`                 |
| mse/fmp4     | ws        | h264, hevc, aac, pcm*, opus     |                           | `{"type":"mse"}` -> `/api/ws`         |
| mpegts       | http      | h264, hevc, aac                 |                           | `GET /api/stream.ts`                  |
| rtmp         | rtmp      | h264, aac                       |                           | `rtmp://localhost:1935/{stream_name}` |
| rtsp         | rtsp      | h264, hevc, aac, pcm*, opus     |                           | `rtsp://localhost:8554/{stream_name}` |
| webrtc       | webrtc    | h264, pcm_alaw, pcm_mulaw, opus | pcm_alaw, pcm_mulaw, opus | `{"type":"webrtc"}` -> `/api/ws`      |
| yuv4mpegpipe | http      | rawvideo                        |                           | `GET /api/stream.y4m`                 |

- **pcm** - pcm_alaw pcm_mulaw pcm_s16be pcm_s16le

## Momentaufnahmen

| Format | Protokoll | Sende-Codecs | Beispiel              |
|--------|-----------|--------------|-----------------------|
| jpeg   | http      | mjpeg        | `GET /api/frame.jpeg` |
| mp4    | http      | h264,hevc    | `GET /api/frame.mp4`  |

## Entwickler

**Dateibenennung:**

- `pkg/{format}/producer.go` - Produzent für dieses Format (auch bei Backchannel-Unterstützung)
- `pkg/{format}/consumer.go` - Konsument für dieses Format
- `pkg/{format}/backchannel.go` - Produzent mit ausschließlich Backchannel-Funktion

**Module erwähnen:**

- [`main.go`](../main.go)
- [`README.md`](../README.md)
- [`internal/README.md`](../internal/README.md)
- [`website/.vitepress/config.js`](../website/.vitepress/config.js)
- [`website/api/openapi.yaml`](../website/api/openapi.yaml)
- [`www/schema.json`](../www/schema.json)

## Nützliche Links

- https://www.wowza.com/blog/streaming-protocols
- https://vimeo.com/blog/post/rtmp-stream/
- https://sanjeev-pandey.medium.com/understanding-the-mpeg-4-moov-atom-pseudo-streaming-in-mp4-93935e1b9e9a
- [Von Android unterstützte Medienformate](https://developer.android.com/guide/topics/media/media-formats)
- [THEOplayer](https://www.theoplayer.com/test-your-stream-hls-dash-hesp)
- [So generiert man DTS/PTS](https://www.ramugedia.com/how-generate-dts-pts-from-elementary-stream)
