# www

Dieser Ordner enthält statische HTTP- und JS-Inhalte, die während des Builds in die Anwendung eingebettet werden. Ein externer Entwickler kann sie als Grundlage nutzen, um go2rtc in sein Projekt zu integrieren oder eine eigene Weboberfläche für go2rtc zu entwickeln.

## HTTP-API

`www/stream.html` - universeller Viewer mit Unterstützung für Parameter in der URL:

- mehrere Streams auf einer Seite `src=camera1&src=camera2...`
- automatische Auswahl der Stream-Technologie `mode=webrtc,webrtc/tcp,mse,hls,mp4,mjpeg`
- Vergleich von Stream-Technologien `src=camera1&mode=webrtc&mode=mse&mode=mp4`
- Einstellung der Player-Breite in Pixeln `width=320px` oder in Prozent `width=50%`

`www/webrtc.html` - WebRTC-Viewer mit Unterstützung für Zwei-Wege-Audio und Parameter in der URL:

- `media=video+audio` - einfacher Viewer
- `media=video+audio+microphone` - Zwei-Wege-Audio von der Kamera
- `media=camera+microphone` - Stream aus dem Browser
- `media=display+speaker` - Stream vom Desktop

## JavaScript-API

- Sie können Ihren Viewer von Grund auf selbst schreiben
- Sie können den integrierten Viewer erweitern - `www/video-rtc.js`
- Beispiel ansehen - `www/video-stream.js`
- Beispiel ansehen - https://github.com/AlexxIT/WebRTC

Funktionen von `video-rtc.js`:

- unterstützte Technologien:
    - WebRTC über UDP oder TCP
    - MSE oder HLS oder MP4 oder MJPEG über WebSocket
- automatische Auswahl der besten Technologie anhand von:
    - Codecs in Ihrem Stream
    - aktuellen Fähigkeiten des Browsers
    - aktuellen Netzwerkkonfiguration
- automatisches Beenden des Streams, während Browser oder Seite nicht aktiv sind
- automatisches Beenden des Streams, während der Player nicht im sichtbaren Bereich der Seite liegt
- automatische Wiederverbindung

Auswahl der Technologie nach Prioritäten:

1. Video und Audio sind besser als nur Video
2. H265 ist besser als H264
3. WebRTC ist besser als MSE, MSE besser als HLS, HLS besser als MJPEG

## Browser-Unterstützung

[ECMAScript 2019 (ES10)](https://caniuse.com/?search=es10) wird von [iOS 12](https://en.wikipedia.org/wiki/IOS_12) (iPhone 5S, iPad Air, iPad Mini 2 usw.) unterstützt.

Aber [ECMAScript 2017 (ES8)](https://caniuse.com/?search=es8) ist ebenfalls fast in Ordnung (`es6 + async`) und wird für [React+TypeScript](https://github.com/typescript-cheatsheets/react) empfohlen.

## Bekannte Probleme

- Autoplay funktioniert für WebRTC in Safari nicht [mehr erfahren](https://developer.apple.com/documentation/webkit/delivering_video_content_for_safari/).

## Nützliche Links

- https://www.webrtc-experiment.com/DetectRTC/
- https://divtable.com/table-styler/
- https://www.chromium.org/audio-video/
- https://web.dev/i18n/en/fast-playback-with-preload/#manual_buffering
- https://developer.mozilla.org/en-US/docs/Web/API/Media_Source_Extensions_API
- https://chromium.googlesource.com/external/w3c/web-platform-tests/+/refs/heads/master/media-source/mediasource-is-type-supported.html
- https://googlechrome.github.io/samples/media/sourcebuffer-changetype.html
- https://chromestatus.com/feature/5100845653819392
- https://developer.apple.com/documentation/webkit/delivering_video_content_for_safari
- https://dirask.com/posts/JavaScript-supported-Audio-Video-MIME-Types-by-MediaRecorder-Chrome-and-Firefox-jERn81
- https://privacycheck.sec.lrz.de/active/fp_cpt/fp_can_play_type.html
