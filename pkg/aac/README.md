## AAC-LD und AAC-ELD

| Codec   | Rate  | QuickTime | ffmpeg | VLC |
|---------|-------|-----------|--------|-----|
| AAC-LD  | 8000  | ja        | nein   | nein |
| AAC-LD  | 16000 | ja        | nein   | nein |
| AAC-LD  | 22050 | ja        | ja     | nein |
| AAC-LD  | 24000 | ja        | ja     | nein |
| AAC-LD  | 32000 | ja        | ja     | nein |
| AAC-ELD | 8000  | ja        | nein   | nein |
| AAC-ELD | 16000 | ja        | nein   | nein |
| AAC-ELD | 22050 | ja        | ja     | ja   |
| AAC-ELD | 24000 | ja        | ja     | ja   |
| AAC-ELD | 32000 | ja        | ja     | ja   |

## Nützliche Links

- [4.6.20 Enhanced Low Delay Codec](https://csclub.uwaterloo.ca/~ehashman/ISO14496-3-2009.pdf)
- https://stackoverflow.com/questions/40014508/aac-adts-for-aacobject-eld-packets
- https://code.videolan.org/videolan/vlc/-/blob/master/modules/packetizer/mpeg4audio.c
