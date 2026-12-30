# DVR-IP

[`new in v1.2.0`](https://github.com/AlexxIT/go2rtc/releases/tag/v1.2.0)

Privates Format von DVR-IP NVR, NetSurveillance, Sofia-Protokoll (NETsurveillance ActiveX-Plugin XMeye SDK).

## Konfiguration

- Sie können `username`, `password`, `port`, `channel` und `subtype` weglassen, wenn sie den Standardwerten entsprechen
- Richten Sie separate Streams für verschiedene Kanäle ein
- Verwenden Sie `subtype=0` für den Hauptstream und `subtype=1` für den Extra1-Stream
- Nur das TCP-Protokoll wird unterstützt

```yaml
streams:
  only_stream: dvrip://username:password@192.168.1.123:34567?channel=0&subtype=0
  only_tts: dvrip://username:password@192.168.1.123:34567?backchannel=1
  two_way_audio:
    - dvrip://username:password@192.168.1.123:34567?channel=0&subtype=0
    - dvrip://username:password@192.168.1.123:34567?backchannel=1
```
