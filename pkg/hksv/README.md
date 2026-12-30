# hksv - HomeKit Secure Video-Bibliothek für Go

`hksv` ist eine eigenständige Go-Bibliothek, die HKSV-Aufzeichnung (HomeKit Secure Video), Bewegungserkennung und die Funktionalität eines HAP-(HomeKit Accessory Protocol)-Kamerasevers implementiert. Sie kann unabhängig von go2rtc in jedem Go-Projekt verwendet werden, das HKSV-Unterstützung benötigt.

## Autor

Sergei "svk" Krashevich <svk@svk.su>

## Funktionen

- **HKSV-Aufzeichnung** - Fragmentiertes MP4-(fMP4)-Muxing mit GOP-basierter Pufferung, gesendet über HDS (HomeKit DataStream)
- **Bewegungserkennung** - Analyse der P-Frame-Größe mit EMA-(Exponential Moving Average)-Basiswert und konfigurierbarem Schwellenwert
- **HAP-Server** - Vollständiges HomeKit-Pairing (SRP), verschlüsselte Kommunikation, Zubehörverwaltung
- **Proxy-Modus** - Transparenter Proxy für vorhandene HomeKit-Kameras
- **Live-Streaming** - Erweiterbare Schnittstelle für RTP/SRTP-Liveansicht (eigene Implementierung mitbringen)
- **Keine internen Abhängigkeiten** - Hängt nur von `pkg/`-Paketen ab, niemals von `internal/`

## Architektur

```
pkg/hksv/
    hksv.go          - Server, Config, interfaces (StreamProvider, PairingStore, etc.)
    consumer.go      - HKSVConsumer: fMP4 muxer + GOP buffer + HDS sender
    session.go       - hksvSession: HDS DataStream lifecycle management
    motion.go        - MotionDetector: P-frame based motion detection
    helpers.go       - Helper functions for ID/name generation
    consumer_test.go - Consumer tests and benchmarks
    motion_test.go   - Motion detector tests and benchmarks
```

### Abhängigkeitsgraph

```
pkg/hksv/
  -> pkg/core         (Consumer, Connection, Media, Codec, Receiver, Sender)
  -> pkg/hap          (Server, Conn, Accessory, Character)
  -> pkg/hap/hds      (Conn, Session - encrypted DataStream)
  -> pkg/hap/camera   (TLV8 structs, services, accessory factories)
  -> pkg/hap/tlv8     (marshal/unmarshal)
  -> pkg/homekit      (ServerHandler, ProxyHandler, HandlerFunc)
  -> pkg/mp4          (Muxer - fMP4)
  -> pkg/h264         (IsKeyframe, RTPDepay, RepairAVCC)
  -> pkg/aac          (RTPDepay)
  -> pkg/mdns         (ServiceEntry for mDNS advertisement)
  -> github.com/pion/rtp
  -> github.com/rs/zerolog
  -> ZERO imports from internal/
```

## Schnellstart

### Minimale HKSV-Kamera

```go
package main

import (
    "net/http"

    "github.com/AlexxIT/go2rtc/pkg/hap"
    "github.com/AlexxIT/go2rtc/pkg/hksv"
    "github.com/AlexxIT/go2rtc/pkg/mdns"
    "github.com/rs/zerolog"
    "github.com/rs/zerolog/log"
)

func main() {
    logger := log.Output(zerolog.ConsoleWriter{Out: os.Stderr})

    srv, err := hksv.NewServer(hksv.Config{
        StreamName: "my-camera",
        Pin:        "27041991",
        HKSV:       true,
        MotionMode: "detect",
        Streams:    &myStreamProvider{},
        Store:      &myPairingStore{},
        Snapshots:  &mySnapshotProvider{},
        Logger:     logger,
        Port:       8080,
    })
    if err != nil {
        logger.Fatal().Err(err).Msg("failed to create server")
    }

    // Register HAP endpoints
    http.HandleFunc(hap.PathPairSetup, func(w http.ResponseWriter, r *http.Request) {
        srv.Handle(w, r)
    })
    http.HandleFunc(hap.PathPairVerify, func(w http.ResponseWriter, r *http.Request) {
        srv.Handle(w, r)
    })

    // Advertise via mDNS
    entry := srv.MDNSEntry()
    go mdns.Serve(mdns.ServiceHAP, []*mdns.ServiceEntry{entry})

    // Start HTTP server
    logger.Info().Msg("HomeKit camera running on :8080")
    http.ListenAndServe(":8080", nil)
}
```

