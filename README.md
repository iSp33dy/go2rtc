> **HKSV-Fork:** Dieser Branch ergänzt **HomeKit Secure Video** in go2rtc für Frigate.
> Drop-in-Installer für Frigate: [`scripts/install-frigate-hksv.sh`](scripts/install-frigate-hksv.sh)
> · Dokumentation: [`docs/HKSV.md`](docs/HKSV.md)
> · Release-Binaries: [Releases](../../releases)
> · HKSV ist noch nicht ins Upstream-Projekt gemergt — Anforderungen und Grenzen stehen in der Doku.
> · **H.265/HKSV3 ist nicht implementiert** (nur Legacy-HKSV, H.264 max. 1080p); H.265-Quellen müssen für HKSV auf H.264 reduziert werden.
> · Für **native** Frigate-Installationen (Debian/Proxmox-LXC, z. B. Community-Scripts) oder Docker.
> · **Voraussetzung:** go2rtc-HomeKit-Export in Frigate aktiv (`/config/go2rtc_homekit.yml`); Installer als root **im** Frigate-LXC/Container ausführen (`pct exec <CTID> -- bash` bzw. `docker exec -it frigate bash`).
>
> 🇬🇧 [English](README.en.md) · 🇩🇪 Deutsch

<h1 align="center">
  <a href="https://github.com/AlexxIT/go2rtc">
    <img src="./website/public/images/logo.gif" alt="go2rtc - GitHub">
  </a>
</h1>

Ultimative Kamera-Streaming-Anwendung mit Unterstützung für Dutzende Formate und Protokolle.

