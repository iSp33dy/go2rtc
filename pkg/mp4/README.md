## Fragmentiertes MP4

```
ffmpeg -i "rtsp://..." -movflags +frag_keyframe+separate_moof+default_base_moof+empty_moov -frag_duration 1 -c copy -t 5 sample.mp4
```

- movflags frag_keyframe 
  Beginnt bei jedem Video-Keyframe ein neues Fragment.
- frag_duration duration
  Erstellt Fragmente, die duration Mikrosekunden lang sind.
- movflags separate_moof
  Schreibt für jeden Track ein separates moof-Atom (Movie Fragment).
- movflags default_base_moof
  Ähnlich wie bei omit_tfhd_offset vermeidet dieses Flag das Schreiben des absoluten Feldes base_data_offset in tfhd-Atomen, nutzt dafür aber das neue Flag default-base-is-moof.

https://ffmpeg.org/ffmpeg-formats.html#Options-13

## HEVC

| Browser     | avc1 | hvc1 | hev1 |
|-------------|------|------|------|
 | Mac Chrome  | +    | -    | +    |
 | Mac Safari  | +    | +    | -    |
 | iOS 15?     | +    | +    | -    |
 | Mac Firefox | +    | -    | -    |
 | iOS 12      | +    | -    | -    |
 | Android 13  | +    | -    | -    |

## Nützliche Links

- https://stackoverflow.com/questions/63468587/what-hevc-codec-tag-to-use-with-fmp4-hvc1-or-hev1
- https://stackoverflow.com/questions/32152090/encode-h265-to-hvc1-codec
- https://jellyfin.org/docs/general/clients/codec-support.html
- https://github.com/StaZhu/enable-chromium-hevc-hardware-decoding
- https://developer.mozilla.org/ru/docs/Web/Media/Formats/codecs_parameter
- https://gstreamer-devel.narkive.com/rhkUolp2/rtp-dts-pts-result-in-varying-mp4-frame-durations