### HKSV-Kamera mit Live-Streaming

```go
srv, err := hksv.NewServer(hksv.Config{
    StreamName: "my-camera",
    Pin:        "27041991",
    HKSV:       true,
    MotionMode: "detect",

    // Required interfaces
    Streams:    &myStreamProvider{},
    Store:      &myPairingStore{},
    Snapshots:  &mySnapshotProvider{},
    LiveStream: &myLiveStreamHandler{}, // enables live view in Home app
    Logger:     logger,
    Port:       8080,
})
```

### Einfache Kamera (kein HKSV, nur Live-Streaming)

```go
srv, err := hksv.NewServer(hksv.Config{
    StreamName: "basic-cam",
    Pin:        "27041991",
    HKSV:       false, // no HKSV recording

    Streams:    &myStreamProvider{},
    LiveStream: &myLiveStreamHandler{},
    Logger:     logger,
    Port:       8080,
})
```

### Proxy-Modus (transparenter Proxy für eine vorhandene HomeKit-Kamera)

```go
srv, err := hksv.NewServer(hksv.Config{
    StreamName: "proxied-cam",
    Pin:        "27041991",
    ProxyURL:   "homekit://192.168.1.100:51827?device_id=AA:BB:CC:DD:EE:FF&...",

    Logger: logger,
    Port:   8080,
})
```

### HomeKit-Türklingel

```go
srv, err := hksv.NewServer(hksv.Config{
    StreamName: "my-doorbell",
    Pin:        "27041991",
    CategoryID: "doorbell", // creates doorbell accessory
    HKSV:       true,
    MotionMode: "detect",

    Streams:   &myStreamProvider{},
    Store:     &myPairingStore{},
    Snapshots: &mySnapshotProvider{},
    Logger:    logger,
    Port:      8080,
})

// Trigger doorbell press from external event
srv.TriggerDoorbell()
```

## Schnittstellen

Die Bibliothek nutzt Dependency Injection über vier Schnittstellen. Sie implementieren diese, um `hksv` mit Ihrer eigenen Stream-Verwaltung, Speicherung und Medien-Pipeline zu verbinden.

### StreamProvider (erforderlich)

Verbindet HKSV-Consumer mit Ihren Video-/Audio-Streams.

```go
type StreamProvider interface {
    // AddConsumer connects a consumer to the named stream.
    // The consumer implements core.Consumer (AddTrack, WriteTo, Stop).
    AddConsumer(streamName string, consumer core.Consumer) error

    // RemoveConsumer disconnects a consumer from the named stream.
    RemoveConsumer(streamName string, consumer core.Consumer)
}
```

**Beispielimplementierung:**

```go
type myStreamProvider struct {
    streams map[string]*Stream // your stream registry
}

func (p *myStreamProvider) AddConsumer(name string, cons core.Consumer) error {
    stream, ok := p.streams[name]
    if !ok {
        return fmt.Errorf("stream not found: %s", name)
    }
    return stream.AddConsumer(cons)
}

func (p *myStreamProvider) RemoveConsumer(name string, cons core.Consumer) {
    if stream, ok := p.streams[name]; ok {
        stream.RemoveConsumer(cons)
    }
}
```

### PairingStore (optional)

Speichert HomeKit-Pairing-Daten über Neustarts hinweg. Wenn `nil`, gehen Pairings beim Neustart verloren und das Gerät muss erneut gepaart werden.

```go
type PairingStore interface {
    SavePairings(streamName string, pairings []string) error
}
```

**Beispielimplementierung (JSON-Datei):**

