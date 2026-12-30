# Roborock

[`new in v1.3.0`](https://github.com/AlexxIT/go2rtc/releases/tag/v1.3.0)

Dieser Quelltyp unterstützt Roborock-Saugroboter mit Kameras. Bekannte funktionierende Modelle:

- **Roborock S6 MaxV** – nur Video (der Saugroboter hat kein Mikrofon)
- **Roborock S7 MaxV** – Video und Zwei-Wege-Audio
- **Roborock Qrevo MaxV** – Video und Zwei-Wege-Audio

## Konfiguration

Diese Quelle unterstützt das Laden von Roborock-Anmeldedaten über die [benutzerdefinierte Integration](https://github.com/humbertogontijo/homeassistant-roborock) von Home Assistant oder die [Kernintegration](https://www.home-assistant.io/integrations/roborock). Andernfalls müssen Sie sich bei Ihrem Roborock-Konto anmelden (ein MiHome-Konto wird nicht unterstützt). Gehen Sie zu go2rtc WebUI > Add webpage. Kopieren Sie die `roborock://...`-Quelle für Ihren Saugroboter und fügen Sie sie in Ihre `go2rtc.yaml`-Konfiguration ein.

Wenn Sie eine Muster-PIN für Ihren Saugroboter haben, fügen Sie sie als numerische PIN (Linien: 123, 456, 789) am Ende des `roborock`-Links hinzu.
