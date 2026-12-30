# Real Time Streaming Protocol

Dieses Modul bietet die folgenden Funktionen für das RTSP-Protokoll:

 - Streaming-Eingang – [RTSP-Client](#rtsp-client)
 - Streaming-Ausgang – [RTSP-Server](#rtsp-server)
 - [Streaming-Ingest](#streaming-ingest)
 - [Zweiwege-Audio](#zweiwege-audio)

## RTSP-Client

### Konfiguration

```yaml
streams:
  sonoff_camera: rtsp://rtsp:12345678@192.168.1.123/av_stream/ch0
  dahua_camera:
    - rtsp://admin:password@192.168.1.123/cam/realmonitor?channel=1&subtype=0&unicast=true&proto=Onvif
    - rtsp://admin:password@192.168.1.123/cam/realmonitor?channel=1&subtype=1#backchannel=0
  amcrest_doorbell:
    - rtsp://username:password@192.168.1.123:554/cam/realmonitor?channel=1&subtype=0#backchannel=0
  unifi_camera: rtspx://192.168.1.123:7441/fD6ouM72bWoFijxK
  glichy_camera: ffmpeg:rtsp://username:password@192.168.1.123/live/ch00_1 
```

### Empfehlungen

- Nutzer der **Amcrest Doorbell** möchten möglicherweise Zweiwege-Audio deaktivieren, da bei einem aktiven Stream die Türklingel nicht funktioniert. Sie müssen `#backchannel=0` am Ende Ihres RTSP-Links in der YAML-Konfigurationsdatei hinzufügen
- Nutzer der **Dahua Doorbell** möchten möglicherweise den [Audio-Codec](https://github.com/AlexxIT/go2rtc/issues/49#issuecomment-2127107379) für korrektes Zweiwege-Audio ändern. Achten Sie darauf, den Backchannel nicht mehrfach anzufordern, indem Sie `#backchannel=0` zu anderen Stream-Quellen derselben Türklingel hinzufügen. `unicast=true&proto=Onvif` wird für Zweiwege-Audio bevorzugt, da die Türklingel dadurch mehrere Codecs für das eingehende Audio akzeptiert
- Nutzer von **Reolink** möchten das RTSP-Protokoll möglicherweise gar nicht verwenden; einige Kameramodelle haben eine sehr schlechte, unbrauchbare Stream-Implementierung
- Nutzer von **Ubiquiti UniFi** möchten möglicherweise die HTTPS-Verifizierung deaktivieren. Verwenden Sie das Präfix `rtspx://` statt `rtsps://`. Und verwenden Sie nicht das `?enableSrtp`-[Suffix](https://github.com/AlexxIT/go2rtc/issues/81)
- Nutzer von **TP-Link Tapo** können Anmeldename und Passwort weglassen, da go2rtc die Anmeldung [ohne diese](https://drmnsamoliu.github.io/video.html) unterstützt
- Wenn Ihre Kamera zwei RTSP-Links hat, können Sie beide als Quellen hinzufügen. Dies ist nützlich, wenn Streams unterschiedliche Codecs haben, zum Beispiel AAC-Audio im Hauptstream und PCMU/PCMA-Audio im zweiten Stream
- Wenn der Stream Ihrer Kamera fehlerhaft ist, versuchen Sie es mit der [ffmpeg-Quelle](../ffmpeg/README.md). Sie verursacht keine CPU-Last, wenn Sie keine Transkodierung verwenden
- Wenn der Stream Ihrer Kamera sehr fehlerhaft ist, versuchen Sie es mit Transkodierung über die [ffmpeg-Quelle](../ffmpeg/README.md)

### Weitere Optionen

Format: `rtsp...#{param1}#{param2}#{param3}`

- Benutzerdefinierten Timeout hinzufügen: `#timeout=30` (in Sekunden)
- Audio ignorieren – `#media=video` oder Video ignorieren – `#media=audio`
- Zweiwege-Audio-API ignorieren – `#backchannel=0` – wichtig für einige fehlerhafte Kameras
- WebSocket-Transport verwenden – `#transport=ws...`

### RTSP über WebSocket

```yaml
streams:
  # WebSocket with authorization, RTSP - without
  axis-rtsp-ws:  rtsp://192.168.1.123:4567/axis-media/media.amp?overview=0&camera=1&resolution=1280x720&videoframeskipmode=empty&Axis-Orig-Sw=true#transport=ws://user:pass@192.168.1.123:4567/rtsp-over-websocket
  # WebSocket without authorization, RTSP - with
  dahua-rtsp-ws: rtsp://user:pass@192.168.1.123/cam/realmonitor?channel=1&subtype=1&proto=Private3#transport=ws://192.168.1.123/rtspoverwebsocket
```

## RTSP-Server

Sie können jeden Stream als RTSP-Stream beziehen: `rtsp://192.168.1.123:8554/{stream_name}`

Sie können einen externen Passwortschutz für Ihre RTSP-Streams aktivieren. Der Passwortschutz ist für localhost-Aufrufe immer deaktiviert (z. B. FFmpeg oder Home Assistant auf demselben Server).

### Konfiguration

```yaml
rtsp:
  listen: ":8554"    # RTSP Server TCP port, default - 8554
  username: "admin"  # optional, default - disabled
  password: "pass"   # optional, default - disabled
  default_query: "video&audio"  # optional, default codecs filters 
```

Standardmäßig liefert go2rtc einen RTSP-Stream mit nur einem ersten Video und nur einem ersten Audio. Sie können dies mit der Einstellung `default_query` ändern:

- `default_query: "mp4"` – MP4-kompatible Codecs (H264, H265, AAC)
- `default_query: "video=all&audio=all"` – alle Tracks aus allen Quellen (nicht alle Player können damit umgehen)
- `default_query: "video=h264,h265"` – nur ein Video-Track (H264 oder H265)
- `default_query: "video&audio=all"` – nur ein erstes beliebiges Video und alle Audios als separate Tracks

Mehr zu [Codec-Filtern](../../README.md#codec-filter).

## Streaming-Ingest

```shell
ffmpeg -re -i BigBuckBunny.mp4 -c copy -rtsp_transport tcp -f rtsp rtsp://localhost:8554/camera1
```

## Zweiwege-Audio

Vor dem Kauf ist es schwierig zu verstehen, ob die Kamera Zweiwege-Audio über das RTSP-Protokoll unterstützt oder nicht. Dies wird in der Regel nicht in der Kamerabeschreibung erwähnt. Sie können es nur durch das Lesen von Rezensionen echter Käufer herausfinden.

Eine Kamera gilt als Zweiwege-Audio-fähig, wenn sie das ONVIF-Profile-T-Protokoll unterstützt. In der Realität ist dies jedoch nicht immer der Fall. Und das ONVIF-Protokoll hat keinen Zusammenhang mit der RTSP-Implementierung der Kamera.

In go2rtc können Sie über WebUI > Stream-Probe herausfinden, ob die Kamera Zweiwege-Audio unterstützt.