```go
type filePairingStore struct {
    path string
}

func (s *filePairingStore) SavePairings(name string, pairings []string) error {
    data := map[string][]string{name: pairings}
    b, err := json.Marshal(data)
    if err != nil {
        return err
    }
    return os.WriteFile(s.path, b, 0644)
}
```

### SnapshotProvider (optional)

Erzeugt JPEG-Snapshots für HomeKit-`/resource`-Anfragen (angezeigt in der Timeline der Home-App und in Benachrichtigungen). Wenn `nil`, sind keine Snapshots verfügbar.

```go
type SnapshotProvider interface {
    GetSnapshot(streamName string, width, height int) ([]byte, error)
}
```

**Beispielimplementierung (ffmpeg):**

```go
type ffmpegSnapshotProvider struct {
    streams map[string]*Stream
}

func (p *ffmpegSnapshotProvider) GetSnapshot(name string, w, h int) ([]byte, error) {
    stream := p.streams[name]
    if stream == nil {
        return nil, errors.New("stream not found")
    }

    // Capture one keyframe from the stream
    frame, err := stream.CaptureKeyframe()
    if err != nil {
        return nil, err
    }

    // Convert to JPEG using ffmpeg
    return ffmpegToJPEG(frame, w, h)
}
```

### LiveStreamHandler (optional)

Verarbeitet Live-Streaming-Anfragen der Home-App (RTP/SRTP-Setup). Wenn `nil`, ist nur die HKSV-Aufzeichnung verfügbar (keine Liveansicht).

```go
type LiveStreamHandler interface {
    // SetupEndpoints handles a SetupEndpoints request (HAP characteristic 118).
    // Creates the RTP/SRTP consumer, returns the response value.
    SetupEndpoints(conn net.Conn, offer *camera.SetupEndpointsRequest) (any, error)

    // GetEndpointsResponse returns the current endpoints response (for GET requests).
    GetEndpointsResponse() any

    // StartStream starts RTP streaming with the given configuration.
    // The connTracker is used to register/unregister the live stream connection
    // on the HKSV server (for connection tracking and MarshalJSON).
    StartStream(streamName string, conf *camera.SelectedStreamConfiguration, connTracker ConnTracker) error

    // StopStream stops a stream matching the given session ID.
    StopStream(sessionID string, connTracker ConnTracker) error
}

type ConnTracker interface {
    AddConn(v any)
    DelConn(v any)
}
```

**Beispielimplementierung (SRTP-basiert):**

```go
type srtpLiveStreamHandler struct {
    mu       sync.Mutex
    consumer *homekit.Consumer
    srtp     *srtp.Server
    streams  map[string]*Stream
}

func (h *srtpLiveStreamHandler) SetupEndpoints(conn net.Conn, offer *camera.SetupEndpointsRequest) (any, error) {
    consumer := homekit.NewConsumer(conn, h.srtp)
    consumer.SetOffer(offer)

    h.mu.Lock()
    h.consumer = consumer
    h.mu.Unlock()

    answer := consumer.GetAnswer()
    v, err := tlv8.MarshalBase64(answer)
    return v, err
}

func (h *srtpLiveStreamHandler) GetEndpointsResponse() any {
    h.mu.Lock()
    consumer := h.consumer
    h.mu.Unlock()
    if consumer == nil {
        return nil
    }
    answer := consumer.GetAnswer()
    v, _ := tlv8.MarshalBase64(answer)
    return v
}

func (h *srtpLiveStreamHandler) StartStream(streamName string, conf *camera.SelectedStreamConfiguration, ct hksv.ConnTracker) error {
    h.mu.Lock()
    consumer := h.consumer
    h.mu.Unlock()
    if consumer == nil {
        return errors.New("no consumer")
    }
    if !consumer.SetConfig(conf) {
        return errors.New("wrong config")
    }

    ct.AddConn(consumer)
    stream := h.streams[streamName]
    if err := stream.AddConsumer(consumer); err != nil {
        return err
    }

    go func() {
        _, _ = consumer.WriteTo(nil) // blocks until stream ends
        stream.RemoveConsumer(consumer)
        ct.DelConn(consumer)
    }()

    return nil
}

func (h *srtpLiveStreamHandler) StopStream(sessionID string, ct hksv.ConnTracker) error {
    h.mu.Lock()
    consumer := h.consumer
    h.mu.Unlock()
    if consumer != nil && consumer.SessionID() == sessionID {
        _ = consumer.Stop()
    }
    return nil
}
```

