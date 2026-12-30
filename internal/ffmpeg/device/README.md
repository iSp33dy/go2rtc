# FFmpeg-Gerät

Du kannst Video von jeder USB-Kamera oder Webcam als RTSP- oder WebRTC-Stream abrufen. Dies ist Teil der FFmpeg-Integration.

- Verfügbare Geräte in der Weboberfläche prüfen
- `video_size` und `framerate` müssen von deiner Kamera unterstützt werden!
- Unter Linux wird vorerst nur Video unterstützt
- Unter macOS kannst du die FaceTime-Kamera oder den gesamten Desktop streamen!
- Unter macOS ist es wichtig, die richtige Bildrate einzustellen

## Konfiguration

Format: `ffmpeg:device?{input-params}#{param1}#{param2}#{param3}`

```yaml
streams:
  linux_usbcam:   ffmpeg:device?video=0&video_size=1280x720#video=h264
  windows_webcam: ffmpeg:device?video=0#video=h264
  macos_facetime: ffmpeg:device?video=0&audio=1&video_size=1280x720&framerate=30#video=h264#audio=pcma
  macos_name:     ffmpeg:device?video=FaceTime HD Camera
  macos_uid:      ffmpeg:device?video=uid:XXXXXXXX
  macos_serial:   ffmpeg:device?video=serial:ABCD1234
```

**PS.** Es wird empfohlen, die verfügbaren Geräte auf der WebUI-Seite „Add“ zu prüfen.
