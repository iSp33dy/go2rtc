# Docker

Images werden automatisch über [GitHub Actions](https://github.com/AlexxIT/go2rtc/actions) erstellt und auf [Docker Hub](https://hub.docker.com/r/alexxit/go2rtc) und [GitHub](https://github.com/AlexxIT/go2rtc/pkgs/container/go2rtc) veröffentlicht.

## Versionen

- `alexxit/go2rtc:latest` - neueste Version auf Basis von `alpine` (`amd64`, `386`, `arm/v6`, `arm/v7`, `arm64`) mit Unterstützung für Hardware-Transkodierung für Intel iGPU und Raspberry
- `alexxit/go2rtc:latest-hardware` - neueste Version auf Basis von `debian 13` (`amd64`) mit Unterstützung für Hardware-Transkodierung für Intel iGPU, AMD GPU und NVidia GPU
- `alexxit/go2rtc:latest-rockchip` - neueste Version auf Basis von `debian 12` (`arm64`) mit Unterstützung für Hardware-Transkodierung für Rockchip RK35xx
- `alexxit/go2rtc:master` - neueste instabile Version auf Basis von `alpine`
- `alexxit/go2rtc:master-hardware` - neueste instabile Version auf Basis von `debian 13` (`amd64`)
- `alexxit/go2rtc:master-rockchip` - neueste instabile Version auf Basis von `debian 12` (`arm64`)

## Docker Compose

```yaml
services:
  go2rtc:
    image: alexxit/go2rtc
    network_mode: host       # important for WebRTC, HomeKit, UDP cameras
    privileged: true         # only for FFmpeg hardware transcoding
    restart: unless-stopped  # autorestart on fail or config change from WebUI
    environment:
      - TZ=Atlantic/Bermuda  # timezone in logs
    volumes:
      - "~/go2rtc:/config"   # folder for go2rtc.yaml file (edit from WebUI)
```

## Grundlegendes Deployment

```bash
docker run -d \
  --name go2rtc \
  --network host \
  --privileged \
  --restart unless-stopped \
  -e TZ=Atlantic/Bermuda \
  -v ~/go2rtc:/config \
  alexxit/go2rtc
```

## Deployment mit GPU-Beschleunigung

```bash
docker run -d \
  --name go2rtc \
  --network host \
  --privileged \
  --restart unless-stopped \
  -e TZ=Atlantic/Bermuda \
  --gpus all \
  -v ~/go2rtc:/config \
  alexxit/go2rtc:latest-hardware
```
