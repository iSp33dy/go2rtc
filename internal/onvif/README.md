# ONVIF

## ONVIF-Client

[`new in v1.5.0`](https://github.com/AlexxIT/go2rtc/releases/tag/v1.5.0)

Die Quelle ist nicht besonders nützlich, wenn du die RTSP- und Snapshot-Links für deine Kamera bereits kennst. Sie kann aber nützlich sein, wenn du sie nicht kennst.

Die Webseite **WebUI > Add** unterstützt die ONVIF-Autoerkennung. Dein Server muss sich im selben Subnetz wie die Kamera befinden. Wenn du Docker verwendest, musst du "network host" verwenden.

```yaml
streams:
  dahua1: onvif://admin:password@192.168.1.123
  reolink1: onvif://admin:password@192.168.1.123:8000
  tapo1: onvif://admin:password@192.168.1.123:2020
```

## ONVIF-Server

Eine gewöhnliche Kamera hat eine einzelne Videoquelle (`GetVideoSources`) und zwei Profile (`GetProfiles`).

Go2rtc hat eine Videoquelle und ein Profil pro Stream.

## Getestete Clients

Go2rtc funktioniert als ONVIF-Server:

- Happytime ONVIF-Client (Windows)
- Home Assistant ONVIF-Integration (Linux)
- Onvier (Android)
- ONVIF Device Manager (Windows)

PS. Unterstützt nur den TCP-Transport für das RTSP-Protokoll. UDP- und HTTP-Transporte werden noch nicht unterstützt.

## Getestete Kameras

Go2rtc funktioniert als ONVIF-Client:

- Dahua IPC-K42
- OpenIPC
- Reolink RLC-520A
- TP-Link Tapo TC60
