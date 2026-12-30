# Ring

[`new in v1.9.13`](https://github.com/AlexxIT/go2rtc/releases/tag/v1.9.13) von [@seydx](https://github.com/seydx)

Dieser Quelltyp unterstützt Ring-Kameras mit [Zwei-Wege-Audio](../../README.md#zwei-wege-audio).

## Konfiguration

Wenn Sie einen `refresh_token` und eine `device_id` haben, können Sie sie in der Konfigurationsdatei `go2rtc.yaml` verwenden.

Andernfalls können Sie die go2rtc-Weboberfläche verwenden und Ihr Ring-Konto hinzufügen (WebUI > Add > Ring). Nach dem Hinzufügen werden alle Ihre Ring-Kameras aufgelistet.

```yaml
streams:
  ring: ring:?device_id=XXX&refresh_token=XXX
  ring_snapshot: ring:?device_id=XXX&refresh_token=XXX&snapshot
```