## Config-Referenz

```go
type Config struct {
    // Required
    StreamName string           // stream identifier (used for lookups)
    Pin        string           // HomeKit pairing PIN, e.g. "27041991" (default)
    Port       uint16           // HAP HTTP port
    Logger     zerolog.Logger   // structured logger
    Streams    StreamProvider   // stream registry (required for HKSV/live/motion)

    // Optional - server identity
    Name          string   // mDNS display name (auto-generated from DeviceID if empty)
    DeviceID      string   // MAC-like ID, e.g. "AA:BB:CC:DD:EE:FF" (auto-generated if empty)
    DevicePrivate string   // ed25519 private key hex (auto-generated if empty)
    CategoryID    string   // "camera" (default), "doorbell", "bridge", or numeric
    Pairings      []string // pre-existing pairings from storage

    // Optional - mode
    ProxyURL string // if set, acts as transparent proxy (no local accessory)
    HKSV     bool   // enable HKSV recording support

    // Optional - motion detection
    MotionMode      string  // "api" (external trigger), "continuous" (always on), "detect" (P-frame analysis)
    MotionThreshold float64 // ratio threshold for "detect" mode (default 2.0, lower = more sensitive)

    // Optional - hardware
    Speaker *bool // include Speaker service for 2-way audio (default false)

    // Optional - metadata
    UserAgent string // for mDNS TXTModel field
    Version   string // for accessory firmware version

    // Optional - persistence and features
    Store      PairingStore     // nil = pairings not persisted
    Snapshots  SnapshotProvider // nil = no snapshot support
    LiveStream LiveStreamHandler // nil = no live streaming (HKSV recording only)
}
```

## Bewegungserkennung

Die Bibliothek enthält einen integrierten, auf P-Frames basierenden Bewegungserkenner, der ohne jedes externe Bewegungserkennungssystem funktioniert.

### Funktionsweise

1. Während einer **Aufwärmphase** (30 P-Frames) ermittelt der Detektor einen Basiswert für die durchschnittliche Frame-Größe mithilfe eines schnellen EMA (alpha=0.1).
2. Nach der Aufwärmphase wird jede P-Frame-Größe mit dem mit dem Schwellenwert multiplizierten Basiswert verglichen.
3. Wenn `frame_size > baseline * threshold`, wird Bewegung erkannt.
4. Die Bewegung bleibt nach dem letzten auslösenden Frame für eine **Haltezeit** (30 Sekunden) aktiv.
5. Nach dem Ende der Bewegung gibt es eine **Abkühlphase** (5 Sekunden), bevor neue Bewegung erkannt werden kann.
6. Der Basiswert wird in Ruhephasen kontinuierlich mit langsamem EMA (alpha=0.02) aktualisiert.
7. Die FPS werden alle 150 Frames neu kalibriert, um ein genaues Timing für Halte- und Abkühlzeit zu gewährleisten.

### Bewegungsmodi

| Modus | Beschreibung |
|------|-------------|
| `"api"` | Bewegung wird extern über `srv.SetMotionDetected(true/false)` ausgelöst |
| `"detect"` | Automatische P-Frame-Analyse (beginnt mit der ersten Home-Hub-Verbindung) |
| `"continuous"` | Meldet alle 30 Sekunden dauerhaft Bewegung (für Tests/Daueraufnahme) |

### MotionDetector eigenständig verwenden

Der `MotionDetector` kann unabhängig als `core.Consumer` verwendet werden:

