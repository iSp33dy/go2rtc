## PCM

**RTSP**

- PayloadType=10 - L16/44100/2 - lineares PCM, 16 Bit, Big Endian
- PayloadType=11 - L16/44100/1 - lineares PCM, 16 Bit, Big Endian

https://en.wikipedia.org/wiki/RTP_payload_formats

**Apple QuickTime**

- `raw` - 16-Bit-Daten werden im Little-Endian-Format gespeichert
- `twos` - 16-Bit-Daten werden im Big-Endian-Format gespeichert
- `sowt` - 16-Bit-Daten werden im Little-Endian-Format gespeichert
- `in24` - bezeichnet 24 Bit, Big Endian
- `in32` - bezeichnet 32 Bit, Big Endian
- `fl32` - bezeichnet 32-Bit-Gleitkomma-PCM
- `fl64` - bezeichnet 64-Bit-Gleitkomma-PCM
- `alaw` - bezeichnet logarithmisches A-law-PCM
- `ulaw` - bezeichnet logarithmisches mu-law-PCM

https://wiki.multimedia.cx/index.php/PCM

**FFmpeg RTSP**

```
pcm_s16be, 44100 Hz, stereo => 10
pcm_s16be, 48000 Hz, stereo => 96 L16/48000/2
pcm_s16be, 44100 Hz, mono   => 11

pcm_s16le, 48000 Hz, stereo => 96 (b=AS:1536)
pcm_s16le, 44100 Hz, stereo => 96 (b=AS:1411)
pcm_s16le, 16000 Hz, stereo => 96 (b=AS:512)
pcm_s16le, 8000 Hz, stereo  => 96 (b=AS:256)

pcm_s16le, 48000 Hz, mono   => 96 (b=AS:768)
pcm_s16le, 44100 Hz, mono   => 96 (b=AS:705)
pcm_s16le, 16000 Hz, mono   => 96 (b=AS:256)
pcm_s16le, 8000 Hz, mono    => 96 (b=AS:128)
```
