# WebTorrent

> [!NOTE]
> Dieser Abschnitt muss noch verbessert werden.

## WebTorrent-Client

[`new in v1.3.0`](https://github.com/AlexxIT/go2rtc/releases/tag/v1.3.0)

Diese Quelle kann einen Stream von einem anderen go2rtc über das [WebTorrent](https://en.wikipedia.org/wiki/WebTorrent)-Protokoll beziehen.

### Client-Konfiguration

```yaml
streams:
  webtorrent1: webtorrent:?share=huofssuxaty00izc&pwd=k3l2j9djeg8v8r7e
```

## WebTorrent Server

[`new in v1.3.0`](https://github.com/AlexxIT/go2rtc/releases/tag/v1.3.0)

Dieses Modul unterstützt:

- Beliebige lokale Streams über die [WebTorrent](https://webtorrent.io/)-Technologie teilen
- Einen beliebigen [eingehenden Stream](../webrtc/README.md#ingest-browser) von PC oder Mobilgerät über die [WebTorrent](https://webtorrent.io/)-Technologie beziehen
- Eine beliebige Remote-go2rtc-Quelle über die [WebTorrent](https://webtorrent.io/)-Technologie beziehen

Sicher und kostenlos. Sie müssen keinen öffentlichen Zugang zum go2rtc-Server öffnen. In einigen Fällen (symmetrisches NAT) müssen Sie jedoch möglicherweise externen Zugriff auf das [WebRTC-Modul](../webrtc/README.md) einrichten.

Um einen Freigabe-Link oder einen eingehenden Link zu erzeugen, gehen Sie zur go2rtc-WebUI (Seite „Stream-Links“). Dieser Link ist **temporär** und funktioniert nach einem Neustart von go2rtc nicht mehr!

### Server-Konfiguration

Sie können dauerhafte externe Links in der go2rtc-Konfiguration erstellen:

```yaml
webtorrent:
  shares:
    super-secret-share:  # share name, should be unique among all go2rtc users!
      pwd: super-secret-password
      src: rtsp-dahua1   # stream name from streams section
```

Beispiel-Link: `https://go2rtc.org/webtorrent/#share=02SNtgjKXY&pwd=wznEQqznxW&media=video+audio`