```go
onMotion := func(detected bool) {
    if detected {
        log.Println("Motion started!")
        // start recording, send notification, etc.
    } else {
        log.Println("Motion ended")
    }
}

detector := hksv.NewMotionDetector(2.0, onMotion, logger)

// Attach to a stream (detector implements core.Consumer)
err := stream.AddConsumer(detector)

// Blocks until Stop() is called
go func() {
    detector.WriteTo(nil)
}()

// Later, stop the detector
detector.Stop()
```

## Server-API

### Bewegungssteuerung

```go
// Check current motion status
detected := srv.MotionDetected()

// Trigger motion detected (for "api" mode or external sensors)
srv.SetMotionDetected(true)

// Clear motion
srv.SetMotionDetected(false)

// Trigger doorbell press event
srv.TriggerDoorbell()
```

### Verbindungsverfolgung

```go
// Register a connection (for monitoring/JSON output)
srv.AddConn(conn)

// Unregister a connection
srv.DelConn(conn)
```

### Pairing-Verwaltung

```go
// Add a new pairing (called automatically during HAP pair-setup)
srv.AddPair(clientID, publicKey, hap.PermissionAdmin)

// Remove a pairing
srv.DelPair(clientID)

// Get client's public key (used by HAP pair-verify)
pubKey := srv.GetPair(clientID)
```

### JSON-Serialisierung

Der Server implementiert `json.Marshaler` zur Statusmeldung:

```go
b, _ := json.Marshal(srv)
// {"name":"go2rtc-A1B2","device_id":"AA:BB:CC:DD:EE:FF","paired":1,"category_id":"17","connections":[...]}

// If not paired, includes setup_code and setup_id for QR code generation
// {"name":"go2rtc-A1B2","device_id":"AA:BB:CC:DD:EE:FF","setup_code":"195-50-224","setup_id":"A1B2"}
```

### mDNS-Ankündigung

```go
entry := srv.MDNSEntry()

// Start mDNS advertisement
go mdns.Serve(mdns.ServiceHAP, []*mdns.ServiceEntry{entry})
```

## Hilfsfunktionen

Für deterministische ID-Erzeugung aus Stream-Namen:

```go
// Generate a display name from a seed
name := hksv.CalcName("", "my-camera")
// => "go2rtc-A1B2" (deterministic from seed)

name = hksv.CalcName("My Camera", "")
// => "My Camera" (uses provided name)

// Generate a MAC-like device ID
deviceID := hksv.CalcDeviceID("", "my-camera")
// => "AA:BB:CC:DD:EE:FF" (deterministic from seed)

// Generate an ed25519 private key
privateKey := hksv.CalcDevicePrivate("", "my-camera")
// => []byte{...} (deterministic 64-byte ed25519 key)

// Generate a setup ID for QR codes
setupID := hksv.CalcSetupID("my-camera")
// => "A1B2"

// Convert category string to HAP constant
catID := hksv.CalcCategoryID("doorbell")
// => "18" (hap.CategoryDoorbell)
```

## Mehrere Kameras

Sie können mehrere HKSV-Kameras auf einem einzigen Port betreiben. Jede Kamera erhält ihren eigenen mDNS-Eintrag und wird über den Hostnamen aufgelöst:

```go
cameras := []string{"front-door", "backyard", "garage"}
var entries []*mdns.ServiceEntry

for _, name := range cameras {
    srv, _ := hksv.NewServer(hksv.Config{
        StreamName: name,
        Pin:        "27041991",
        HKSV:       true,
        MotionMode: "detect",
        Streams:    provider,
        Logger:     logger,
        Port:       8080,
    })

    entry := srv.MDNSEntry()
    entries = append(entries, entry)

    // Map hostname -> server for HTTP routing
    host := entry.Host(mdns.ServiceHAP)
    handlers[host] = srv
}

// Single HTTP server handles all cameras
http.HandleFunc(hap.PathPairSetup, func(w http.ResponseWriter, r *http.Request) {
    if srv := handlers[r.Host]; srv != nil {
        srv.Handle(w, r)
    }
})
http.HandleFunc(hap.PathPairVerify, func(w http.ResponseWriter, r *http.Request) {
    if srv := handlers[r.Host]; srv != nil {
        srv.Handle(w, r)
    }
})

go mdns.Serve(mdns.ServiceHAP, entries)
http.ListenAndServe(":8080", nil)
```

