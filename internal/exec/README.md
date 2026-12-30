# Exec

Die Exec-Quelle kann jede externe Anwendung ausführen und Daten von ihr erwarten. Zwei Transporte werden unterstützt - **pipe** ([`new in v1.5.0`](https://github.com/AlexxIT/go2rtc/releases/tag/v1.5.0)) und **RTSP**.

Wenn du den **RTSP**-Transport verwenden möchtest, muss der Befehl das Argument `{output}` an beliebiger Stelle enthalten. Beim Start wird es durch die lokale Adresse des RTSP-Servers ersetzt.

**pipe** liest Daten unterschiedlicher Formate aus der Standardausgabe (stdout) der Anwendung: **MJPEG**, **H.264/H.265-Bitstream**, **MPEG-TS**. Außerdem kann pipe Daten in zwei Formaten in die Standardeingabe (stdin) der Anwendung schreiben: **PCMA** und **PCM/48000**.

Die Quelle kann verwendet werden mit:

- [FFmpeg](https://ffmpeg.org/) - Die go2rtc-ffmpeg-Quelle ist nur eine Abkürzung für die exec-Quelle
- [FFplay](https://ffmpeg.org/ffplay.html) - Audio auf deinem Server abspielen
- [GStreamer](https://gstreamer.freedesktop.org/)
- [Raspberry Pi Cameras](https://www.raspberrypi.com/documentation/computers/camera_software.html)
- Jede eigene Software

## Konfiguration

Pipe-Befehle unterstützen Parameter (Format: `exec:{command}#{param1}#{param2}`):

- `killsignal` - Signal, das zum Beenden des Prozesses gesendet wird (numerische Form)
- `killtimeout` - Zeit in Sekunden für die erzwungene Beendigung mit sigkill
- `backchannel` - aktiviert den Backchannel für Zweiwege-Audio
- `starttimeout` - Zeit in Sekunden, die auf das erste Byte von RTSP gewartet wird

```yaml
streams:
  stream: exec:ffmpeg -re -i /media/BigBuckBunny.mp4 -c copy -rtsp_transport tcp -f rtsp {output}
  picam_h264: exec:libcamera-vid -t 0 --inline -o -
  picam_mjpeg: exec:libcamera-vid -t 0 --codec mjpeg -o -
  pi5cam_h264: exec:libcamera-vid -t 0 --libav-format h264 -o -
  canon: exec:gphoto2 --capture-movie --stdout#killsignal=2#killtimeout=5
  play_pcma: exec:ffplay -fflags nobuffer -f alaw -ar 8000 -i -#backchannel=1
  play_pcm48k: exec:ffplay -fflags nobuffer -f s16be -ar 48000 -i -#backchannel=1
```

## Backchannel

- Du kannst die Namen der Audiokarten unter **Go2rtc > WebUI > Add** prüfen
- Du kannst mehrere Backchannel-Zeilen mit unterschiedlichen Codecs angeben

```yaml
sources:
  two_way_audio_win:
    - exec:ffmpeg -hide_banner -f dshow -i "audio=Microphone (High Definition Audio Device)" -c pcm_s16le -ar 16000 -ac 1 -f wav -
    - exec:ffplay -nodisp -probesize 32 -f s16le -ar 16000 -#backchannel=1#audio=s16le/16000
    - exec:ffplay -nodisp -probesize 32 -f alaw -ar 8000 -#backchannel=1#audio=alaw/8000
```
