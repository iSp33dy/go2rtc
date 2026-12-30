# Google Nest

[`new in v1.6.0`](https://github.com/AlexxIT/go2rtc/releases/tag/v1.6.0)

Der Einfachheit halber empfiehlt es sich, die Nest/WebRTC-Kamera mit [Home Assistant](../hass/README.md) zu verbinden.
Wenn Sie die folgenden Parameter jedoch irgendwie erhalten können, funktioniert die Nest/WebRTC-Quelle auch ohne Home Assistant.

```yaml
streams:
  nest-doorbell: nest:?client_id=***&client_secret=***&refresh_token=***&project_id=***&device_id=***
```
