# HomeKit Secure Video (HKSV) for Frigate

> 🇬🇧 English · 🇩🇪 [Deutsch](HKSV.md)

This fork of [go2rtc](https://github.com/AlexxIT/go2rtc) (v1.11.0 base) adds **HomeKit Secure
Video** recording to the existing go2rtc HomeKit camera export. It can be dropped into an
existing Frigate installation — Frigate itself is not patched.

> **Status: experimental community fork.** HKSV is not merged into upstream go2rtc yet
> (HKSV PRs: [#2130](https://github.com/AlexxIT/go2rtc/pull/2130),
> [#56](https://github.com/skrashevich/go2rtc/pull/56)). This branch is based on go2rtc
> 1.11.0 plus the HKSV patches from `Mo3he/go2rtc`, and only supports **legacy HKSV (H.264, max 1080p)** — not
> HKSV3/H.265. Use at your own risk.

## How it works

Frigate starts go2rtc from
`/usr/local/go2rtc/bin/go2rtc` — unless an executable file `/config/go2rtc` exists, in which
case that file is used instead. The HKSV support lives in the go2rtc binary, so "patching"
Frigate means: put the HKSV binary at `/config/go2rtc` and enable HKSV in
`/config/go2rtc_homekit.yml`. The binary lives in `/config`, so it survives Frigate updates.
Rollback = delete `/config/go2rtc`.

## Requirements

- Frigate installation — **native** (Debian/Proxmox LXC, e.g. Community-Scripts) or **Docker**.
- Frigate with the go2rtc HomeKit export configured (`/config/go2rtc_homekit.yml`), see
  [Frigate HomeKit docs](https://docs.frigate.video/integrations/homekit). The go2rtc run
  script must support the `/config/go2rtc` override (Frigate 0.18.x does).
- An **Apple Home Hub** (Apple TV, HomePod or iPad) on the same network.
- An **iCloud+ plan** with HomeKit Secure Video: 50 GB = 1 camera, 200 GB = 5 cameras,
  2 TB and above = unlimited.
- Camera streams: **H.264**, max **1920x1080** (HKSV limit). AAC audio recommended. Cameras
  with other codecs/resolutions need a transcoded/scaled restream (see Frigate's HomeKit
  docs: `ffmpeg:stream#video=h264#width=1280#height=720#audio=opus/16000`).

## Install

Run this **as root inside the Frigate container** (native LXC: `pct exec <CTID> -- bash`;
Docker: `docker exec -it frigate bash`):

```bash
curl -fsSL https://github.com/iSp33dy/go2rtc/releases/latest/download/go2rtc-hksv-install.sh -o /tmp/install-frigate-hksv.sh
bash /tmp/install-frigate-hksv.sh
```

If the installer aborts with "… not found", the go2rtc HomeKit export in Frigate is
usually not enabled yet (it creates `/config/go2rtc_homekit.yml`), or the commands were
run outside the Frigate container. Set up HomeKit in Frigate first (see
[Frigate HomeKit docs](https://docs.frigate.video/integrations/homekit)), then run the
installer again as root inside the container/LXC.

The script (German messages):

1. checks the Frigate/go2rtc setup,
2. downloads the HKSV binary for your architecture from this repository's latest release,
3. backs up `/config/go2rtc_homekit.yml` (`.bak-<timestamp>`),
4. installs the binary to `/config/go2rtc` (mode 755),
5. adds `hksv: true` and `motion: detect` to every camera under `homekit:` in
   `/config/go2rtc_homekit.yml` (existing keys and pairings are preserved),
6. restarts go2rtc.

For Docker, run `docker restart frigate` afterwards from the host (the installer finds no
systemd service and points this out).

Options:

```text
--motion detect|continuous|api|onvif   motion mode for newly added cameras (default: detect)
--binary PATH                          use a local binary instead of downloading
--no-restart                           do not restart go2rtc
--rollback                             restore the newest config backup and remove /config/go2rtc
```

After installing / restarting, existing cameras stay paired (the device ID, private key and
pairing entries are unchanged from upstream go2rtc). In the Home app open the camera →
**Settings → Recording Options** (iCloud+ and Home Hub required). If a camera does not show
recording options, remove it from Apple Home and pair it again with its setup code.

Camera names in go2rtc are the keys under `homekit:`; each key must match a go2rtc stream
name. Do **not** put `homekit:` in Frigate's config.yml — pairing data must be stored in
`/config/go2rtc_homekit.yml` (Frigate regenerates the rest of the config on every start).

## Configuration

`/config/go2rtc_homekit.yml`:

```yaml
homekit:
  front_door:
    name: Front Door
    pin: "12345678"        # 8 digits; avoid trivial PINs like 12345678
    hksv: true             # enable HomeKit Secure Video
    motion: detect         # detect | continuous | api | onvif
    # motion_threshold: 2.0   # sensitivity for motion: detect (default 2.0)
    # motion_hold_time: 30    # seconds to hold motion after trigger (default 30)
    # recording_resolution: 1280x720  # for non-16:9 cameras
    # speaker: true          # two-way audio (if supported)
    # onvif_url: onvif://user:pass@192.168.1.123  # only for motion: onvif
    # onvif_topic: ObjectAnalytics/Device1Scenario1  # ONVIF event (list allowed)
  backyard:
    name: Backyard
    pin: "66699666"
    hksv: true
    motion: api            # trigger motion externally, e.g. from Frigate
```

Motion modes:

- `detect` — automatic motion detection by analysing H.264 P-frame sizes. Works with any
  H.264 source, no Frigate integration or extra CPU decoding. Tune with `motion_threshold`
  (1.0 = very sensitive, 2.0 default, 3.0–5.0 for busy outdoor scenes).
- `continuous` — MotionDetected is always true; the Home Hub decides what to record.
- `api` — motion is triggered externally via the go2rtc API:

  ```bash
  curl -X POST "http://<frigate>:1984/api/homekit/motion?id=backyard"    # motion on
  curl -X DELETE "http://<frigate>:1984/api/homekit/motion?id=backyard"  # motion off
  curl   "http://<frigate>:1984/api/homekit/motion?id=backyard"          # status
  ```

  You can wire this to Frigate events (MQTT/automation) to only record on object detections.
- `onvif` — go2rtc watches ONVIF motion events (`onvif_url:` optional). `onvif_topic:`
  selects a specific event (e.g. camera analytics) as a substring, also as a list of
  several topics; `onvif_items:` applies when a camera reports events under other names.

Pairing entries (`pairings:`) are written back by go2rtc; do not edit them manually.

## Verify

- `curl http://127.0.0.1:1984/api/homekit` lists the cameras (`paired`, `device_id`, ...).
- `curl http://127.0.0.1:1984/api/homekit?id=<camera>` shows connections.
- In the Home app, the camera should offer recording options and create clips in iCloud
  when motion is reported.

## Rollback

Automatic:

```bash
bash /tmp/install-frigate-hksv.sh --rollback
```

Manual:

```bash
ls -1t /config/go2rtc_homekit.yml.bak-* | head -1
cp -a /config/go2rtc_homekit.yml.bak-<timestamp> /config/go2rtc_homekit.yml
rm -f /config/go2rtc
systemctl restart go2rtc    # or restart the Frigate container
```

## Build from source

```bash
git clone -b hksv https://github.com/iSp33dy/go2rtc.git
cd go2rtc
CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -trimpath -ldflags "-s -w" -o go2rtc-hksv-linux-amd64 .
```

Requires Go 1.24 or newer.

## H.265 and HKSV3

This fork implements **legacy HKSV with H.264 (max. 1080p) only**. **H.265/HEVC is not
supported** — neither as the camera codec for HKSV recording nor as "HKSV3".

- **HKSV3** (the H.265 successor introduced with iOS 27) uses a different stack (WebRTC
  live view, HEVC tiers, CMAF recording upload, developer preview "17.99") and is not
  implemented here. Existing approaches (e.g.
  [go2rtc PR #2343](https://github.com/AlexxIT/go2rtc/pull/2343)) are experimental and
  unreleased; HKSV3 also requires **all home hubs** (Apple TV, HomePod) to run version 27.
- Sources that only deliver **H.265** must be reduced to **H.264 (max. 1080p)** for legacy
  HKSV (FFmpeg transcode), e.g.:

  ```yaml
  streams:
    cam_hksv:
      - ffmpeg:cam#video=h264#hardware#width=1280#height=720
  ```

  So go2rtc does not reduce such streams automatically — the H.264 restream must be
  configured. This costs CPU/GPU; on older or weak hosts (e.g. older Intel Core systems)
  it is not recommended — use the camera's own H.264 source instead.
- **Recommendation:** wait until H.265/HKSV3 support is mature and released in go2rtc;
  until then H.264 is the supported format.

## Limitations / notes

- Legacy HKSV only (H.264, ≤1080p). HKSV3 (iOS 27, H.265) is not included.
- Based on go2rtc 1.11.0 (HKSV code and HomeKit fixes from the HKSV branch of
  [Mo3he/go2rtc](https://github.com/Mo3he/go2rtc/tree/hksv), which follows upstream
  releases continuously).
- Not merged upstream. The HKSV code comes from
  [skrashevich/go2rtc](https://github.com/skrashevich/go2rtc/tree/hksv) and
  [Mo3he/go2rtc](https://github.com/Mo3he/go2rtc/tree/hksv-fold) (PR #56).
- The HKSV accessory adds services to the HomeKit accessory; some Home app versions only
  show recording options after removing and re-adding the camera.
- Motion detection in `detect` mode is based on P-frame sizes, not object detection.

## Credits / license

go2rtc © AlexxIT and contributors — MIT. HKSV implementation © Sergei "svk" Krashevich
(skrashevich) and contributors; fixes by Mo3he. This fork is MIT-licensed, see
[LICENSE](../LICENSE).
