# App

Das Anwendungsmodul ist dafür verantwortlich, Konfigurationsdateien zu lesen, andere Module auszuführen und die [Protokollierung](#protokollierung) einzurichten.

Die Konfiguration kann über die WebUI der Anwendung mit Code-Hervorhebung sowie Syntax- und Spezifikationsprüfung bearbeitet werden.

- Standardmäßig sucht go2rtc im aktuellen Arbeitsverzeichnis nach der Konfigurationsdatei `go2rtc.yaml`
- go2rtc unterstützt mehrere Konfigurationsdateien:
  - `go2rtc -c config1.yaml -c config2.yaml -c config3.yaml`
- go2rtc unterstützt Inline-Konfiguration in mehreren Formaten über die Kommandozeile:
  - **YAML**: `go2rtc -c '{log: {format: text}}'`
  - **JSON**: `go2rtc -c '{"log":{"format":"text"}}'`
  - **key=value**: `go2rtc -c log.format=text`
- Jede nachfolgende Konfiguration überschreibt die vorherige (jedoch nur für definierte Parameter)

```
go2rtc -config "{log: {format: text}}" -config /config/go2rtc.yaml -config "{rtsp: {listen: ''}}" -config /usr/local/go2rtc/go2rtc.yaml
```

oder eine einfachere Variante

```
go2rtc -c log.format=text -c /config/go2rtc.yaml -c rtsp.listen='' -c /usr/local/go2rtc/go2rtc.yaml
```

## Umgebungsvariablen

Es wird unterstützt, externe Variablen in die Konfiguration zu laden. Zuerst werden sie aus [Credential-Dateien](https://systemd.io/CREDENTIALS) geladen. Ist `CREDENTIALS_DIRECTORY` nicht gesetzt, wird der Schlüssel aus einer Umgebungsvariablen geladen. Ist keine Umgebungsvariable gesetzt, bleibt die Zeichenkette unverändert.

```yaml
streams:
  camera1: rtsp://rtsp:${CAMERA_PASSWORD}@192.168.1.123/av_stream/ch0

rtsp:
  username: ${RTSP_USER:admin}   # "admin" if "RTSP_USER" not set
  password: ${RTSP_PASS:secret}  # "secret" if "RTSP_PASS" not set
```

## JSON-Schema

Editoren wie [GoLand](https://www.jetbrains.com/go/) und [VS Code](https://code.visualstudio.com/) unterstützen Autovervollständigung und Syntaxvalidierung.

```yaml
# yaml-language-server: $schema=https://raw.githubusercontent.com/AlexxIT/go2rtc/master/www/schema.json
```

oder von einem laufenden go2rtc:

```yaml
# yaml-language-server: $schema=http://localhost:1984/schema.json
```

## Standardwerte

- Standardwerte können sich bei Updates ändern
- Das FFmpeg-Modul hat viele Voreinstellungen; sie sind hier nicht aufgeführt, weil sie sich bei Updates ebenfalls ändern können

```yaml
api:
  listen: ":1984"  # default public port for WebUI and HTTP API

ffmpeg:
  bin: "ffmpeg"    # default binary path for FFmpeg

log:
  level: "info"    # default log level
  output: "stdout"
  time: "UNIXMS"

rtsp:
  listen: ":8554"  # default public port for RTSP server
  default_query: "video&audio"

srtp:
  listen: ":8443"  # default public port for SRTP server (used for HomeKit)

webrtc:
  listen: ":8555"  # default public port for WebRTC server (TCP and UDP)
  ice_servers:
    - urls: [ "stun:stun.cloudflare.com:3478", "stun:stun.l.google.com:19302" ]
```

## Protokollierung

Sie können für verschiedene Module unterschiedliche Protokollierungsstufen festlegen.

```yaml
log:
  format: ""        # empty (default, autodetect color support), color, json, text 
  level: "info"     # disabled, trace, debug, info (default), warn, error
  output: "stdout"  # empty (only to memory), stderr, stdout (default)
  time: "UNIXMS"    # empty (disable timestamp), UNIXMS (default), UNIXMICRO, UNIXNANO
  
  api: trace   # module name: log level
```

Module: `api`, `streams`, `rtsp`, `webrtc`, `mp4`, `hls`, `mjpeg`, `hass`, `homekit`, `onvif`, `rtmp`, `webtorrent`, `wyoming`, `echo`, `exec`, `expr`, `ffmpeg`, `wyze`, `xiaomi`.
