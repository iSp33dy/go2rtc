# Wyoming

> [!NOTE]
> Das Format ist in Entwicklung und funktioniert noch nicht stabil.

Dieses Modul bietet Unterstützung für das [Wyoming-Protokoll](https://www.home-assistant.io/integrations/wyoming/), um lokale Sprachassistenten mit [Home Assistant](https://www.home-assistant.io/) zu erstellen.

- go2rtc kann als [Wyoming-Satellite](https://github.com/rhasspy/wyoming-satellite) agieren
- go2rtc kann als [Wyoming External Microphone](https://github.com/rhasspy/wyoming-mic-external) agieren
- go2rtc kann als [Wyoming External Sound](https://github.com/rhasspy/wyoming-snd-external) agieren
- Jede unterstützte Audioquelle mit PCM-Codec kann als Audioeingabe verwendet werden
- Jede unterstützte Zweiwege-Audioquelle mit PCM-Codec kann als Audioausgabe verwendet werden
- Jedes Desktop-/Server-Mikrofon und jeder Lautsprecher kann als Zweiwege-Audioquelle verwendet werden
  - unterstützt jedes Betriebssystem über FFmpeg oder ähnliche Software
  - unterstützt Linux über die alsa-Quelle
- Du kannst das Verhalten mit der integrierten Skript-Engine ändern

## Typische Sprachpipeline

1. Audiostream (MIC)
   - jede Audioquelle mit PCM-Codec-Unterstützung (einschließlich PCMA/PCMU)
2. Sprachaktivitätserkennung (VAD)
3. Wake Word (WAKE)
   - [OpenWakeWord](https://www.home-assistant.io/voice_control/create_wake_word/)
4. Sprach-zu-Text (STT)
   - [Whisper](https://github.com/home-assistant/addons/blob/master/whisper/) 
   - [Vosk](https://github.com/rhasspy/hassio-addons/blob/master/vosk/)
5. Konversationsagent (INTENT)
   - [Home Assistant](https://www.home-assistant.io/integrations/conversation/)
6. Text-zu-Sprache (TTS)
   - [Google Translate](https://www.home-assistant.io/integrations/google_translate/)
   - [Piper](https://github.com/home-assistant/addons/blob/master/piper/)
7. Audiostream (SND)
   - jede Quelle mit Zweiwege-Audio (Backchannel) und PCM-Codec-Unterstützung (einschließlich PCMA/PCMU)

Dank Home Assistant kannst du eine große Anzahl verschiedener Projekte für WAKE, STT, INTENT und TTS verwenden.

Und dank go2rtc kannst du eine große Anzahl verschiedener Technologien für MIC und SND verwenden.

## Konfiguration

Optional kannst du einen WAKE-Dienst angeben. go2rtc beginnt dann erst nach dem WAKE-Wort mit der Audioübertragung an Home Assistant. Wenn keine Verbindung zum WAKE-Dienst möglich ist oder kein solcher angegeben wurde, leitet go2rtc das gesamte Audio an Home Assistant weiter. In diesem Fall muss der WAKE-Dienst in deiner Sprachassistenten-Pipeline konfiguriert sein.

Optional kannst du einen VAD-Schwellenwert angeben. Dann beginnt go2rtc erst nach einem gewissen Audiorauschen mit der Übertragung an den WAKE-Dienst.

Dein Stream muss die Audioübertragung im PCM-Codec (einschließlich PCMA/PCMU) unterstützen.

```yaml
wyoming:
  stream_name_from_streams_section:
    listen: :10700 
    name: "My Satellite"                # optional name
    wake_uri: tcp://192.168.1.23:10400  # optional WAKE service
    vad_threshold: 1                    # optional VAD threshold (from 0.1 to 3.5)
```

Home Assistant -> Einstellungen -> Integrationen -> Hinzufügen -> Wyoming Protocol -> Host + Port aus `go2rtc.yaml`

Wähle ein oder mehrere Wake Words aus:
```yaml
wake_uri: tcp://192.168.1.23:10400?name=alexa_v0.1&name=hey_jarvis_v0.1&name=hey_mycroft_v0.1&name=hey_rhasspy_v0.1&name=ok_nabu_v0.1
```

## Ereignisse

Du kannst die Wyoming-Ereignisbehandlung mit der [expr](../expr/README.md)-Sprache hinzufügen. Zum Beispiel, um TTS auf einem Mediaplayer von HA auszusprechen.

Aktiviere die Logs, um zu sehen, welche Ereignisse auftreten.

So sehen die Standardskripte aus:

```yaml
wyoming:
  script_example:
    event:
      run-satellite: Detect()
      pause-satellite: Stop()
      voice-stopped: Pause()
      audio-stop: PlayAudio() && WriteEvent("played") && Detect()
      error: Detect()
      internal-run: WriteEvent("run-pipeline", '{"start_stage":"wake","end_stage":"tts"}') && Stream()
      internal-detection: WriteEvent("run-pipeline", '{"start_stage":"asr","end_stage":"tts"}') && Stream()
```

Unterstützte Funktionen und Variablen:

- `Detect()` - startet den Prozess der VAD- und WAKE-Wort-Erkennung
- `Stream()` - startet die Übertragung von Audiodaten an den Client (Home Assistant)
- `Stop()` - stoppt und trennt den Stream, ohne die Verbindung zum Client (Home Assistant) zu trennen
- `Pause()` - unterbricht die Audioübertragung vorübergehend, ohne den Stream zu trennen
- `PlayAudio()` - gibt das zuletzt vom Client (Home Assistant) gesendete Audio wieder
- `WriteEvent(type, data)` - sendet ein Ereignis an den Client (Home Assistant)
- `Sleep(duration)` - vorübergehende Skriptpause (z. B. `Sleep('1.5s')`)
- `PlayFile(path)` - gibt Audio aus einer `wav`-Datei wieder
- `Type` - Typ (Name) des Ereignisses
- `Data` - Ereignisdaten im JSON-Format (z. B. `{"text":"how are you"}`)
- Des Weiteren sind weitere Funktionen aus dem [expr](../expr/README.md)-Modul verfügbar (z. B. `fetch`)

Wenn du ein Skript für ein Ereignis schreibst, wird die Standardaktion nicht mehr ausgeführt. Du musst die notwendigen Schritte selbst wiederholen.

Zusätzlich zu den Standardereignissen gibt es zwei weitere Ereignisse:

- `internal-run` - wird nach `Detect()` aufgerufen, wenn VAD erkannt wurde, der WAKE-Dienst aber nicht verfügbar ist
- `internal-detection` - wird nach `Detect()` aufgerufen, wenn das WAKE-Wort erkannt wurde

**Beispiel 1.** Du möchtest eine Sounddatei abspielen, wenn ein Wake Word erkannt wird (nur `wav` wird unterstützt):

- Die Funktionen `PlayFile` und `PlayAudio` werden synchron ausgeführt; die folgenden Schritte werden erst nach deren Abschluss ausgeführt

```yaml
wyoming:
  script_example:
    event:
      internal-detection: PlayFile('/media/beep.wav') && WriteEvent("run-pipeline", '{"start_stage":"asr","end_stage":"tts"}') && Stream()
```

**Beispiel 2.** Du möchtest TTS auf einem Home Assistant-Mediaplayer abspielen:

Jedes Ereignis hat einen `Type` und `Data` im JSON-Format. Du kannst deren Werte in Skripten verwenden.

- Im Schritt `synthesize` rufen wir den Wert von `text` ab und rufen die HA-REST-API auf
- Im Schritt `audio-stop` rufen wir die Dauer des TTS in Sekunden ab, warten diese Zeit ab und starten die Pipeline erneut

```yaml
wyoming:
  script_example:
    event:
      synthesize: |
        let text = fromJSON(Data).text;
        let token = 'eyJhbGci...';
        fetch('http://localhost:8123/api/services/tts/speak', {
          method: 'POST',
          headers: {'Authorization': 'Bearer '+token,'Content-Type': 'application/json'},
          body: toJSON({
            entity_id: 'tts.google_translate_com',
            media_player_entity_id: 'media_player.google_nest',
            message: text,
            language: 'en',
          }),
        }).ok
      audio-stop: |
        let timestamp = fromJSON(Data).timestamp;
        let delay = string(timestamp)+'s';
        Sleep(delay) && WriteEvent("played") && Detect()
```

## Konfigurationsbeispiele

Satellite auf einem Windows-Server mit FFmpeg und FFplay.

```yaml
streams:
  satellite_win:
    - exec:ffmpeg -hide_banner -f dshow -i "audio=Microphone (High Definition Audio Device)" -c pcm_s16le -ar 16000 -ac 1 -f wav -
    - exec:ffplay -hide_banner -nodisp -probesize 32 -f s16le -ar 22050 -#backchannel=1#audio=s16le/22050

wyoming:
  satellite_win:
    listen: :10700
    name: "Windows Satellite"
    wake_uri: tcp://192.168.1.23:10400
    vad_threshold: 1
```

Satellite an einer Dahua-Kamera mit Zweiwege-Audio-Unterstützung.

```yaml
streams:
  dahua_camera:
    - rtsp://admin:password@192.168.1.123/cam/realmonitor?channel=1&subtype=1&unicast=true&proto=Onvif

wyoming:
  dahua_camera:
    listen: :10700
    name: "Dahua Satellite"
    wake_uri: tcp://192.168.1.23:10400
    vad_threshold: 1
```

Satellite mit externem Wyoming-Mikrofon und -Sound.

```yaml
streams:
  wyoming_external:
     - wyoming://192.168.1.23:10600                # wyoming-mic-external
     - wyoming://192.168.1.23:10601?backchannel=1  # wyoming-snd-external

wyoming:
   wyoming_external:
    listen: :10700
    name: "Wyoming Satellite"
    wake_uri: tcp://192.168.1.23:10400
    vad_threshold: 1
```

## Externes Wyoming-Mikrofon und -Sound

Fortgeschrittene Nutzer, die das Projekt [Wyoming Satellite](https://github.com/rhasspy/wyoming-satellite) nutzen möchten, können go2rtc als [Wyoming External Microphone](https://github.com/rhasspy/wyoming-mic-external) oder [Wyoming External Sound](https://github.com/rhasspy/wyoming-snd-external) verwenden.

**go2rtc.yaml**

```yaml
streams:
  wyoming_mic_external:
    - exec:ffmpeg -hide_banner -f dshow -i "audio=Microphone (High Definition Audio Device)" -c pcm_s16le -ar 16000 -ac 1 -f wav -
  wyoming_snd_external:
    - exec:ffplay -hide_banner -nodisp -probesize 32 -f s16le -ar 22050 -#backchannel=1#audio=s16le/22050

wyoming:
  wyoming_mic_external:
    listen: :10600
    mode: mic
  wyoming_snd_external:
    listen: :10601
    mode: snd
```

**docker-compose.yml**

```yaml
version: "3.8"
services:
  satellite:
    build: wyoming-satellite  # https://github.com/rhasspy/wyoming-satellite
    ports:
      - "10700:10700"
    command:
      - "--name"
      - "my satellite"
      - "--mic-uri"
      - "tcp://192.168.1.23:10600"
      - "--snd-uri"
      - "tcp://192.168.1.23:10601"
      - "--debug"
```

## Externe Wyoming-Quelle

**go2rtc.yaml**

```yaml
streams:
  wyoming_external:
    - wyoming://192.168.1.23:10600
    - wyoming://192.168.1.23:10601?backchannel=1
```

**docker-compose.yml**

```yaml
version: "3.8"
services:
   microphone:
      build: wyoming-mic-external  # https://github.com/rhasspy/wyoming-mic-external
      ports:
         - "10600:10600"
      devices:
         - /dev/snd:/dev/snd
      group_add:
         - audio
      command:
         - "--device"
         - "sysdefault"
         - "--debug"
   playback:
      build: wyoming-snd-external  # https://github.com/rhasspy/wyoming-snd-external
      ports:
         - "10601:10601"
      devices:
         - /dev/snd:/dev/snd
      group_add:
         - audio
      command:
         - "--device"
         - "sysdefault"
         - "--debug"
```

## Debug

```yaml
log:
  wyoming: trace
```