-Abhängigkeitsfreie [kleine App](#go2rtc-binary) für alle Betriebssysteme (Windows, macOS, Linux, FreeBSD)
- Verzögerungsfrei für viele [unterstützte Protokolle](#codec-chaos) (geringste mögliche Streaming-Latenz)
- [Streaming-Eingabe](#streaming-eingabe) aus Dutzenden Formaten und Protokollen
- [Streaming-Ausgabe](#streaming-ausgabe) in allen gängigen Formaten
- [Streaming-Ingest](#streaming-ingest) in einer Reihe gängiger Formate
- [Veröffentlichen](#stream-veröffentlichen) beliebiger Quellen zu beliebten Streaming-Diensten (YouTube, Telegram)
- Transkodierung on-the-fly nur bei Bedarf über [FFmpeg](internal/ffmpeg/README.md)
- [Zwei-Wege-Audio](#zwei-wege-audio) für viele Formate
- [Audio-Streaming](#stream-zur-kamera) auf alle Kameras mit [Zwei-Wege-Audio](#zwei-wege-audio)
- Mischen von Spuren aus verschiedenen Quellen zu einem Stream
- [Automatische Zuordnung](www/README.md#javascript-api) der vom Client unterstützten Streaming-Formate und Codecs
- [Streaming-Statistiken](#streaming-statistiken) für alle aktiven Verbindungen
- Kann in [jedes Projekt integriert](#projekte-mit-go2rtc) oder als [Standalone-App](#go2rtc-binary) genutzt werden

#### Inspiriert von

- einer Reihe von Streaming-Projekten von [@deepch](https://github.com/deepch)
- der [webrtc](https://github.com/pion/webrtc)-Go-Bibliothek und dem gesamten [@pion](https://github.com/pion)-Team
- der [rtsp-simple-server](https://github.com/aler9/rtsp-simple-server)-Idee von [@aler9](https://github.com/aler9)
- der Pipeline-Idee des [GStreamer](https://gstreamer.freedesktop.org/)-Frameworks
- der Routing-Idee des [MediaSoup](https://mediasoup.org/)-Frameworks
- dem HomeKit Accessory Protocol von [@brutella](https://github.com/brutella/hap)
- dem Erschaffer des Projektlogos [@v_novoseltsev](https://www.instagram.com/v_novoseltsev)

<br>
<details>
<summary><b>Inhaltsverzeichnis</b></summary>

- [Installation](#installation)
  - [go2rtc: Binary](#go2rtc-binary)
  - [go2rtc: Docker](#go2rtc-docker)
  - [go2rtc: Home Assistant add-on](#go2rtc-home-assistant-add-on)
  - [go2rtc: Home Assistant Integration](#go2rtc-home-assistant-integration)
  - [go2rtc: Master-Version](#go2rtc-master-version)
- [Konfiguration](#konfiguration)
- [Funktionen](#funktionen)
  - [Streaming-Eingabe](#streaming-eingabe)
  - [Streaming-Ausgabe](#streaming-ausgabe)
  - [Streaming-Ingest](#streaming-ingest)
  - [Zwei-Wege-Audio](#zwei-wege-audio)
  - [Stream zur Kamera](#stream-zur-kamera)
  - [Stream veröffentlichen](#stream-veröffentlichen)
  - [Stream vorladen](#stream-vorladen)
  - [Streaming-Statistiken](#streaming-statistiken)
- [Codecs](#codecs)
  - [Codec-Filter](#codec-filter)
  - [Codec-Chaos](#codec-chaos)
  - [Eingebaute Transkodierung](#eingebaute-transkodierung)
  - [Codec-Aushandlung](#codec-aushandlung)
- [Sicherheit](#sicherheit)
- [Projekte mit go2rtc](#projekte-mit-go2rtc)
- [Kamera-Erfahrungen](#kamera-erfahrungen)
- [Tipps](#tipps)

</details>

## Installation

1. [Binary](#go2rtc-binary) herunterladen oder [Docker](#go2rtc-docker), Home Assistant [add-on](#go2rtc-home-assistant-add-on) oder [Integration](#go2rtc-home-assistant-integration) nutzen
2. Web-Oberfläche öffnen: `http://localhost:1984/`
3. [Streams](#streaming-eingabe) in die [Konfiguration](#konfiguration) eintragen

**Entwickler:** [HTTP-API](internal/api/README.md) in die eigene Smart-Home-Plattform integrieren.

### go2rtc: Binary

Binary für das eigene Betriebssystem aus dem [letzten Release](https://github.com/AlexxIT/go2rtc/releases/) herunterladen:

| Name                                                                                | Beschreibung                                   |
|-------------------------------------------------------------------------------------|------------------------------------------------|
| [go2rtc_win64.zip][win64-zip]                                                       | Windows 10+ 64-Bit                             |
| [go2rtc_win32.zip][win32-zip]                                                       | Windows 10+ 32-Bit                             |
| [go2rtc_win_arm64.zip][win-arm64-zip]                                               | Windows ARM 64-Bit                             |
| [go2rtc_linux_amd64.tar.gz][linux-amd64-tar], [go2rtc_linux_amd64][linux-amd64]     | Linux 64-Bit                                   |
| [go2rtc_linux_386.tar.gz][linux-386-tar], [go2rtc_linux_i386][linux-i386]           | Linux 32-Bit                                   |
| [go2rtc_linux_arm64.tar.gz][linux-arm64-tar], [go2rtc_linux_arm64][linux-arm64]     | Linux ARM 64-Bit (z. B. Raspberry 64-Bit OS)   |
| [go2rtc_linux_arm.tar.gz][linux-arm-tar], [go2rtc_linux_arm][linux-arm]             | Linux ARM 32-Bit (z. B. Raspberry 32-Bit OS)   |
| [go2rtc_linux_armv6.tar.gz][linux-armv6-tar], [go2rtc_linux_armv6][linux-armv6]     | Linux ARMv6 (für alte Raspberry 1 und Zero)    |
| [go2rtc_linux_mipsle.tar.gz][linux-mipsle-tar], [go2rtc_linux_mipsel][linux-mipsel] | Linux MIPS (z. B. [Wyze-Kameras][wyze-cameras]) |
| [go2rtc_linux_riscv64.tar.gz][linux-riscv64-tar]                                    | Linux RISC-V 64-Bit                            |
| [go2rtc_darwin_amd64.tar.gz][darwin-amd64-tar]                                      | macOS 12+ Intel 64-Bit                         |
| [go2rtc_darwin_arm64.tar.gz][darwin-arm64-tar]                                      | macOS ARM 64-Bit                               |
| [go2rtc_freebsd_amd64.tar.gz][freebsd-amd64-tar]                                    | FreeBSD 64-Bit                                 |
| [go2rtc_freebsd_arm64.tar.gz][freebsd-arm64-tar]                                    | FreeBSD ARM 64-Bit                             |
| [go2rtc_freebsd_riscv64.tar.gz][freebsd-riscv64-tar]                                | FreeBSD RISC-V 64-Bit                          |

[win64-zip]: https://github.com/AlexxIT/go2rtc/releases/latest/download/go2rtc_win64.zip
[win32-zip]: https://github.com/AlexxIT/go2rtc/releases/latest/download/go2rtc_win32.zip
[win-arm64-zip]: https://github.com/AlexxIT/go2rtc/releases/latest/download/go2rtc_win_arm64.zip
[linux-amd64-tar]: https://github.com/AlexxIT/go2rtc/releases/latest/download/go2rtc_linux_amd64.tar.gz
[linux-amd64]: https://github.com/AlexxIT/go2rtc/releases/latest/download/go2rtc_linux_amd64
[linux-386-tar]: https://github.com/AlexxIT/go2rtc/releases/latest/download/go2rtc_linux_386.tar.gz
[linux-i386]: https://github.com/AlexxIT/go2rtc/releases/latest/download/go2rtc_linux_i386
[linux-arm64-tar]: https://github.com/AlexxIT/go2rtc/releases/latest/download/go2rtc_linux_arm64.tar.gz
[linux-arm64]: https://github.com/AlexxIT/go2rtc/releases/latest/download/go2rtc_linux_arm64
[linux-arm-tar]: https://github.com/AlexxIT/go2rtc/releases/latest/download/go2rtc_linux_arm.tar.gz
[linux-arm]: https://github.com/AlexxIT/go2rtc/releases/latest/download/go2rtc_linux_arm
[linux-armv6-tar]: https://github.com/AlexxIT/go2rtc/releases/latest/download/go2rtc_linux_armv6.tar.gz
[linux-armv6]: https://github.com/AlexxIT/go2rtc/releases/latest/download/go2rtc_linux_armv6
[linux-mipsle-tar]: https://github.com/AlexxIT/go2rtc/releases/latest/download/go2rtc_linux_mipsle.tar.gz
[linux-mipsel]: https://github.com/AlexxIT/go2rtc/releases/latest/download/go2rtc_linux_mipsel
[linux-riscv64-tar]: https://github.com/AlexxIT/go2rtc/releases/latest/download/go2rtc_linux_riscv64.tar.gz
[darwin-amd64-tar]: https://github.com/AlexxIT/go2rtc/releases/latest/download/go2rtc_darwin_amd64.tar.gz
[darwin-arm64-tar]: https://github.com/AlexxIT/go2rtc/releases/latest/download/go2rtc_darwin_arm64.tar.gz
[freebsd-amd64-tar]: https://github.com/AlexxIT/go2rtc/releases/latest/download/go2rtc_freebsd_amd64.tar.gz
[freebsd-arm64-tar]: https://github.com/AlexxIT/go2rtc/releases/latest/download/go2rtc_freebsd_arm64.tar.gz
[freebsd-riscv64-tar]: https://github.com/AlexxIT/go2rtc/releases/latest/download/go2rtc_freebsd_riscv64.tar.gz
[wyze-cameras]: https://github.com/gtxaspec/wz_mini_hacks

Linux-Binaries ohne Archiv sind mit [UPX](https://upx.github.io/) komprimiert. Die `.tar.gz`-Versionen erhalten die Ausführungsrechte beim Entpacken.

PS: Die Anwendung wird mit den neuesten Go-Versionen für maximale Geschwindigkeit und Sicherheit kompiliert. Deshalb hängen die [Mindest-Betriebssystemversionen](https://go.dev/wiki/MinimumRequirements) von der Go-Sprache ab.

### go2rtc: Docker

Die Docker-Container [`alexxit/go2rtc`](https://hub.docker.com/r/alexxit/go2rtc) und [`ghcr.io/alexxit/go2rtc`](https://github.com/AlexxIT/go2rtc/pkgs/container/go2rtc) unterstützen mehrere Architekturen, darunter `386`, `amd64`, `arm/v6`, `arm/v7` und `arm64`.
Diese Container bieten dieselbe Funktionalität wie das Home Assistant [add-on](#go2rtc-home-assistant-add-on), sind aber für den unabhängigen Betrieb von Home Assistant gedacht.
Vorinstalliert sind [FFmpeg](internal/ffmpeg/README.md) und [Python](internal/echo/README.md).

### go2rtc: Home Assistant add-on

[![Open your Home Assistant instance and show the add add-on repository dialog with a specific repository URL pre-filled.](https://my.home-assistant.io/badges/supervisor_add_addon_repository.svg)](https://my.home-assistant.io/redirect/supervisor_add_addon_repository/?repository_url=https%3A%2F%2Fgithub.com%2FAlexxIT%2Fhassio-addons)

1. Einstellungen > Add-ons > Plus > Repositories > Hinzufügen
   ```
   https://github.com/AlexxIT/hassio-addons
   ```
2. go2rtc > Installieren > Starten

### go2rtc: Home Assistant Integration

Die Custom Component [WebRTC Camera](https://github.com/AlexxIT/WebRTC) kann auf jeder Home Assistant [Installation](https://www.home-assistant.io/installation/) genutzt werden, inklusive [HassWP](https://github.com/AlexxIT/HassWP) auf Windows. Sie kann automatisch die neueste go2rtc-Version herunterladen und nutzen oder sich mit einer vorhandenen go2rtc-Instanz verbinden. Die Add-on-Installation ist in diesem Fall optional.

### go2rtc: Master-Version

Die neueste, aber möglicherweise instabile Version:

- Binary: [letzter Master-Build](https://nightly.link/AlexxIT/go2rtc/workflows/build/master)
- Docker: `alexxit/go2rtc:master` oder `alexxit/go2rtc:master-hardware`
- Home Assistant add-on: `go2rtc master` oder `go2rtc master hardware`

## Konfiguration

Das ist die Datei `go2rtc.yaml` im [YAML-Format](https://de.wikipedia.org/wiki/YAML).
Die Konfiguration kann in der [WebUI](www/README.md) unter `http://localhost:1984` geändert werden.
Der Editor bietet Syntaxhervorhebung und -prüfung.

![go2rtc webui config](website/public/images/webui-config.png)

Die einfachste Konfiguration sieht so aus:

```yaml
streams:
  hall-camera: rtsp://admin:password@192.168.1.123/cam/realmonitor?channel=1&subtype=0
```

- Standardmäßig sucht go2rtc `go2rtc.yaml` im aktuellen Arbeitsverzeichnis
- Der `api`-Server startet standardmäßig auf Port **1984** (TCP)
- Der `rtsp`-Server startet standardmäßig auf Port **8554** (TCP)
- `webrtc` nutzt Port **8555** (TCP/UDP) für Verbindungen

Weitere Informationen [hier](internal/app/README.md).

## Funktionen

Eine Übersichtstabelle aller Module und Funktionen [hier](internal/README.md).

**Kernmodule**

- [`app`](internal/app/README.md) – [Konfigurationen](internal/app/README.md) lesen und [Logs](internal/app/README.md#protokollierung) einrichten.
- [`api`](internal/api/README.md) – [HTTP](internal/api/README.md)- und [WebSocket](internal/api/ws/README.md)-API verarbeiten.
- [`streams`](internal/streams/README.md) – Eine Liste von Streams verwalten.

### Streaming-Eingabe

#### öffentliche Protokolle

- [`mpjpeg`](internal/mjpeg/README.md#mjpeg-client) – Das alte, aber noch genutzte [MJPEG](https://de.wikipedia.org/wiki/Motion_JPEG)-Protokoll zur Echtzeit-Medienübertragung.
- [`onvif`](internal/onvif/README.md#onvif-client) – Ein verbreitetes [ONVIF](https://de.wikipedia.org/wiki/ONVIF)-Protokoll zum Empfangen von Medien im RTSP-Format.
- [`rtmp`](internal/rtmp/README.md#rtmp-client) – Das alte, aber noch genutzte [RTMP](https://de.wikipedia.org/wiki/Real-Time_Messaging_Protocol)-Protokoll zur Echtzeit-Medienübertragung.
- [`rtsp`](internal/rtsp/README.md#rtsp-client) – Das häufigste [RTSP](https://de.wikipedia.org/wiki/Real-Time_Streaming_Protocol)-Protokoll zur Echtzeit-Medienübertragung.
- [`webrtc`](internal/webrtc/README.md#webrtc-client) – [WebRTC](https://de.wikipedia.org/wiki/WebRTC), ein webkompatibles Protokoll zur Echtzeit-Medienübertragung.
- [`yuv4mpegpipe`](internal/http/README.md#tcp) – Roher [YUV](https://de.wikipedia.org/wiki/YUV)-Framestream mit [YUV4MPEG](https://manned.org/yuv4mpeg)-Header.

#### private Protokolle

- [`bubble`](internal/bubble/README.md) – Einige NVR von [dvr163.com](http://help.dvr163.com/) und [eseecloud.com](http://www.eseecloud.com/).
- [`doorbird`](internal/doorbird/README.md) – [Doorbird](https://www.doorbird.com/)-Geräte mit Zwei-Wege-Audio.
- [`dvrip`](internal/dvrip/README.md) – DVR-IP-NVR, NetSurveillance, Sofia-Protokoll (XMeye SDK).
- [`eseecloud`](internal/eseecloud/README.md) – Einige NVR von [dvr163.com](http://help.dvr163.com/) und [eseecloud.com](http://www.eseecloud.com/).
- [`gopro`](internal/gopro/README.md) – [GoPro](https://gopro.com/)-Kameras, verbunden per USB oder WLAN.
- [`hass`](internal/hass/README.md) – Kameras aus [Home Assistant](https://www.home-assistant.io/)-Konfigurationsdateien importieren.
- [`homekit`](internal/homekit/README.md) – Kameras mit [Apple HomeKit](https://www.apple.com/home-app/accessories/)-Protokoll.
- [`isapi`](internal/isapi/README.md) – Zwei-Wege-Audio für das [Hikvision ISAPI](https://tpp.hikvision.com/download/ISAPI_OTAP)-Protokoll.
- [`kasa`](internal/kasa/README.md) – [TP-Link Kasa](https://www.kasasmart.com/)-Kameras.
- [`multitrans`](internal/multitrans/README.md) – Zwei-Wege-Audio für die chinesische Version von [TP-Link](https://www.tp-link.com.cn/)-Kameras.
- [`nest`](internal/nest/README.md) – [Google Nest](https://developers.google.com/nest/device-access/supported-devices)-Kameras über benutzerunfreundliche und kostenpflichtige APIs.
- [`ring`](internal/ring/README.md) – Ring-Kameras mit Zwei-Wege-Audio.
- [`roborock`](internal/roborock/README.md) – [Roborock](https://roborock.com/)-Saugroboter mit Kameras und Zwei-Wege-Audio.
- [`tapo`](internal/tapo/README.md) – [TP-Link Tapo](https://www.tapo.com/)-Kameras mit Zwei-Wege-Audio.
- [`vigi`](internal/tapo/README.md#tp-link-vigi) – TP-Link Vigi-Kameras.
- [`tuya`](internal/tuya/README.md) – Kameras aus dem [Tuya](https://www.tuya.com/)-Ökosystem mit Zwei-Wege-Audio.
- [`webtorrent`](internal/webtorrent/README.md) – Stream von einem anderen go2rtc über [WebTorrent](https://de.wikipedia.org/wiki/WebTorrent).
- [`wyze`](internal/wyze/README.md) – [Wyze](https://wyze.com/)-Kameras mit nativem P2P-Protokoll.
- [`xiaomi`](internal/xiaomi/README.md) – Kameras aus dem [Xiaomi Mi Home](https://home.mi.com/)-Ökosystem mit Zwei-Wege-Audio.

#### Geräte

- [`alsa`](internal/alsa/README.md) – Ein [Framework](https://de.wikipedia.org/wiki/Advanced_Linux_Sound_Architecture) zum Empfangen von Audio von Geräten unter Linux.
- [`v4l2`](internal/v4l2/README.md) – Ein [Framework](https://de.wikipedia.org/wiki/Video4Linux) zum Empfangen von Video von Geräten unter Linux.

#### Dateien

- [`adts`](internal/http/README.md#tcp) – Audiostream im [AAC](https://de.wikipedia.org/wiki/Advanced_Audio_Coding)-Codec mit ADTS-Headern.
- [`flv`](internal/http/README.md#tcp) – Das alte, aber noch genutzte [Flash Video](https://de.wikipedia.org/wiki/Flash_Video)-Format.
- [`h264`](internal/http/README.md#tcp) – AVC/H.264-Bitstream.
- [`hevc`](internal/http/README.md#tcp) – HEVC/H.265-Bitstream.
- [`hls`](internal/http/README.md) – Ein beliebtes [HTTP Live Streaming](https://de.wikipedia.org/wiki/HTTP_Live_Streaming)-Format.
- [`mjpeg`](internal/http/README.md#tcp) – Eine fortlaufende Sequenz von JPEG-Frames (ohne HTTP-Header).
- [`mpegts`](internal/http/README.md#tcp) – Das alte [MPEG-Transportstream](https://de.wikipedia.org/wiki/MPEG-Transportstream)-Format.
- [`wav`](internal/http/README.md#tcp) – Audiostream im [Waveform Audio File](https://de.wikipedia.org/wiki/WAV)-Format.

#### Skripte

- [`echo`](internal/echo/README.md) – Wenn die Quelle einen dynamischen Link hat, kann ein Bash- oder Python-Skript ihn besorgen.
- [`exec`](internal/exec/README.md) – Externe Anwendung (`ffmpeg`, `gstreamer`, `rpicam`, …) starten und einen Medienstream von ihr empfangen.
- [`expr`](internal/expr/README.md) – Wenn die Quelle einen dynamischen Link hat, kann die [Expr](https://github.com/expr-lang/expr)-Sprache ihn holen.
- [`ffmpeg`](internal/ffmpeg/README.md) – [FFmpeg](https://ffmpeg.org/) als Streamquelle nutzen. Hardwarebeschleunigte Transkodierung und Streaming von USB-Geräten werden unterstützt.

#### webrtc

- [`creality`](internal/webrtc/README.md#creality) – [Creality](https://www.creality.com/)-3D-Drucker-Kameras.
- [`kinesis`](internal/webrtc/README.md#kinesis) – [Amazon Kinesis](https://aws.amazon.com/kinesis/video-streams/)-Videostreams.
- [`openipc`](internal/webrtc/README.md#openipc) – Kameras mit quelloffener [OpenIPC](https://openipc.org/)-Firmware.
- [`switchbot`](internal/webrtc/README.md#switchbot) – [SwitchBot](https://us.switch-bot.com/)-Kameras.
- [`whep`](internal/webrtc/README.md#whep) – [WebRTC/WHEP](https://datatracker.ietf.org/doc/draft-murillo-whep/) wurde durch den [WebRTC/WISH](https://datatracker.ietf.org/doc/charter-ietf-wish/02/)-Standard für WebRTC-Video-/Audio-Viewer ersetzt.
- [`wyze`](internal/webrtc/README.md#wyze) – Alte Methode, um [Wyze](https://www.wyze.com/)-Kameras über [docker-wyze-bridge](https://github.com/mrlt8/docker-wyze-bridge) zu verbinden.

### Streaming-Ausgabe

- [`adts`](internal/mpeg/README.md) – Ausgabestream im ADTS-Format mit [AAC](https://de.wikipedia.org/wiki/Advanced_Audio_Coding)-Audio.
- [`ascii`](internal/mjpeg/README.md#ascii) – Nur zum Spaß: Stream als [ASCII im Terminal](https://www.youtube.com/watch?v=sHj_3h_sX7M).
- [`flv`](internal/rtmp/README.md) – Ausgabestream im [Flash Video](https://de.wikipedia.org/wiki/Flash_Video)-Format.
- [`hls`](internal/hls/README.md) – Ausgabestream im [HTTP Live Streaming](https://de.wikipedia.org/wiki/HTTP_Live_Streaming)-Format.
- [`homekit`](internal/homekit/README.md#homekit-server) – Ausgabestream zu [Apple Home](https://www.apple.com/home-app/) per [HomeKit](https://de.wikipedia.org/wiki/Apple_Home)-Protokoll.
- [`jpeg`](internal/mjpeg/README.md#jpeg) – Schnappschüsse im [JPEG](https://de.wikipedia.org/wiki/JPEG)-Format.
- [`mpjpeg`](internal/mjpeg/README.md#mpjpeg) – Stream im [MJPEG](https://de.wikipedia.org/wiki/Motion_JPEG)-Format.
- [`mp4`](internal/mp4/README.md) – [MP4-Stream](https://de.wikipedia.org/wiki/Progressive_Download) oder [Media Source Extensions](https://developer.mozilla.org/en-US/docs/Web/API/Media_Source_Extensions_API) (MSE)-kompatibles Format.
- [`mpegts`](internal/mpeg/README.md) – Ausgabestream im [MPEG-Transportstream](https://de.wikipedia.org/wiki/MPEG-Transportstream)-Format.
- [`onvif`](internal/onvif/README.md#onvif-server) – Ausgabestream per [ONVIF](https://de.wikipedia.org/wiki/ONVIF)-Protokoll.
- [`rtmp`](internal/rtmp/README.md#rtmp-server) – Ausgabestream per [Real-Time Messaging](https://de.wikipedia.org/wiki/Real-Time_Messaging_Protocol)-Protokoll.
- [`rtsp`](internal/rtsp/README.md#rtsp-server) – Ausgabestream per [Real-Time Streaming](https://de.wikipedia.org/wiki/Real-Time_Streaming_Protocol)-Protokoll.
- [`webrtc`](internal/webrtc/README.md#webrtc-server) – Ausgabestream über die [Web Real-Time Communication](https://developer.mozilla.org/en-US/docs/Web/API/WebRTC_API)-API.
- [`webtorrent`](internal/webtorrent/README.md#webtorrent-server) – Ausgabestream per [WebTorrent](https://de.wikipedia.org/wiki/WebTorrent)-Protokoll.
- [`yuv4mpegpipe`](internal/mjpeg/README.md#yuv4mpegpipe) – Ausgabe als roher [YUV](https://de.wikipedia.org/wiki/YUV)-Framestream mit [YUV4MPEG](https://manned.org/yuv4mpeg)-Header.

### Streaming-Ingest

Unterstützt für:
[`flv`](internal/rtmp/README.md#flv-server),
[`mjpeg`](internal/mjpeg/README.md#streaming-ingest),
[`mpegts`](internal/mpeg/README.md#streaming-eingang),
[`rtmp`](internal/rtmp/README.md#rtmp-server),
[`rtsp`](internal/rtsp/README.md#streaming-ingest),
[`webrtc`](internal/webrtc/README.md#streaming-ingest).

Das ist eine Funktion, bei der go2rtc einen eingehenden Stream von einer externen Anwendung erwartet. Das Senden des Streams wird von der externen Anwendung gestartet und beendet.

- Daten können nur in einen bestehenden Stream gepusht werden (einen Stream mit leerer Quelle in der Konfiguration anlegen).
- Mehrere eingehende Quellen können in denselben Stream gepusht werden.
- Daten können in einen nicht-leeren Stream gepusht werden; er erhält dann zusätzliche Codecs.

### Zwei-Wege-Audio

Unterstützt für:
[`doorbird`](internal/doorbird/README.md),
[`dvrip`](internal/dvrip/README.md),
[`exec`](internal/exec/README.md),
[`isapi`](internal/isapi/README.md),
[`multitrans`](internal/multitrans/README.md),
[`ring`](internal/ring/README.md),
[`roborock`](internal/roborock/README.md),
[`rtsp`](internal/rtsp/README.md#zweiwege-audio),
[`tapo`](internal/tapo/README.md),
[`tuya`](internal/tuya/README.md),
[`webrtc`](internal/webrtc/README.md),
[`wyze`](internal/wyze/README.md),
[`xiaomi`](internal/xiaomi/README.md).

Zwei-Wege-Audio kann im Browser mit [WebRTC](internal/webrtc/README.md)-Technologie genutzt werden. Der Browser gewährt Zugriff auf das Mikrofon nur für HTTPS-Seiten ([mehr dazu](https://stackoverflow.com/questions/52759992/how-to-access-camera-and-microphone-in-chrome-without-https)).

### Stream zur Kamera

Audio-Dateien oder Live-Streams können auf jeder Kamera mit [Zwei-Wege-Audio](#zwei-wege-audio) abgespielt werden.

[mehr dazu](internal/streams/README.md#stream-an-die-kamera)

### Stream veröffentlichen

Jeder Stream kann per RTMP/RTMPS zu Streaming-Diensten (YouTube, Telegram usw.) veröffentlicht werden.

[mehr dazu](internal/streams/README.md#stream-veröffentlichen)

### Stream vorladen

Jeder Stream kann beim Start von go2rtc vorgeladen werden. Nützlich für Kameras, die lange zum Hochfahren brauchen.

[mehr dazu](internal/streams/README.md#stream-vorladen)

### Streaming-Statistiken

Die [WebUI](www/README.md) liefert detaillierte Informationen über alle aktiven Verbindungen, inklusive IP-Adressen, Formate, Protokolle, Anzahl der Pakete und übertragenen Bytes.
Über die [HTTP-API](internal/api/README.md) im [`json`](https://de.wikipedia.org/wiki/JSON)- oder [`dot`](https://de.wikipedia.org/wiki/DOT_(graph_description_language))-Format auf einer interaktiven Verbindungskarte.

![go2rtc webui net](website/public/images/webui-net.png)

## Codecs

Bei Fragen, warum Video oder Audio nicht angezeigt wird, sollten die folgenden Abschnitte gelesen werden.

| Name                              | FFmpeg   | RTSP          | Aliase      |
|-----------------------------------|----------|---------------|-------------|
| Advanced Audio Coding             | `aac`    | MPEG4-GENERIC |             |
| Advanced Video Coding             | `h264`   | H264          | AVC, H.264  |
| G.711 PCM (A-law)                 | `alaw`   | PCMA          | G711A       |
| G.711 PCM (µ-law)                 | `mulaw`  | PCMU          | G711u       |
| High Efficiency Video Coding      | `hevc`   | H265          | HEVC, H.265 |
| Motion JPEG                       | `mpjpeg` | JPEG          |             |
| MPEG-1 Audio Layer III            | `mp3`    | MPA           |             |
| Opus Codec                        | `opus`   | OPUS          |             |
| PCM signed 16-bit big-endian      | `s16be`  | L16           |             |

### Codec-Filter

go2rtc erkennt automatisch, welche Codecs das Gerät für [WebRTC](internal/webrtc/README.md) und [MSE](internal/mp4/README.md) unterstützt.

Für [RTSP](internal/rtsp/README.md), [HTTP Progressive Streaming](internal/mp4/README.md) und [HLS](internal/hls/README.md) geht das nicht.
Beim Erstellen eines Links zu einem Stream kann ein Codec-Filter manuell angehängt werden.
Die Filter funktionieren für alle drei Technologien gleich.
Filter erzeugen keinen neuen Codec, sondern wählen den passenden aus den vorhandenen Quellen aus.
Neue Codecs können per [FFmpeg-Transkodierung](internal/ffmpeg/README.md) zum Stream hinzugefügt werden.

Ohne Filter:

- RTSP liefert nur das erste Video und nur das erste Audio (jeglicher Codec)
- MP4 enthält nur kompatible Codecs (H264, H265, AAC)
- HLS gibt im alten TS-Format aus (H264 ohne Audio)

Beispiele:

- `rtsp://192.168.1.123:8554/camera1?mp4` – nützlich zum Aufzeichnen als MP4-Dateien (z. B. Home Assistant oder Frigate)
- `rtsp://192.168.1.123:8554/camera1?video=h264,h265&audio=aac` – vollständige Version des Filters oben
- `rtsp://192.168.1.123:8554/camera1?video=h264&audio=aac&audio=opus` – H264-Video und zwei getrennte Audiospuren
- `rtsp://192.168.1.123:8554/camera1?video&audio=all` – beliebiger Video-Codec und alle Audio-Codecs als getrennte Spuren
- `http://192.168.1.123:1984/api/stream.m3u8?src=camera1&mp4` – HLS-Stream mit MP4-kompatiblen Codecs (HLS/fMP4)
- `http://192.168.1.123:1984/api/stream.m3u8?src=camera1&mp4=flac` – HLS-Stream mit PCMA/PCMU/PCM-Audio (HLS/fMP4), läuft nicht auf alten Geräten
- `http://192.168.1.123:1984/api/stream.mp4?src=camera1&mp4=flac` – MP4-Datei mit PCMA/PCMU/PCM-Audio, läuft nicht auf alten Geräten (z. B. iOS 12)
- `http://192.168.1.123:1984/api/stream.mp4?src=camera1&mp4=all` – MP4-Datei mit nicht-standardkonformen Audio-Codecs, läuft in manchen Playern nicht

### Codec-Chaos

`AVC/H.264`-Video lässt sich fast überall abspielen. `HEVC/H.265` hat dagegen viele Einschränkungen bei der Unterstützung verschiedener Geräte und Browser.

| Gerät                                                              | WebRTC                                  | MSE                                     | HTTP*                                        | HLS                         |
|--------------------------------------------------------------------|-----------------------------------------|-----------------------------------------|----------------------------------------------|-----------------------------|
| *Latenz*                                                           | beste                                   | mittel                                  | schlecht                                     | schlecht                    |
| Desktop Chrome 136+ <br/> Desktop Edge <br/> Android Chrome 136+   | H264, H265* <br/> PCMU, PCMA <br/> OPUS | H264, H265* <br/> AAC, FLAC* <br/> OPUS | H264, H265* <br/> AAC, FLAC* <br/> OPUS, MP3 | nein                        |
| Desktop Firefox                                                    | H264 <br/> PCMU, PCMA <br/> OPUS        | H264 <br/> AAC, FLAC* <br/> OPUS        | H264 <br/> AAC, FLAC* <br/> OPUS             | nein                        |
| Desktop Safari 14+ <br/> iPad Safari 14+ <br/> iPhone Safari 17.1+ | H264, H265* <br/> PCMU, PCMA <br/> OPUS | H264, H265 <br/> AAC, FLAC*             | **nein!**                                    | H264, H265 <br/> AAC, FLAC* |
| iPhone Safari 14+                                                  | H264, H265* <br/> PCMU, PCMA <br/> OPUS | **nein!**                               | **nein!**                                    | H264, H265 <br/> AAC, FLAC* |
| macOS [Hass App][1]                                                | nein                                    | nein                                    | nein                                         | H264, H265 <br/> AAC, FLAC* |

[1]: https://apps.apple.com/app/home-assistant/id1099568401

- `HTTP*` – HTTP Progressive Streaming, nicht zu verwechseln mit [Progressive Download](https://de.wikipedia.org/wiki/Progressive_Download); die Datei hat keine Größe und kein Ende
- `WebRTC H265` – unterstützt in [Chrome 136+](https://developer.chrome.com/release-notes/136), unterstützt in [Safari 18+](https://developer.apple.com/documentation/safari-release-notes/safari-18-release-notes)
- `MSE iPhone` – unterstützt in [iOS 17.1+](https://webkit.org/blog/14735/webkit-features-in-safari-17-1/)

**Audio**

- go2rtc unterstützt [automatisches Umpacken](#eingebaute-transkodierung) von `PCMA/PCMU/PCM`-Codecs in `FLAC` für MSE/MP4/HLS, damit sie fast überall funktionieren
- **WebRTC**-Audio-Codecs: `PCMU/8000`, `PCMA/8000`, `OPUS/48000/2`
- `OPUS` und `MP3` in **MP4** sind Teil des Standards, aber manche Player unterstützen sie trotzdem nicht (besonders Apple)

**Apple-Geräte**

- alle Apple-Geräte unterstützen HTTP Progressive Streaming nicht
- alte iPhone-Firmwares unterstützen MSE nicht, weil es mit der von Apple erfundenen HTTP-Live-Streaming-Technologie (HLS) konkurriert
- HLS ist die schlechteste Technologie für **Live**-Streaming; sie existiert nur noch wegen iPhones

### Eingebaute Transkodierung

Es gibt keine Pläne, komplexe Transkodierungsalgorithmen in go2rtc einzubauen.
Die [FFmpeg-Quelle](internal/ffmpeg/README.md) macht das hervorragend, inklusive [Hardwarebeschleunigung](https://github.com/AlexxIT/go2rtc/wiki/Hardware-acceleration).

go2rtc hat aber einige einfache Algorithmen. Sie werden automatisch aktiviert; eine zusätzliche Einrichtung ist nicht nötig.

**PCM für MSE/MP4/HLS**

go2rtc kann `PCMA`, `PCMU` und `PCM` in einen MP4-Container packen, sodass sie in allen Browsern und allen eingebauten Playern auf modernen Geräten funktionieren. Inklusive Apple QuickTime:

```text
PCMA/PCMU => PCM => FLAC => MSE/MP4/HLS
```

**PCMA/PCMU für WebRTC umsamplen**

Standardmäßig unterstützt WebRTC nur `PCMA/8000` und `PCMU/8000`. go2rtc kann PCMA- und PCMU-Codecs mit anderer Samplerate automatisch umsamplen. Außerdem kann go2rtc `PCM` zu `PCMA/8000` transkodieren, damit WebRTC es abspielen kann:

```text
PCM/xxx => PCMA/8000 => WebRTC
PCMA/xxx => PCMA/8000 => WebRTC
PCMU/xxx => PCMU/8000 => WebRTC
```

**Wichtig**

- Der FLAC-Codec wird in einem RTSP-Stream nicht unterstützt. Wer Frigate oder Home Assistant zum Aufzeichnen von MP4-Dateien mit PCMA/PCMU/PCM-Audio nutzt, sollte Transkodierung zu AAC einrichten.
- PCMA und PCMU sind SEHR niedrigqualitative Codecs. Sie unterstützen nur 256! verschiedene Klänge. Nur nutzen, wenn es keine andere Möglichkeit gibt.

### Codec-Aushandlung

Beispiel: Ein RTSP-Stream einer [Dahua IPC-K42](https://www.dahuasecurity.com/fr/products/All-Products/Network-Cameras/Wireless-Series/Wi-Fi-Series/4MP/IPC-K42)-Kamera soll im Chrome-Browser angesehen werden.

- Die Kamera unterstützt den Zwei-Wege-Audio-Standard **ONVIF Profile T**
- Die Kamera unterstützt **H264, H265** zum Senden von Video; in den Kameraeinstellungen ist `H264` gewählt
- Die Kamera unterstützt **AAC, PCMU, PCMA** zum Senden von Audio (vom Mikrofon); in den Kameraeinstellungen ist `AAC/16000` gewählt
- Die Kamera unterstützt **AAC, PCMU, PCMA** zum Empfangen von Audio (zum Lautsprecher); hier muss nichts gewählt werden
- Der Browser unterstützt **H264, VP8, VP9, AV1** zum Empfangen von Video; hier muss nichts gewählt werden
- Der Browser unterstützt **OPUS, PCMU, PCMA** zum Senden und Empfangen von Audio; hier muss nichts gewählt werden
- Das Kamera-Audio kann nicht direkt übernommen werden, weil die Audio-Codecs nicht zu den Browser-Codecs passen
    - also Transkodierung per FFmpeg nutzen und diese Einstellung in die YAML-Konfiguration aufnehmen
    - gewählt wurde `OPUS/48000/2`, weil es eine höhere Qualität hat als `PCMU/8000` oder `PCMA/8000`

Nun hat man einen Stream mit zwei Quellen – **RTSP und FFmpeg**:

```yaml
streams:
  dahua:
    - rtsp://admin:password@192.168.1.123/cam/realmonitor?channel=1&subtype=0&unicast=true&proto=Onvif
    - ffmpeg:rtsp://admin:password@192.168.1.123/cam/realmonitor?channel=1&subtype=0#audio=opus
```

**go2rtc** passt die Codecs automatisch über alle Stream-Quellen an den Browser an. Das nennt sich **Multi-Source-Zwei-Wege-Codec-Aushandlung** und ist eine der Hauptfunktionen der App.

**PS:** `PCMU` oder `PCMA` in den Kameraeinstellungen wählen und gar nicht transkodieren. Oder `AAC` für den Hauptstream und `PCMU` für den zweiten Stream wählen und beide RTSP-URLs in die YAML-Konfiguration aufnehmen – auch das funktioniert gut.

## Sicherheit

> [!IMPORTANT]
> Erlangt ein Angreifer Zugriff auf die API, ist man in Gefahr. Über die API kann ein Angreifer unsichere Quellen wie echo und exec nutzen und vollen Zugriff auf den Server erhalten.

Für maximale (paranoide) Sicherheit hat go2rtc spezielle Einstellungen:

```yaml
app:
  # nur erlaubte Module verwenden
  modules: [api, rtsp, webrtc, exec, ffmpeg, mjpeg]

api:
  # nur erlaubte API-Pfade verwenden
  allow_paths: [/api, /api/streams, /api/webrtc, /api/frame.jpeg]
  # Authentifizierung für localhost aktivieren (zusammen mit Benutzername und Passwort)
  local_auth: true

exec:
  # nur erlaubte exec-Pfade verwenden
  allow_paths: [ffmpeg]
```

Standardmäßig startet `go2rtc` die Web-Oberfläche auf Port `1984` und RTSP auf Port `8554` und nutzt Port `8555` für WebRTC-Verbindungen. Diese drei Ports sind aus dem lokalen Netzwerk erreichbar. Jeder im lokalen Netzwerk kann also Video von den Kameras ohne Autorisierung ansehen. Dasselbe gilt für das Home Assistant add-on.

Das ist kein Problem, wenn man dem lokalen Netzwerk genauso vertraut wie ich. Das Verhalten lässt sich aber in `go2rtc.yaml` ändern:

```yaml
api:
  listen: "127.0.0.1:1984" # localhost

rtsp:
  listen: "127.0.0.1:8554" # localhost

webrtc:
  listen: ":8555" # externer TCP/UDP-Port
```

- lokaler Zugriff auf RTSP ist für die [FFmpeg](internal/ffmpeg/README.md)-Integration kein Problem, weil sie lokal auf dem Server läuft
- lokaler Zugriff auf die API ist für das [Home Assistant add-on](#go2rtc-home-assistant-add-on) kein Problem, weil Home Assistant lokal auf demselben Server läuft und die Add-on-WebUI durch Home-Assistant-Authentifizierung geschützt ist ([Ingress-Feature](https://www.home-assistant.io/blog/2019/04/15/hassio-ingress/))
- externer Zugriff auf den WebRTC-TCP-Port ist kein Problem, weil er nur zur Übertragung verschlüsselter Mediendaten genutzt wird
    - trotzdem muss dieser Port für WebRTC im lokalen Netzwerk und im Internet geöffnet sein

Wenn die Web-Oberfläche ohne das Home Assistant add-on geschützt werden soll, ist ein Reverse Proxy wie [Nginx](https://nginx.org/), [Caddy](https://caddyserver.com/) usw. nötig.

PS: Zusätzlich versucht WebRTC, den UDP-Port 8555 zur Übertragung verschlüsselter Medien zu nutzen. Im lokalen Netzwerk funktioniert das problemlos und manchmal auch für externen Zugriff, selbst wenn der Port im Router nicht geöffnet ist ([mehr dazu](https://de.wikipedia.org/wiki/UDP_hole_punching)). Für stabilen externen WebRTC-Zugriff muss Port 8555 im Router für TCP und UDP geöffnet sein.

## Projekte mit go2rtc

- [Home Assistant](https://www.home-assistant.io/) [2024.11+](https://www.home-assistant.io/integrations/go2rtc/) – Open-Source-Home-Automation-Plattform
- [Frigate](https://frigate.video/) [0.12+](https://docs.frigate.video/guides/configuring_go2rtc/) – Open-Source-NVR mit Echtzeit-KI-Objekterkennung
- [camera.ui](https://www.cameraui.com/) – lokale Videoüberwachungsplattform
- [OpenIPC](https://github.com/OpenIPC/firmware/tree/master/general/package/go2rtc) – Open-Source-IP-Kamera-Firmware
- [Advanced Camera Card](https://github.com/dermotduffy/advanced-camera-card) – Custom-Kamera-Karte für Home Assistant
- [wz_mini_hacks](https://github.com/gtxaspec/wz_mini_hacks) – Custom-Firmware für Wyze-Kameras
- [ring-mqtt](https://github.com/tsightler/ring-mqtt) – Ring-zu-MQTT-Brücke
- [lightNVR](https://github.com/opensensor/lightNVR) – schlanker Open-Source-NVR
- [ioBroker.euSec](https://github.com/iobroker-community-adapters/ioBroker.eusec) – [ioBroker](https://www.iobroker.net/)-Adapter zur Steuerung von Eufy-Sicherheitsgeräten
- [EufyP2PStream](https://github.com/oischinger/eufyp2pstream) – P2P-Streaming von Eufy-Kameras
- [MMM-go2rtc](https://github.com/Anonym-tsk/MMM-go2rtc) – Kamera-Streaming-Modul für MagicMirror²

**Pakete und Distributionen**

- [Alpine Linux](https://pkgs.alpinelinux.org/packages?name=go2rtc) – Community-Paket
- [Arch Linux](https://aur.archlinux.org/packages/go2rtc) – AUR-Paket
- [Entware](https://github.com/Entware/entware-go/tree/master/go2rtc) – Paket für eingebettete Geräte
- [Gentoo](https://gpo.zugaina.org/media-video/go2rtc) – Portage-Overlay-Paket
- [NixOS](https://search.nixos.org/packages?query=go2rtc) – Nixpkgs-Paket
- [OpenWrt](https://github.com/openwrt/packages/tree/master/multimedia/go2rtc) – Router-Firmware-Paket
- [Proxmox VE](https://community-scripts.org/scripts/go2rtc) – Community-LXC-Installer
- [QNAP](https://www.myqnap.org/product/go2rtc/) – MyQNAP-Paket
- [Synology NAS](https://synocommunity.com/package/go2rtc) – SynoCommunity-Paket
- [Unraid](https://ca.unraid.net/apps/go2rtc-1tfnm200v6egoc) – Community-Docker-Template
- [Xlings](https://index.xlings.org/packages/go2rtc/) – plattformübergreifendes Paket

## Kamera-Erfahrungen

- [Dahua](https://www.dahuasecurity.com/) – Referenzimplementierung der Streaming-Protokolle, viele Einstellungen, hohe Stream-Qualität, mehrere Streaming-Clients
- [EZVIZ](https://www.ezviz.com/) – schreckliche RTSP-Implementierung, viele Bugs im SDP
- [Hikvision](https://www.hikvision.com/) – viele proprietäre Streaming-Technologien
- [Reolink](https://reolink.com/) – manche Modelle haben eine schreckliche, unbrauchbare RTSP-Implementierung und keine bessere RTMP-Alternative (Kontakt mit Reolink-Support für neue Firmware empfohlen), wenige Einstellungen
- [Sonoff](https://sonoff.tech/) – sehr niedrige Stream-Qualität, keine Einstellungen, nicht die beste Protokollimplementierung
- [TP-Link](https://www.tp-link.com/) – wenige Streaming-Clients, Paketverlust?
- Billige No-Name-Kameras, Wyze Cams, Xiaomi-Kameras mit Hacks (meist `/live/ch00_1` in der RTSP-URL) – schreckliche, aber nutzbare RTSP-Implementierung, niedrige Stream-Qualität, wenige Einstellungen, Paketverlust?

## Tipps

**Apps für geringe RTSP-Verzögerung**

- `ffplay -fflags nobuffer -flags low_delay "rtsp://192.168.1.123:8554/camera1"`
- VLC > Preferences > Input / Codecs > Default Caching Level: Lowest Latency

**Schnappschüsse zu Telegram**

[mehr dazu](https://github.com/AlexxIT/go2rtc/wiki/Snapshot-to-Telegram)
