# HLS

[`new in v1.1.0`](https://github.com/AlexxIT/go2rtc/releases/tag/v1.1.0)

[HLS](https://en.wikipedia.org/wiki/HTTP_Live_Streaming) ist die schlechteste Technologie für Echtzeit-Streaming. 
Sie kann nur auf Geräten nützlich sein, die keine modernere Technologie wie [WebRTC](../webrtc/README.md) oder [MP4](../mp4/README.md) unterstützen.

Die go2rtc-Implementierung weicht von den Standards ab und funktioniert möglicherweise nicht mit allen Playern.

API-Beispiele:

- HLS/TS-Stream: `http://192.168.1.123:1984/api/stream.m3u8?src=camera1` (H264)
- HLS/fMP4-Stream: `http://192.168.1.123:1984/api/stream.m3u8?src=camera1&mp4` (H264, H265, AAC)

Mehr dazu unter [Codec-Filter](../../README.md#codec-filter).

## Nützliche Links

- https://walterebert.com/playground/video/hls/
