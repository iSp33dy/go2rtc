# WebRTC

## WebRTC-Client

[`neu in v1.3.0`](https://github.com/AlexxIT/go2rtc/releases/tag/v1.3.0)

Dieser Quelltyp unterstützt vier Verbindungsformate.

### Creality

[`neu in v1.9.10`](https://github.com/AlexxIT/go2rtc/releases/tag/v1.9.10)

[Creality](https://www.creality.com/)-3D-Drucker-Kamera. Mehr dazu [hier](https://github.com/AlexxIT/go2rtc/issues/1600).

```yaml
streams:
  creality_k2p: webrtc:http://192.168.1.123:8000/call/webrtc_local#format=creality
```

### go2rtc

Dieses Format wird nur von go2rtc unterstützt. Im Gegensatz zu WHEP unterstützt es asynchrone WebRTC-Verbindungen und Zweiwege-Audio.

```yaml
streams:
  webrtc-go2rtc:    webrtc:ws://192.168.1.123:1984/api/ws?src=camera1
```

### Kinesis

[`neu in v1.6.1`](https://github.com/AlexxIT/go2rtc/releases/tag/v1.6.1)

Unterstützt [Amazon Kinesis Video Streams](https://aws.amazon.com/kinesis/video-streams/) über das WebRTC-Protokoll. Sie müssen die Signalisierungs-WebSocket-URL mit allen Zugangsdaten in den Abfrageparametern, `client_id` und die `ice_servers`-Liste im [JSON-Format](https://developer.mozilla.org/en-US/docs/Web/API/RTCIceServer) angeben.

```yaml
streams:
  webrtc-kinesis:   webrtc:wss://...amazonaws.com/?...#format=kinesis#client_id=...#ice_servers=[{...},{...}]
```

**PS.** Für `kinesis`-Quellen können Sie [echo](../echo/README.md) verwenden, um Verbindungsparameter über `bash`, `python` oder jede andere Skriptsprache zu ermitteln.

### OpenIPC

[`neu in v1.7.0`](https://github.com/AlexxIT/go2rtc/releases/tag/v1.7.0)

Kameras mit der Open-Source-Firmware [OpenIPC](https://openipc.org/).

```yaml
streams:
  webrtc-openipc:   webrtc:ws://192.168.1.123/webrtc_ws#format=openipc#ice_servers=[{"urls":"stun:stun.kinesisvideo.eu-north-1.amazonaws.com:443"}]
```

### SwitchBot

Unterstützt die Verbindung zu [SwitchBot](https://us.switch-bot.com/)-Kameras, die auf Kinesis Video Streams basieren. Konkret umfasst dies [Pan/Tilt Cam Plus 2K](https://us.switch-bot.com/pages/switchbot-pan-tilt-cam-plus-2k) und [Pan/Tilt Cam Plus 3K](https://us.switch-bot.com/pages/switchbot-pan-tilt-cam-plus-3k) sowie [Smart Video Doorbell](https://www.switchbot.jp/products/switchbot-smart-video-doorbell). `Outdoor Spotlight Cam 1080P`, `Outdoor Spotlight Cam 2K`, `Pan/Tilt Cam`, `Pan/Tilt Cam 2K`, `Indoor Cam` basieren auf Tuya, daher ist diese Funktion nicht verfügbar.

```yaml
streams:
  webrtc-switchbot: webrtc:wss://...amazonaws.com/?...#format=switchbot#resolution=hd#play_type=0#client_id=...#ice_servers=[{...},{...}]
```

### WHEP

[WebRTC/WHEP](https://datatracker.ietf.org/doc/draft-murillo-whep/) wird durch den Standard [WebRTC/WISH](https://datatracker.ietf.org/doc/charter-ietf-wish/02/) für WebRTC-Video-/Audio-Viewer ersetzt. Er wird jedoch möglicherweise bereits von einiger Drittanbieter-Software unterstützt. In go2rtc wird er unterstützt.

```yaml
streams:
  webrtc-whep:      webrtc:http://192.168.1.123:1984/api/webrtc?src=camera1
```

### Wyze

[`neu in v1.6.1`](https://github.com/AlexxIT/go2rtc/releases/tag/v1.6.1)

Legacy-Methode zum Verbinden mit [Wyze](https://www.wyze.com/)-Kameras über das WebRTC-Protokoll mittels [docker-wyze-bridge](https://github.com/mrlt8/docker-wyze-bridge). Für native P2P-Unterstützung ohne docker-wyze-bridge siehe [Quelle: Wyze](../wyze/README.md).

```yaml
streams:
  webrtc-wyze:      webrtc:http://192.168.1.123:5000/signaling/camera1?kvs#format=wyze
```

## WebRTC-Server

Was Sie über WebRTC wissen sollten:

- Es ist fast immer eine **direkte [Peer-to-Peer](https://en.wikipedia.org/wiki/Peer-to-peer)-Verbindung** von Ihrem Browser zur go2rtc-App
- Wenn Sie Home Assistant, Frigate, Nginx, Nabu Casa, Cloudflare und andere Software verwenden, sind diese nur **am Aufbau** der Verbindung beteiligt; sie sind **nicht am Übertragen** der Mediendaten beteiligt
- WebRTC-Medien können nicht innerhalb einer HTTP-Verbindung übertragen werden
- Üblicherweise verwendet WebRTC zufällige UDP-Ports auf Client und Server, um eine Verbindung herzustellen
- Üblicherweise verwendet WebRTC öffentliche [STUN](https://en.wikipedia.org/wiki/STUN)-Server, um eine Verbindung außerhalb des LAN herzustellen; diese Server werden nur zum Aufbau einer Verbindung benötigt und sind nicht am Datentransfer beteiligt
- Üblicherweise ermittelt WebRTC automatisch alle Ihre lokalen und öffentlichen Adressen und versucht, eine Verbindung herzustellen

Wenn eine externe Verbindung über STUN verwendet wird:

- Es nutzt die Technologie [UDP hole punching](https://en.wikipedia.org/wiki/UDP_hole_punching), um NAT zu umgehen, selbst wenn Sie Ihren Server nicht für die Welt geöffnet haben
- Für etwa 20 % der Nutzer funktioniert die Technologie wegen [Symmetric NAT](https://tomchen.github.io/symmetric-nat-test/) nicht
- UDP ist nicht geeignet, um 2K- und 4K-Video mit hoher Bitrate über offene Netze zu übertragen, wegen der hohen Verlustrate:
  - https://habr.com/ru/companies/flashphoner/articles/480006/
  - https://www.youtube.com/watch?v=FXVg2ckuKfs

### Konfigurationsempfehlungen

- Standardmäßig verwendet WebRTC sowohl TCP als auch UDP auf Port 8555 für Verbindungen
- Sie können diesen Port für den externen Zugriff verwenden
- Sie können den Port in der YAML-Konfiguration ändern:

```yaml
webrtc:
  listen: ":8555"  # address of your local server and port (TCP/UDP)
```

#### Statische öffentliche IP

- Leiten Sie den Port 8555 auf Ihrem Router weiter (Sie können denselben Port 8555 oder jeden anderen als externen Port verwenden)
- Fügen Sie Ihre externe IP-Adresse und Ihren externen Port zur YAML-Konfiguration hinzu

```yaml
webrtc:
  candidates:
    - 216.58.210.174:8555  # if you have a static public IP address
```

#### Dynamische öffentliche IP

- Leiten Sie den Port 8555 auf Ihrem Router weiter (Sie können denselben Port 8555 oder jeden anderen als externen Port verwenden)
- Fügen Sie das Wort `stun` und den externen Port zur YAML-Konfiguration hinzu
    - go2rtc ermittelt Ihre externe Adresse automatisch über einen STUN-Server

```yaml
webrtc:
  candidates:
    - stun:8555  # if you have a dynamic public IP address
```

#### Schwieriger Weg 1: Eigener TCP-Tunnel

Wenn Sie einen persönlichen [VPS](https://en.wikipedia.org/wiki/Virtual_private_server) haben, können Sie einen TCP-Tunnel erstellen und ihn genauso einrichten wie unter „Statische öffentliche IP“. Verwenden Sie jedoch die IP-Adresse Ihres VPS in der YAML-Konfiguration.

#### Schwieriger Weg 2: TURN-Server verwenden

Wenn Sie einen persönlichen [VPS](https://en.wikipedia.org/wiki/Virtual_private_server) haben, können Sie einen TURN-Server installieren (z. B. [coturn](https://github.com/coturn/coturn), Konfigurations-[Beispiel](https://github.com/AlexxIT/WebRTC/wiki/Coturn-Example)).

```yaml
webrtc:
  ice_servers:
    - urls: [stun:stun.l.google.com:19302]
    - urls: [turn:123.123.123.123:3478]
      username: your_user
      credential: your_pass
```

### Vollständige Konfiguration

**Wichtig!** Dieses Beispiel ist nicht zum Kopieren/Einfügen gedacht!

```yaml
webrtc:
  # fix local TCP or UDP or both ports for WebRTC media
  listen: ":8555"            # address of your local server

  # add additional host candidates manually
  # order is important, the first will have a higher priority
  candidates:
    - 216.58.210.174:8555    # if you have static public IP-address
    - stun:8555              # if you have dynamic public IP-address
    - home.duckdns.org:8555  # if you have domain

  # add custom STUN and TURN servers
  # use `ice_servers: []` to remove defaults and leave it empty
  ice_servers:
    - urls: [ stun:stun1.l.google.com:19302 ]
    - urls: [ turn:123.123.123.123:3478 ]
      username: your_user
      credential: your_pass

  # optional filter list for auto-discovery logic
  # some settings only make sense if you don't specify a fixed UDP port
  filters:
    # list of host candidates from auto-discovery to be sent
    # includes candidates from the `listen` option
    # use `candidates: []` to remove all auto-discovery candidates
    candidates: [ 192.168.1.123 ]

    # enable localhost candidates
    loopback: true

    # list of network types to be used for the connection
    # includes candidates from the `listen` option
    networks: [ udp4, udp6, tcp4, tcp6 ]

    # list of interfaces to be used for the connection
    # includes interfaces from unspecified `listen` option (empty host)
    interfaces: [ eno1 ]

    # list of host IP addresses to be used for the connection
    # includes IPs from unspecified `listen` option (empty host)
    ips: [ 192.168.1.123 ]

    # range for random UDP ports [min, max] to be used for connection
    # not related to the `listen` option
    udp_ports: [ 50000, 50100 ]
```

Standardmäßig verwendet go2rtc für jede **direkte** WebRTC-Verbindung einen **festen TCP**-Port und **feste UDP**-Ports: `listen: ":8555"`.

Sie können einen **festen TCP**-Port und einen **zufälligen UDP**-Port für alle Verbindungen festlegen: `listen: ":8555/tcp"`.

Sie können den TCP-Port auch deaktivieren und nur zufällige UDP-Ports übrig lassen: `listen: ""`.

### Konfigurationsfilter

**Wichtig!** Standardmäßig schließt go2rtc alle Docker-ähnlichen Kandidaten (`172.16.0.0/12`) aus. Dies kann nicht deaktiviert werden.

Filter ermöglichen es Ihnen, unnötige Kandidaten auszuschließen. Zusätzliche Kandidaten machen Ihre Verbindung weder schlechter noch besser. Falsche Filtereinstellungen können jedoch alles zum Scheitern bringen. Lassen Sie diese Einstellung weg, wenn Sie sie nicht verstehen.

Beispielsweise ist go2rtc auf dem Hostsystem installiert. Und es gibt unnötige Schnittstellen. Sie können über die Optionen `interfaces` oder `ips` nur die relevanten behalten. Sie können auch IPv6-Kandidaten ausschließen, wenn Ihr Server sie unterstützt, Ihr Heimnetzwerk jedoch nicht.

```yaml
webrtc:
  listen: ":8555/tcp"         # use fixed TCP port and random UDP ports
  filters:
    ips: [ 192.168.1.2 ]      # IP-address of your server
    networks: [ udp4, tcp4 ]  # skip IPv6, if it's not supported for you
```

Beispielsweise befindet sich go2rtc in einem geschlossenen Docker-Container (z. B. [Frigate](https://frigate.video/)). Sie sollten Docker-Schnittstellen nicht filtern; andernfalls kann go2rtc keinerlei Verbindungen aufbauen. Sie können jedoch die Docker-Kandidaten filtern, da sich niemand mit ihnen verbinden kann.

```yaml
webrtc:
  listen: ":8555"                   # use fixed TCP and UDP ports
  candidates: [ 192.168.1.2:8555 ]  # add manual host candidate (use docker port forwarding)
```

## Streaming-Ingest

### Ingest: Browser

[`neu in v1.3.0`](https://github.com/AlexxIT/go2rtc/releases/tag/v1.3.0)

Sie können den Browser eines beliebigen PCs oder Mobilgeräts in eine IP-Kamera mit Unterstützung für Video und Zweiwege-Audio verwandeln. Oder sogar Ihren PC-Bildschirm übertragen:

1. Erstellen Sie in der `go2rtc.yaml` einen leeren Stream
2. Gehen Sie zur go2rtc-WebUI
3. Öffnen Sie die Seite `links` für Ihren Stream
4. Wählen Sie die Option `camera+microphone` oder `display+speaker`
5. Öffnen Sie die lokale Seite `webrtc` (Ihr go2rtc **sollte über HTTPS laufen!**) oder den `share link` über die [WebTorrent](../webtorrent/README.md)-Technologie (funktioniert standardmäßig über HTTPS)

### Ingest: WHIP

[`neu in v1.3.0`](https://github.com/AlexxIT/go2rtc/releases/tag/v1.3.0)

Sie können **OBS Studio** oder eine andere Broadcast-Software mit Unterstützung für das [WHIP](https://www.ietf.org/archive/id/draft-ietf-wish-whip-01.html)-Protokoll verwenden. Dieser Standard ist noch nicht verabschiedet. Sie können jedoch die OBS-Studio-[Dev-Version](https://github.com/obsproject/obs-studio/actions/runs/3969201209) herunterladen:

- Einstellungen > Stream > Dienst: WHIP > `http://192.168.1.123:1984/api/webrtc?dst=camera1`

## Nützliche Links

- https://www.ietf.org/archive/id/draft-ietf-wish-whip-01.html
- https://www.ietf.org/id/draft-murillo-whep-01.html
- https://github.com/Glimesh/broadcast-box/
- https://github.com/obsproject/obs-studio/pull/7926
- https://misi.github.io/webrtc-c0d3l4b/
- https://github.com/webtorrent/webtorrent/blob/master/docs/faq.md
