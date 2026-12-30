# HTTP API

Die HTTP API ist der zentrale Teil für die Interaktion mit der Anwendung. Standardadresse: `http://localhost:1984/`.

Die HTTP API ist im [OpenAPI](../../website/api/openapi.yaml)-Format beschrieben. Sie kann im [interaktiven Viewer](https://go2rtc.org/api/) erkundet werden. Die WebSocket API ist [hier](ws/README.md) beschrieben.

Die statischen HTML- und JS-Dateien des Projekts befinden sich im Ordner [www](../../www/README.md). Ein externer Entwickler kann sie als Grundlage für die Integration von go2rtc in sein Projekt oder für die Entwicklung einer eigenen Weboberfläche für go2rtc verwenden.

Der Inhalt des Ordners `www` wird beim Bauen in go2rtc eingebettet, Sie können jedoch über die Konfiguration einen externen Ordner als Quelle für statische Dateien angeben.

## Konfiguration

**Wichtig!** go2rtc leitet Anfragen von localhost und Unix-Sockets ohne HTTP-Autorisierung durch, auch wenn Sie eine solche konfiguriert haben. Es liegt in Ihrer Verantwortung, einen sicheren externen Zugriff auf die API einzurichten. Bei fehlerhafter Konfiguration kann ein Angreifer Zugriff auf Ihre Kameras und sogar auf Ihren Server erhalten.

- Sie können die HTTP API mit `listen: ""` deaktivieren und beispielsweise nur das RTSP-Client/Server-Protokoll verwenden
- Sie können die HTTP API mit der Einstellung `listen: "127.0.0.1:1984"` nur auf localhost aktivieren
- Sie können `base_path` der API ändern und go2rtc unter einer Unter-URL Ihres Haupt-Webservers hosten
- Alle Dateien aus `static_dir` werden unter dem Wurzelpfad bereitgestellt: `/`
- Sie können den Inhalt des TLS-Zertifikats/Schlüssels direkt oder den Pfad zu Dateien angeben

```yaml
api:
  listen: ":1984"    # default ":1984", HTTP API port ("" - disabled)
  username: "admin"  # default "", Basic auth for WebUI
  password: "pass"   # default "", Basic auth for WebUI
  local_auth: true   # default false, Enable auth check for localhost requests
  base_path: "/rtc"  # default "", API prefix for serving on suburl (/api => /rtc/api)
  static_dir: "www"  # default "", folder for static files (custom web interface)
  origin: "*"        # default "", allow CORS requests (only * supported)
  tls_listen: ":443" # default "", enable HTTPS server
  tls_cert: |        # default "", PEM-encoded fullchain certificate for HTTPS
    -----BEGIN CERTIFICATE-----
    ...
    -----END CERTIFICATE-----
  tls_key: |         # default "", PEM-encoded private key for HTTPS
    -----BEGIN PRIVATE KEY-----
    ...
    -----END PRIVATE KEY-----
  unix_listen: "/tmp/go2rtc.sock"  # default "", unix socket listener for API
```

**PS:**

- MJPEG über WebSocket spielt besser als natives MJPEG, wegen eines Chrome-[Bugs](https://bugs.chromium.org/p/chromium/issues/detail?id=527446)
- MP4 über WebSocket wurde nur für Apple iOS entwickelt, da es kein Datei-Streaming unterstützt
