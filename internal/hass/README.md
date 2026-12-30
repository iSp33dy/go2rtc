# Hass

Unterstützt den Import von Kamera-Links aus [Home Assistant](https://www.home-assistant.io/)-Konfigurationsdateien:

- [Generic Camera](https://www.home-assistant.io/integrations/generic/), Einrichtung über die GUI
- [HomeKit Camera](https://www.home-assistant.io/integrations/homekit_controller/)
- [ONVIF](https://www.home-assistant.io/integrations/onvif/)
- [Roborock](https://github.com/humbertogontijo/homeassistant-roborock)-Saugroboter mit Kamera

## Konfiguration

```yaml
hass:
  config: "/config"  # skip this setting if you are a Home Assistant add-on user

streams:
  generic_camera: hass:Camera1  # Settings > Integrations > Integration Name
  aqara_g3: hass:Camera-Hub-G3-AB12
```

### WebRTC-Kameras

[`new in v1.6.0`](https://github.com/AlexxIT/go2rtc/releases/tag/v1.6.0)

Alle Kameras im WebRTC-Format werden unterstützt. Derzeit unterstützt Home Assistant in diesem Format jedoch nur einige [Nest](https://www.home-assistant.io/integrations/nest/)-Kameras.

**Wichtig.** Die Nest-API erlaubt es nur, einen Link zu einem Stream für 5 Minuten abzurufen.
Verwende dies nicht mit Frigate! Wenn der Stream abläuft, verbraucht Frigate innerhalb von Sekunden den gesamten verfügbaren RAM auf deinem Rechner.
Es wird empfohlen, die [Nest-Quelle](../nest/README.md) zu verwenden - sie unterstützt die Verlängerung des Streams.

```yaml
streams:
  # link to Home Assistant Supervised
  hass-webrtc1: hass://supervisor?entity_id=camera.nest_doorbell
  # link to external Home Assistant with Long-Lived Access Tokens
  hass-webrtc2: hass://192.168.1.123:8123?entity_id=camera.nest_doorbell&token=eyXYZ...
```

### RTSP-Kameras

Standardmäßig erlaubt die Home Assistant API nicht, einen dynamischen RTSP-Link zu einem Kamera-Stream abzurufen. [Diese Methode](https://github.com/felipecrs/hass-expose-camera-stream-source#importing-cameras-from-home-assistant-to-go2rtc-or-frigate) kann dies umgehen.
