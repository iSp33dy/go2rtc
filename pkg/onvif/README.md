## Profile

- Profil A - Für die Zugriffskontroll-Konfiguration
- Profil C - Für Türsteuerung und Ereignisverwaltung
- Profil S - Für einfaches Video-Streaming
  - Video-Streaming und Konfiguration
- Profil T - Für erweitertes Video-Streaming
  - H.264-/H.265-Videokompression
  - Bildeinstellungen
  - Bewegungsalarm- und Manipulationsereignisse
  - Metadaten-Streaming
  - Bidirektionales Audio

## Dienste

https://www.onvif.org/profiles/specifications/

- https://www.onvif.org/ver10/device/wsdl/devicemgmt.wsdl
- https://www.onvif.org/ver20/imaging/wsdl/imaging.wsdl
- https://www.onvif.org/ver10/media/wsdl/media.wsdl

## TMP

|                        | Dahua   | Reolink | TP-Link |
|------------------------|---------|---------|---------|
| GetCapabilities        | ohne Authentifizierung | ohne Authentifizierung | ohne Authentifizierung |
| GetServices            | ohne Authentifizierung | ohne Authentifizierung | ohne Authentifizierung |
| GetServiceCapabilities | ohne Authentifizierung | ohne Authentifizierung | Authentifizierung    |
| GetSystemDateAndTime   | ohne Authentifizierung | ohne Authentifizierung | ohne Authentifizierung |
| GetNetworkInterfaces   | Authentifizierung    | Authentifizierung    | Authentifizierung    |
| GetDeviceInformation   | Authentifizierung    | Authentifizierung    | Authentifizierung    |
| GetProfiles            | Authentifizierung    | Authentifizierung    | Authentifizierung    |
| GetScopes              | Authentifizierung    | Authentifizierung    | Authentifizierung    |

- Dahua - onvif://192.168.10.90:80
- Reolink - onvif://192.168.10.92:8000
- TP-Link - onvif://192.168.10.91:2020/onvif/device_service
- 
