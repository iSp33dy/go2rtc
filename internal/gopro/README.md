# GoPro

[`new in v1.8.3`](https://github.com/AlexxIT/go2rtc/releases/tag/v1.8.3)

Unterstützt das Streamen von [GoPro](https://gopro.com/)-Kameras, die über USB oder Wi-Fi mit Linux, Mac oder Windows verbunden sind.

Unterstützte Modelle: HERO9, HERO10, HERO11, HERO12.  
Unterstützte Betriebssysteme: Linux, Mac, Windows, [HassOS](https://www.home-assistant.io/installation/)

Andere Kameramodelle haben andere APIs. Ich werde versuchen, sie in zukünftigen Versionen hinzuzufügen.

## Konfiguration

- Über USB verbundene Kameras erstellen im System eine neue Netzwerkschnittstelle
- Linux-Nutzer müssen nichts installieren
- Windows-Nutzer sollten den [Netzwerktreiber](https://community.gopro.com/s/article/GoPro-Webcam) installieren
- Wenn die Kamera erkannt wird, aber der Stream nicht startet, musst du die Firewall deaktivieren

1. Kameradresse ermitteln: WebUI > Add > GoPro
2. Kamera zur Konfiguration hinzufügen

```yaml
streams:
  hero12: gopro://172.20.100.51
```

## Nützliche Links

- https://gopro.github.io/OpenGoPro/
