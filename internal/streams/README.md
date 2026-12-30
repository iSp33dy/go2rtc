# Streams

Dieses Kernmodul ist für die Verwaltung der Stream-Liste zuständig.

## Stream an die Kamera

[`neu in v1.3.0`](https://github.com/AlexxIT/go2rtc/releases/tag/v1.3.0)

go2rtc unterstützt das Abspielen von Audiodateien (z. B. Musik oder [TTS](https://www.home-assistant.io/integrations/#text-to-speech)) und Live-Streams (z. B. Radio) auf Kameras mit [Zweiwege-Audio](../../README.md#zwei-wege-audio)-Unterstützung.

API-Beispiel:

```text
POST http://localhost:1984/api/streams?dst=camera1&src=ffmpeg:http://example.com/song.mp3#audio=pcma#input=file
```

- Sie können streamen: lokale Dateien, Webdateien, Live-Streams oder jedes Format, das von FFmpeg unterstützt wird
- Für die Transkodierung von Audio in einen Codec, den Ihre Kamera unterstützt, sollten Sie die [ffmpeg-Quelle](../ffmpeg/README.md) verwenden
- Sie können die Kameracodecs auf der Info-Seite der go2rtc-WebUI prüfen, während der Stream aktiv ist
- Einige Kameras unterstützen nur den Codec `PCMA/8000` in niedriger Qualität (z. B. [Tapo](../tapo/README.md))
- Es wird empfohlen, Formate höherer Qualität zu wählen, wenn Ihre Kamera sie unterstützt (z. B. `PCMA/48000` für einige Dahua-Kameras)
- Wenn Sie Dateien über einen `http`-Link abspielen, müssen Sie die Parameter `#input=file` für die Transkodierung hinzufügen, damit die Datei transkodiert und in Echtzeit abgespielt wird
- Wenn Sie Live-Streams abspielen, sollten Sie den Parameter `#input` weglassen, da sie bereits in Echtzeit vorliegen
- Sie können die aktive Wiedergabe stoppen, indem Sie die API mit dem leeren Parameter `src` aufrufen
- Während des Streamings sehen Sie auf der Info-Seite der go2rtc-WebUI einen aktiven Producer und einen aktiven Consumer

## Stream veröffentlichen

[`neu in v1.8.0`](https://github.com/AlexxIT/go2rtc/releases/tag/v1.8.0)

Sie können jeden Stream über RTMP/RTMPS auf Streaming-Dienste (YouTube, Telegram usw.) veröffentlichen. Wichtig:

- Unterstützte Codecs: H264 für Video und AAC für Audio
- AAC-Audio ist für YouTube erforderlich; Videos ohne Audio funktionieren nicht
- Sie müssen für diese Aufgabe nicht den [RTMP-Modul](../rtmp/README.md)-Listener aktivieren

Sie können die API verwenden:

```text
POST http://localhost:1984/api/streams?src=camera1&dst=rtmps://...
```

Oder die Konfigurationsdatei:

```yaml
publish:
  # publish stream "video_audio_transcode" to Telegram
  video_audio_transcode:
    - rtmps://xxx-x.rtmp.t.me/s/xxxxxxxxxx:xxxxxxxxxxxxxxxxxxxxxx
  # publish stream "audio_transcode" to Telegram and YouTube
  audio_transcode:
    - rtmps://xxx-x.rtmp.t.me/s/xxxxxxxxxx:xxxxxxxxxxxxxxxxxxxxxx
    - rtmp://xxx.rtmp.youtube.com/live2/xxxx-xxxx-xxxx-xxxx-xxxx

streams:
  video_audio_transcode:
    - ffmpeg:rtsp://user:pass@192.168.1.123/stream1#video=h264#hardware#audio=aac
  audio_transcode:
    - ffmpeg:rtsp://user:pass@192.168.1.123/stream1#video=copy#audio=aac
```

- **Telegram Desktop App** > Ein beliebiger öffentlicher oder privater Kanal oder eine Gruppe (in der Sie Admin sind) > Live-Stream > Starten mit... > Streaming starten.
- **YouTube** > Erstellen > Live gehen > Stream-Latenz: Ultra low-latency > Kopieren: Stream-URL + Stream-Schlüssel.

## Stream vorladen

[`neu in v1.9.11`](https://github.com/AlexxIT/go2rtc/releases/tag/v1.9.11)

Sie können jeden Stream beim Start von go2rtc vorladen. Dies ist für Kameras nützlich, deren Start lange dauert.

```yaml
preload:
  camera1:                                     # default: video&audio = ANY
  camera2: "video"                             # preload only video track
  camera3: "video=h264&audio=opus"             # preload H264 video and OPUS audio

streams:
  camera1: 
    - rtsp://192.168.1.100/stream
  camera2: 
    - rtsp://192.168.1.101/stream  
  camera3: 
    - rtsp://192.168.1.102/h265stream
    - ffmpeg:camera3#video=h264#audio=opus#hardware
```

## Beispiele

```yaml
streams:
  # known RTSP sources
  rtsp-dahua1:   rtsp://admin:password@192.168.10.90/cam/realmonitor?channel=1&subtype=0&unicast=true&proto=Onvif
  rtsp-dahua2:   rtsp://admin:password@192.168.10.90/cam/realmonitor?channel=1&subtype=1
  rtsp-tplink1:  rtsp://admin:password@192.168.10.91/stream1
  rtsp-tplink2:  rtsp://admin:password@192.168.10.91/stream2
  rtsp-reolink1: rtsp://admin:password@192.168.10.92/h264Preview_01_main
  rtsp-reolink2: rtsp://admin:password@192.168.10.92/h264Preview_01_sub
  rtsp-sonoff1:  rtsp://admin:password@192.168.10.93/av_stream/ch0
  rtsp-sonoff2:  rtsp://admin:password@192.168.10.93/av_stream/ch1

  # known RTMP sources
  rtmp-reolink1: rtmp://192.168.10.92/bcs/channel0_main.bcs?channel=0&stream=0&user=admin&password=password
  rtmp-reolink2: rtmp://192.168.10.92/bcs/channel0_sub.bcs?channel=0&stream=1&user=admin&password=password
  rtmp-reolink3: rtmp://192.168.10.92/bcs/channel0_ext.bcs?channel=0&stream=1&user=admin&password=password

  # known HTTP sources
  http-reolink1: http://192.168.10.92/flv?port=1935&app=bcs&stream=channel0_main.bcs&user=admin&password=password
  http-reolink2: http://192.168.10.92/flv?port=1935&app=bcs&stream=channel0_sub.bcs&user=admin&password=password
  http-reolink3: http://192.168.10.92/flv?port=1935&app=bcs&stream=channel0_ext.bcs&user=admin&password=password

  # known ONVIF sources
  onvif-dahua1:   onvif://admin:password@192.168.10.90?subtype=MediaProfile00000
  onvif-dahua2:   onvif://admin:password@192.168.10.90?subtype=MediaProfile00001
  onvif-dahua3:   onvif://admin:password@192.168.10.90?subtype=MediaProfile00000&snapshot
  onvif-tplink1:  onvif://admin:password@192.168.10.91:2020?subtype=profile_1
  onvif-tplink2:  onvif://admin:password@192.168.10.91:2020?subtype=profile_2
  onvif-reolink1: onvif://admin:password@192.168.10.92:8000?subtype=000
  onvif-reolink2: onvif://admin:password@192.168.10.92:8000?subtype=001
  onvif-reolink3: onvif://admin:password@192.168.10.92:8000?subtype=000&snapshot
  onvif-openipc1: onvif://admin:password@192.168.10.95:80?subtype=PROFILE_000
  onvif-openipc2: onvif://admin:password@192.168.10.95:80?subtype=PROFILE_001

  # some EXEC examples
  exec-h264-pipe:   exec:ffmpeg -re -i bbb.mp4 -c copy -f h264 -
  exec-flv-pipe:    exec:ffmpeg -re -i bbb.mp4 -c copy -f flv -
  exec-mpegts-pipe: exec:ffmpeg -re -i bbb.mp4 -c copy -f mpegts -
  exec-adts-pipe:   exec:ffmpeg -re -i bbb.mp4 -c copy -f adts -
  exec-mjpeg-pipe:  exec:ffmpeg -re -i bbb.mp4 -c mjpeg -f mjpeg -
  exec-hevc-pipe:   exec:ffmpeg -re -i bbb.mp4 -c libx265 -preset superfast -tune zerolatency -f hevc -
  exec-wav-pipe:    exec:ffmpeg -re -i bbb.mp4 -c pcm_alaw -ar 8000 -ac 1 -f wav -
  exec-y4m-pipe:    exec:ffmpeg -re -i bbb.mp4 -c rawvideo -f yuv4mpegpipe -
  exec-pcma-pipe:   exec:ffmpeg -re -i numb.mp3 -c:a pcm_alaw -ar:a 8000 -ac:a 1 -f wav -
  exec-pcmu-pipe:   exec:ffmpeg -re -i numb.mp3 -c:a pcm_mulaw -ar:a 8000 -ac:a 1 -f wav -
  exec-s16le-pipe:  exec:ffmpeg -re -i numb.mp3 -c:a pcm_s16le -ar:a 16000 -ac:a 1 -f wav -

  # some FFmpeg examples
  ffmpeg-video-h264: ffmpeg:virtual?video#video=h264
  ffmpeg-video-4K:   ffmpeg:virtual?video&size=4K#video=h264
  ffmpeg-video-10s:  ffmpeg:virtual?video&duration=10#video=h264
  ffmpeg-video-src2: ffmpeg:virtual?video=testsrc2&size=2K#video=h264
```
