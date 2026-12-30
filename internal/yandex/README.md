# Yandex

Quelle zum Empfangen eines Streams von der neuen [Yandex-IP-Kamera](https://alice.yandex.ru/smart-home/security/ipcamera).

## Yandex-Token abrufen

1. Installieren Sie die HomeAssistant-Integration [YandexStation](https://github.com/AlexxIT/YandexStation).
2. Kopieren Sie das Token aus dem HomeAssistant-Konfigurationsordner: `/config/.storage/core.config_entries`, Schlüssel: `"x_token"`.

## Geräte-ID abrufen

1. Öffnen Sie diesen Link in einem beliebigen Browser: https://iot.quasar.yandex.ru/m/v3/user/devices
2. Kopieren Sie die ID Ihrer Kamera, Schlüssel: `"id"`.

## Konfiguration

```yaml
streams:
  yandex_stream: yandex:?x_token=XXXX&device_id=XXXX
  yandex_snapshot: yandex:?x_token=XXXX&device_id=XXXX&snapshot
  yandex_snapshot_custom_size: yandex:?x_token=XXXX&device_id=XXXX&snapshot=h=540
```
