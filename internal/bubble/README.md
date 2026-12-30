# Bubble

[`new in v1.6.1`](https://github.com/AlexxIT/go2rtc/releases/tag/v1.6.1)

Privates Format einiger Kameras von [dvr163.com](http://help.dvr163.com/) und [eseecloud.com](http://www.eseecloud.com/).

## Konfiguration

- Sie können `username`, `password`, `port`, `ch` und `stream` weglassen, wenn sie den Standardwerten entsprechen
- Richten Sie für verschiedene Kanäle und Streams separate Streams ein

```yaml
streams:
  camera1: bubble://username:password@192.168.1.123:34567/bubble/live?ch=0&stream=0
```
