# FFmpeg

Über FFmpeg kannst du jeden Stream, jede Datei oder jedes Gerät abrufen und an go2rtc weitergeben. Die App startet FFmpeg automatisch mit den passenden Argumenten, sobald jemand den Stream ansieht.

- FFmpeg ist für Nutzer von **Docker** und dem **Home Assistant Add-on** vorinstalliert
- Nutzer des **Home Assistant Add-ons** können Dateien aus dem Ordner [/media](https://www.home-assistant.io/more-info/local-media/setup-media/) verwenden

## Konfiguration

Format: `ffmpeg:{input}#{param1}#{param2}#{param3}`. Beispiele:

```yaml
streams:
  # [FILE] all tracks will be copied without transcoding codecs
  file1: ffmpeg:/media/BigBuckBunny.mp4

  # [FILE] video will be transcoded to H264, audio will be skipped
  file2: ffmpeg:/media/BigBuckBunny.mp4#video=h264

  # [FILE] video will be copied, audio will be transcoded to PCMU
  file3: ffmpeg:/media/BigBuckBunny.mp4#video=copy#audio=pcmu

  # [HLS] video will be copied, audio will be skipped
  hls: ffmpeg:https://devstreaming-cdn.apple.com/videos/streaming/examples/bipbop_16x9/gear5/prog_index.m3u8#video=copy

  # [MJPEG] video will be transcoded to H264
  mjpeg: ffmpeg:http://185.97.122.128/cgi-bin/faststream.jpg#video=h264

  # [RTSP] video with rotation, should be transcoded, so select H264
  rotate: ffmpeg:rtsp://12345678@192.168.1.123/av_stream/ch0#video=h264#rotate=90
```

Alle Transcoding-Formate verfügen über [integrierte Vorlagen](ffmpeg.go): `h264`, `h265`, `opus`, `pcmu`, `pcmu/16000`, `pcmu/48000`, `pcma`, `pcma/16000`, `pcma/48000`, `aac`, `aac/16000`.

Du kannst sie aber über die YAML-Konfiguration überschreiben. Du kannst auch eigene Formate zur Konfiguration hinzufügen und sie mit Quellparametern verwenden.

```yaml
ffmpeg:
  bin: ffmpeg  # path to ffmpeg binary
  global: "-hide_banner"
  timeout: 5  # default timeout in seconds for rtsp inputs
  h264: "-codec:v libx264 -g:v 30 -preset:v superfast -tune:v zerolatency -profile:v main -level:v 4.1"
  mycodec: "-any args that supported by ffmpeg..."
  myinput: "-fflags nobuffer -flags low_delay -timeout {timeout} -i {input}"
  myraw: "-ss 00:00:20"
```

- Du kannst den Namen eines go2rtc-Streams als FFmpeg-Eingabe verwenden (z. B. `ffmpeg:camera1#video=h264`)
- Du kannst die Parameter `video` und `audio` mehrfach verwenden (z. B. `#video=copy#audio=copy#audio=pcmu`)
- Du kannst den Parameter `rotate` mit den Werten `90`, `180`, `270` oder `-90` verwenden, wichtig beim Transcoding (z. B. `#video=h264#rotate=90`)
- Du kannst die Parameter `width` und/oder `height` verwenden, wichtig beim Transcoding (z. B. `#video=h264#width=1280`)
- Du kannst `drawtext` verwenden, um einen Zeitstempel hinzuzufügen (z. B. `drawtext=x=2:y=2:fontsize=12:fontcolor=white:box=1:boxcolor=black`)
    - Dies erhöht die CPU-Last des Servers stark, selbst mit Hardwarebeschleunigung
- Du kannst den Parameter `timeout` verwenden, um das RTSP-Eingabe-Timeout in Sekunden festzulegen (z. B. `#timeout=10`)
- Du kannst den Parameter `raw` für beliebige zusätzliche FFmpeg-Argumente verwenden (z. B. `#raw=-vf transpose=1`)
- Du kannst den Parameter `input` verwenden, um die Standard-Eingabevorlage zu überschreiben (z. B. `#input=rtsp/udp` ändert den RTSP-Transport von TCP auf UDP+TCP)
    - Du kannst den rohen Eingabewert verwenden (z. B. `#input=-timeout {timeout} -i {input}`)
    - Du kannst eigene Eingabevorlagen hinzufügen

Mehr dazu unter [Hardwarebeschleunigung](hardware/README.md).

**PS.** Es wird empfohlen, die verfügbare Hardware auf der WebUI-Seite „Add“ zu prüfen.
