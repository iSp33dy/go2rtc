# Hardware

Du **BRAUCHST** keine Hardwarebeschleunigung, wenn:

- du die [FFmpeg-Quelle](../README.md) nicht verwendest
- du für die FFmpeg-Quelle nur `#video=copy` verwendest
- du für die FFmpeg-Quelle nur `#audio=...` (beliebiges Audio) transcodierst

Du **BRAUCHST** Hardwarebeschleunigung, wenn du `#video=h264`, `#video=h265` oder `#video=mjpeg` (Video-)Transcoding verwendest.

## Wichtig

- Die Beschleunigung ist standardmäßig deaktiviert, da sie instabil sein kann (dies kann sich in Zukunft ändern)
- go2rtc kann unterstützte Hardwarebeschleunigung automatisch erkennen, wenn sie aktiviert ist
- go2rtc aktiviert Hardware-Dekodierung nur, wenn Hardware-Enkodierung unterstützt wird
- go2rtc verwendet dieselbe GPU für Decoder und Encoder
- Intel und AMD wechseln auf einen Software-Decoder, wenn der Eingabecodec vom Hardware-Decoder nicht unterstützt wird
- NVIDIA schlägt fehl, wenn der Eingabecodec vom Hardware-Decoder nicht unterstützt wird
- Der Raspberry Pi verwendet immer einen Software-Decoder

```yaml
streams:
  # auto select hardware encoder
  camera1_hw: ffmpeg:rtsp://rtsp:12345678@192.168.1.123/av_stream/ch0#video=h264#hardware

  # manual select hardware encoder (vaapi, cuda, v4l2m2m, dxva2, videotoolbox)
  camera1_vaapi: ffmpeg:rtsp://rtsp:12345678@192.168.1.123/av_stream/ch0#video=h264#hardware=vaapi
```

## Docker und Hass-Add-on

Es gibt zwei Versionen des Docker-Containers und des Hass-Add-ons:

- Latest (Alpine) unterstützt die Hardwarebeschleunigung für Intel-iGPU (CPU mit Grafik) und Raspberry Pi.
- Hardware (Debian 12) unterstützt Intel iGPU, AMD GPU und NVIDIA GPU.

## Intel iGPU

**Unterstützt auf:** Windows-Binary, Linux-Binary, Docker, Hass-Add-on.

Wenn du eine Intel Sandy Bridge (2011) CPU mit Grafik hast, verfügst du bereits über Hardware-Dekodierungs-/Enkodierungsunterstützung für `AVC/H.264`.

Wenn du eine Intel Skylake (2015) CPU mit Grafik hast, verfügst du bereits über Hardware-Dekodierungs-/Enkodierungsunterstützung für `AVC/H.264`, `HEVC/H.265` und `MJPEG`.

Mehr dazu [hier](https://en.wikipedia.org/wiki/Intel_Quick_Sync_Video#Hardware_decoding_and_encoding) und [hier](https://en.wikipedia.org/wiki/Intel_Graphics_Technology#Capabilities_(GPU_video_acceleration)).

Linux und Docker:

- Es kann wichtig sein, ein aktuelles Betriebssystem und einen aktuellen Linux-Kernel zu haben. Bei meinem **Debian 10 (Kernel 4.19)** funktionierte es beispielsweise nicht, aber nach dem Update auf **Debian 11 (Kernel 5.10)** war alles in Ordnung.
- Wenn du Probleme hast, prüfe, ob du den Ordner `/dev/dri/` auf deinem Host hast.

Docker-Nutzer sollten die Option `--privileged` zum Container hinzufügen, um Zugriff auf die Hardware zu erhalten.

**PS.** Unterstützt über die [VAAPI](https://trac.ffmpeg.org/wiki/Hardware/VAAPI)-Engine unter Linux und die [DXVA2+QSV](https://trac.ffmpeg.org/wiki/Hardware/QuickSync)-Engine unter Windows.

## AMD GPU

*Ich habe die Hardware nicht, um dies zu testen!!!*

**Unterstützt auf:** Linux-Binary, Docker, Hass-Add-on.

Docker-Nutzer sollten `alexxit/go2rtc:master-hardware` installieren. Docker-Nutzer sollten die Option `--privileged` zum Container hinzufügen, um Zugriff auf die Hardware zu erhalten.

Hass-Add-on-Nutzer sollten die Version **go2rtc master hardware** installieren.

**PS.** Unterstützt über die [VAAPI](https://trac.ffmpeg.org/wiki/Hardware/VAAPI)-Engine.

## NVIDIA GPU

**Unterstützt auf:** Windows-Binary, Linux-Binary, Docker.

Docker-Nutzer sollten `alexxit/go2rtc:master-hardware` installieren.

Mehr dazu [hier](https://docs.frigate.video/configuration/hardware_acceleration) und [hier](https://jellyfin.org/docs/general/administration/hardware-acceleration/#nvidia-hardware-acceleration-on-docker-linux).

**PS.** Unterstützt über die [CUDA](https://trac.ffmpeg.org/wiki/HWAccelIntro#CUDANVENCNVDEC)-Engine.

## Raspberry Pi 3

**Unterstützt auf:** Linux-Binary, Docker, Hass-Add-on.

Ich empfehle nicht, Transcoding auf dem Raspberry Pi 3 zu verwenden. Es ist extrem langsam, selbst mit Hardwarebeschleunigung. Außerdem kann es beim Transcodieren eines 2K+-Streams fehlschlagen.

## Raspberry Pi 4

*Ich habe die Hardware nicht, um dies zu testen!!!*

**Unterstützt auf:** Linux-Binary, Docker, Hass-Add-on.

**PS.** Unterstützt über die [v4l2m2m](https://lalitm.com/hw-encoding-raspi/)-Engine.

## macOS

In meinen Tests ist das Transcoding auf der M1-CPU schneller als auf der M1-GPU. Die Transcoding-Zeit auf der M1-CPU ist besser als die jeder Intel-iGPU und vergleichbar mit einer NVIDIA RTX 2070.

**PS.** Unterstützt über die [videotoolbox](https://trac.ffmpeg.org/wiki/HWAccelIntro#VideoToolbox)-Engine.

## Rockchip

- Es ist wichtig, einen benutzerdefinierten FFmpeg-Build mit Rockchip-Unterstützung von [@nyanmisaka](https://github.com/nyanmisaka/ffmpeg-rockchip) zu verwenden
  - Statische Binaries von [@MarcA711](https://github.com/MarcA711/Rockchip-FFmpeg-Builds/releases/)
- Es ist wichtig, Linux-Kernel 5.10 oder 6.1 zu haben

**Getestet**

- [Orange Pi 3B](https://www.armbian.com/orangepi3b/) mit Armbian 6.1, unterstützt Transcoding von H.264, H.265, MJPEG
