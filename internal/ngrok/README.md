# ngrok

Mit der ngrok-Integration erhalten Sie externen Zugriff auf Ihre Streams, wenn Ihre Internetverbindung hinter einer privaten IP-Adresse liegt.

- Für zwei verschiedene Dinge benötigen Sie möglicherweise externen Zugriff:
    - WebRTC-Streams (tunneln Sie den WebRTC-TCP-Port, z. B. 8555)
    - go2rtc-Weboberfläche (tunneln Sie den API-HTTP-Port, z. B. 1984)
- ngrok unterstützt die Autorisierung für Ihre Weboberfläche
- ngrok fügt Ihrer Weboberfläche automatisch HTTPS hinzu

Der kostenlose ngrok-Tarif hat folgende Einschränkungen:

- Sie können eine kostenlose Domain für die Bereitstellung der Weboberfläche reservieren, aber die erhaltene TCP-Adresse ist immer zufällig und ändert sich bei jedem Neustart des ngrok-Agenten (kein Problem für WebRTC-Streams)
- Sie können mehrere Ports von einem einzigen Agenten weiterleiten, aber im kostenlosen Tarif können Sie nur einen ngrok-Agenten ausführen

go2rtc ermittelt automatisch Ihre externe TCP-Adresse (wenn Sie sie in der ngrok-Konfiguration aktivieren) und verwendet sie für WebRTC-Verbindungen (wenn Sie sie in der WebRTC-Konfiguration aktivieren).

Sie müssen den [ngrok-Agenten](https://ngrok.com/download) für Ihr Betriebssystem manuell herunterladen und sich beim [ngrok-Dienst](https://ngrok.com/signup) registrieren.

**Tunnel nur für WebRTC-Streams**

Sie müssen Ihren [ngrok-Authtoken](https://dashboard.ngrok.com/get-started/your-authtoken) und den WebRTC-TCP-Port zu YAML hinzufügen:

```yaml
ngrok:
  command: ngrok tcp 8555 --authtoken eW91IHNoYWxsIG5vdCBwYXNzCnlvdSBzaGFsbCBub3QgcGFzcw
```

**Tunnel für WebRTC und Weboberfläche**

Sie müssen eine Konfigurationsdatei `ngrok.yaml` erstellen und sie zur go2rtc-Konfiguration hinzufügen:

```yaml
ngrok:
  command: ngrok start --all --config ngrok.yaml
```

Beispiel für die ngrok-Konfiguration:

```yaml
version: "2"
authtoken: eW91IHNoYWxsIG5vdCBwYXNzCnlvdSBzaGFsbCBub3QgcGFzcw
tunnels:
  api:
    addr: 1984  # use the same port as in the go2rtc config
    proto: http
    basic_auth:
      - admin:password  # you can set login/pass for your web interface
  webrtc:
    addr: 8555  # use the same port as in the go2rtc config
    proto: tcp
```

Weitere Details zur ngrok-Konfigurationsdatei finden Sie in der [ngrok-Agent-Dokumentation](https://ngrok.com/docs/agent/config/).
