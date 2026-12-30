# MPEG

Dieses Modul stellt eine [HTTP-API](../api/README.md) bereit für:
 
- Streaming-Ausgabe im Format `mpegts`.
- Streaming-Ausgabe im Format `adts`.
- Streaming-Eingang im Format `mpegts`.

## MPEG-TS-Server

```shell
ffplay http://localhost:1984/api/stream.ts?src=camera1
```

## ADTS-Server

```shell
ffplay http://localhost:1984/api/stream.aac?src=camera1
```

## Streaming-Eingang

```shell
ffmpeg -re -i BigBuckBunny.mp4 -c copy -f mpegts http://localhost:1984/api/stream.ts?dst=camera1
```
