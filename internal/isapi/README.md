# Hikvision ISAPI

[`new in v1.3.0`](https://github.com/AlexxIT/go2rtc/releases/tag/v1.3.0)

Dieser Quelltyp unterstützt nur Rückkanal-Audio für das [Hikvision ISAPI](https://tpp.hikvision.com/download/ISAPI_OTAP)-Protokoll. Daher sollte er als zweite Quelle zusätzlich zum RTSP-Protokoll verwendet werden.

## Konfiguration

```yaml
streams:
  hikvision1:
    - rtsp://admin:password@192.168.1.123:554/Streaming/Channels/101
    - isapi://admin:password@192.168.1.123:80/
```
