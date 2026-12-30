# Tuya

[`new in v1.9.13`](https://github.com/AlexxIT/go2rtc/releases/tag/v1.9.13) von [@seydx](https://github.com/seydx)

[Tuya](https://www.tuya.com/) ist ein proprietäres Kameraprotokoll mit **Zweiwege-Audio**-Unterstützung. go2rtc unterstützt `Tuya Smart API` und `Tuya Cloud API`.

**Tuya Smart API (empfohlen)**:
- **Konten von Smart Life werden NICHT unterstützt**; du musst ein Tuya-Smart-Konto erstellen. Wenn die Kameras bereits in der Smart-Life-App hinzugefügt wurden, musst du sie entfernen und erneut in der [Tuya Smart](https://play.google.com/store/apps/details?id=com.tuya.smart)-App hinzufügen.
- Kameras können über die go2rtc-Weboberfläche mit einem Tuya-Smart-Konto gefunden werden (Add > Tuya > Region auswählen und E-Mail-Adresse sowie Passwort eingeben > Login).

**Tuya Cloud API**:
- Erfordert die Einrichtung eines Cloud-Projekts in der Tuya Developer Platform.
- Rufe `device_id`, `client_id`, `client_secret` und `uid` von der [Tuya IoT Platform](https://iot.tuya.com/) ab. [Hier ist eine Anleitung](https://xzetsubou.github.io/hass-localtuya/cloud_api/).
- Bitte stelle sicher, dass du den `IoT Video Live Stream`-Service (kostenlose Testversion) in der Tuya Developer Platform abonniert hast, sonst funktioniert der Stream nicht (Tuya Developer Platform > Service API > Authorize > IoT Video Live Stream).

## Konfiguration

Verwende den Parameter `resolution`, um den Stream auszuwählen (nicht alle Kameras unterstützen einen `hd`-Stream über WebRTC, selbst wenn die Kamera es tut):
- `hd` - HD-Stream (Standard)
- `sd` - SD-Stream

```yaml
streams:
  # Tuya Smart API: WebRTC main stream (use Add > Tuya to discover the URL)
  tuya_main:
    - tuya://protect-us.ismartlife.me?device_id=XXX&email=XXX&password=XXX

  # Tuya Smart API: WebRTC sub stream (use Add > Tuya to discover the URL)
  tuya_sub:
    - tuya://protect-us.ismartlife.me?device_id=XXX&email=XXX&password=XXX&resolution=sd

  # Tuya Cloud API: WebRTC main stream
  tuya_webrtc:
   - tuya://openapi.tuyaus.com?device_id=XXX&uid=XXX&client_id=XXX&client_secret=XXX
  
  # Tuya Cloud API: WebRTC sub stream
  tuya_webrtc_sd:
   - tuya://openapi.tuyaus.com?device_id=XXX&uid=XXX&client_id=XXX&client_secret=XXX&resolution=sd
```