## HKSV-Aufnahmeablauf

Das Verständnis des Aufnahmeablaufs hilft beim Debugging:

```
1. Home Hub discovers camera via mDNS
2. Home Hub connects -> PairSetup (first time) or PairVerify (subsequent)
3. On PairVerify success:
   - If motion="detect": MotionDetector starts consuming the video stream
   - If motion="continuous": prepareHKSVConsumer() + startContinuousMotion()
4. Motion detected -> SetMotionDetected(true) -> HAP event notification
5. Home Hub receives motion event -> sets up HDS DataStream:
   - SetCharacteristic(TypeSetupDataStreamTransport) -> TCP listener created
   - Home Hub connects to TCP port -> encrypted HDS connection established
   - hksvSession created
6. Home Hub opens dataSend stream:
   - handleOpen() -> takes prepared consumer (or creates new one)
   - consumer.Activate() -> sends fMP4 init segment over HDS
   - H264 keyframes trigger GOP flush -> mediaFragment sent over HDS
7. Home Hub closes dataSend -> handleClose() -> consumer stopped
8. Motion timeout -> SetMotionDetected(false)
```

## Beispiel-CLI-Anwendung

Das Verzeichnis `example/` enthält eine eigenständige CLI-Anwendung, die jede RTSP-Kamera als HKSV-Kamera in HomeKit exportiert.

### Bauen & Ausführen

```bash
# Run directly
go run ./pkg/hksv/example -url rtsp://camera:554/stream

# Or build a binary
go build -o hksv-camera ./pkg/hksv/example
./hksv-camera -url rtsp://admin:pass@192.168.1.100:554/h264
```

### Flags

| Flag | Standard | Beschreibung |
|------|---------|-------------|
| `-url` | (erforderlich) | RTSP-Stream-URL |
| `-pin` | `27041991` | HomeKit-Pairing-PIN |
| `-port` | `0` (automatisch) | HAP-HTTP-Port |
| `-motion` | `detect` | Bewegungsmodus: `detect`, `continuous`, `api` |
| `-threshold` | `2.0` | Bewegungsempfindlichkeit (niedriger = empfindlicher) |
| `-pairings` | `pairings.json` | Datei zur Persistenz der HomeKit-Pairings |

### Funktionsweise

1. Verbindet sich mit der RTSP-Quelle und entdeckt die verfügbaren Tracks (H264/AAC)
2. Erstellt einen HKSV-Server mit HAP-Pairing und verschlüsselter Kommunikation
3. Kündigt die Kamera per mDNS an — sie erscheint in der Home-App
4. Bei Bewegungserkennung öffnet der Home Hub einen HDS DataStream und zeichnet fMP4-Fragmente auf
5. Pairings werden in einer JSON-Datei gespeichert, damit die Kamera Neustarts übersteht

### Architektur

```
RTSP Camera ──► rtsp.Conn (Producer)
                    │
                    ▼
              streamProvider ◄── hksv.Server
              (AddConsumer)       │       │
                    │             ▼       ▼
                    ├── MotionDetector   HKSVConsumer
                    │   (P-frame EMA)   (fMP4 → HDS)
                    │         │               │
                    │         ▼               ▼
                    │    HAP event →     Home Hub
                    │    motion notify   records video
                    │
                    └── mDNS advertisement
```

## Tests

```bash
# Run all tests
go test ./pkg/hksv/...

# Run with verbose output
go test -v ./pkg/hksv/...

# Run benchmarks
go test -bench=. ./pkg/hksv/...

# Run specific test
go test -v -run TestMotionDetector_BasicTrigger ./pkg/hksv/...
```

## Anforderungen

- Go 1.22+
- Abhängigkeiten: `github.com/pion/rtp`, `github.com/rs/zerolog` (plus go2rtc-`pkg/`-Pakete)
