# Echo

Manche Quellen können einen dynamischen Link haben. Dann musst du ihn mit einem Bash- oder Python-Skript abrufen. Dein Skript sollte einen Link zur Quelle ausgeben. RTSP, FFmpeg oder jede andere unterstützte Quelle.

Nutzer von **Docker** und dem **Home Assistant Add-on** haben `python3`, `curl` und `jq` vorinstalliert.

## Konfiguration

```yaml
streams:
  apple_hls: echo:python3 hls.py https://developer.apple.com/streaming/examples/basic-stream-osx-ios5.html
```

## Python-Bibliotheken installieren

Nutzer von **Docker** und dem **Hass-Add-on** haben `python3` ohne zusätzliche Bibliotheken wie [requests](https://requests.readthedocs.io/) oder andere vorinstalliert. Wenn du weitere Bibliotheken benötigst, musst du sie im Ordner deines Skripts installieren:

1. Installiere [SSH & Web Terminal](https://github.com/hassio-addons/addon-ssh)
2. Gehe zur WebUI des Add-ons
3. Installiere die Bibliothek: `pip install requests -t /config/echo`
4. Lege dein Skript in `/config/echo/myscript.py` ab
5. Verwende dein Skript als Quelle `echo:python3 /config/echo/myscript.py`

## Beispiel: Apple HLS

```yaml
streams:
  apple_hls: echo:python3 hls.py https://developer.apple.com/streaming/examples/basic-stream-osx-ios5.html
```

**hls.py**

```python
import re
import sys
from urllib.parse import urljoin
from urllib.request import urlopen

html = urlopen(sys.argv[1]).read().decode("utf-8")
url = re.search(r"https.+?m3u8", html)[0]

html = urlopen(url).read().decode("utf-8")
m = re.search(r"^[a-z0-1/_]+\.m3u8$", html, flags=re.MULTILINE)
url = urljoin(url, m[0])

# ffmpeg:https://devstreaming-cdn.apple.com/videos/streaming/examples/bipbop_16x9/gear1/prog_index.m3u8#video=copy
print("ffmpeg:" + url + "#video=copy")
```
