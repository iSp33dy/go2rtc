# Pinggy

[Pinggy](https://pinggy.io/) – praktischer Dienst für öffentliche Tunnel zu Ihren lokalen Diensten.

**Funktionen:**

- Ein kostenloses Konto erfordert keine Registrierung.
- Es erfordert keinen Download von Binärdateien von Drittanbietern und funktioniert über das SSH-Protokoll.
- Funktioniert mit den Protokollen HTTP, TCP und UDP.
- Erstellt HTTPS für Ihre HTTP-Dienste.

> [!IMPORTANT]
> Ein kostenloses Konto erstellt einen Tunnel mit einer zufälligen Adresse, der nur eine Stunde lang funktioniert. Er ist NUR für Testzwecke geeignet.

> [!CAUTION]
> Öffentlicher Zugriff auf go2rtc ohne Autorisierung gefährdet Ihr gesamtes Heimnetzwerk. Verwenden Sie dies mit Vorsicht.

**Warum:**

- Es ist einfach, HTTPS zum Testen von Zwei-Wege-Audio einzurichten.
- Es ist einfach zu prüfen, ob externer Zugriff über WebRTC-Technologie funktionieren wird.
- Es ist einfach, direkten Zugriff auf Ihre RTSP- oder HTTP-Kamera für den go2rtc-Entwickler freizugeben. Wenn ein solcher Zugriff zur Fehlerbehebung Ihres Problems erforderlich ist.

## Konfiguration

Nach dem Start finden Sie öffentliche Links im go2rtc-Log.

**Tunnel zur go2rtc-WebUI.**

```yaml
pinggy:
  tunnel: http://localhost:1984
```

**Tunnel zur RTSP-Kamera.**

Sie haben beispielsweise eine Kamera: `rtsp://admin:password@192.168.1.123/cam/realmonitor?channel=1&subtype=0`

```yaml
pinggy:
  tunnel: tcp://192.168.10.91:554
```

In den go2rtc-Logs erhalten Sie eine ähnliche Ausgabe:

```
16:17:43.167 INF [pinggy] proxy url=tcp://abcde-123-123-123-123.a.free.pinggy.link:12345
```

Jetzt haben Sie einen funktionierenden Stream:

```
rtsp://admin:password@abcde-123-123-123-123.a.free.pinggy.link:12345/cam/realmonitor?channel=1&subtype=0
```
