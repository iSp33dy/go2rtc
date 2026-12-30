# Xiaomi Mi Home

[`new in v1.9.13`](https://github.com/AlexxIT/go2rtc/releases/tag/v1.9.13)

Diese Quelle ermöglicht die Ansicht von Kameras aus dem [Xiaomi Mi Home](https://home.mi.com/)-Ökosystem.

Seit 2020 hat Xiaomi ein einheitliches Protokoll für Kameras namens `miss` eingeführt. Ich denke, es steht für **Mi Secure Streaming**. Bis dahin herrschte bei den Kameraprotokollen Chaos. Fast jedes Modell hatte unterschiedliche Autorisierung, Verschlüsselung, Befehlslisten und Medienpaketformate.

go2rtc unterstützt zwei Formate: `xiaomi/mess` und `xiaomi/legacy`.
Und mehrere P2P-Protokolle: `cs2+udp`, `cs2+tcp`, mehrere Versionen von `tutk+udp`.

Fast alle Kameras im Format `xiaomi/mess` mit dem Protokoll `cs2` funktionieren gut.
Ältere Kameras im Format `xiaomi/legacy` können Probleme bei der Unterstützung haben.
Das Protokoll `tutk` ist das Schlimmste, was der P2P-Welt je passiert ist. Es funktioniert furchtbar.

**Wichtig:**

1. **Nicht alle Kameras werden unterstützt**. Die Liste der unterstützten Kameras wird in [diesem Issue](https://github.com/AlexxIT/go2rtc/issues/1982) gesammelt.
2. Jedes Mal, wenn du dich mit der Kamera verbindest, benötigst du Internetzugang, um die Verschlüsselungsschlüssel zu erhalten.
3. Die Verbindung zur Kamera erfolgt nur lokal.

**Funktionen:**

- Mehrere Xiaomi-Konten werden unterstützt
- Kameras aus mehreren Regionen werden für ein einzelnes Konto unterstützt
- Zweiwege-Audio wird unterstützt
- Kameras mit mehreren Objektiven werden unterstützt

## Einrichtung

1. Gehe zu go2rtc WebUI > Add > Xiaomi > Login mit Benutzername und Passwort
2. Erhalte bei Bedarf einen Bestätigungscode per E-Mail oder Telefon.
3. Löse bei Bedarf das Captcha.
4. Wenn alles in Ordnung ist, wird dein Konto hinzugefügt und du kannst die Kameras daraus laden.

**Beispiel**

```yaml
xiaomi:
  1234567890: V1:***

streams:
  xiaomi1: xiaomi://1234567890:cn@192.168.1.123?did=9876543210&model=isa.camera.hlc7
```

## Konfiguration

Die Qualität im `miss`-Protokoll wird durch eine Zahl von 0 bis 5 angegeben. Üblicherweise bedeutet 0 auto, 1 - sd, 2 - hd.
go2rtc setzt die Qualität standardmäßig auf 2. Manche neuen Kameras haben jedoch HD-Qualität bei Nummer 3.
Ältere Kameras können bei Nummer 3 fehlerhafte Codec-Einstellungen haben, daher sollte diese Nummer nicht für alle Kameras gesetzt werden.

Du kannst die Kameraqualität ändern: `subtype=hd/sd/auto/0-5`.

```yaml
streams:
  xiaomi1: xiaomi://***&subtype=sd
```

Du kannst bei Dual-Kameras einen zweiten Kanal verwenden: `channel=2`.

```yaml
streams:
  xiaomi1: xiaomi://***&channel=2
```
