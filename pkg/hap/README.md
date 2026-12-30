# Home Accessory Protocol

> PS: Character = Characteristic

**Device** - HomeKit-Endgerät (Schalter, Kamera usw.)

- mDNS-Name: `MyCamera._hap._tcp.local.`
- DeviceID - MAC-ähnlich: `0E:AA:CE:2B:35:71`
- Ein HomeKit-Gerät wird beschrieben durch:
  - ein oder mehrere `Accessories` - haben `AID` und `Services`  
  - `Services` - haben `IID`, `Type` und `Characters`  
  - `Characters` - haben `IID`, `Type`, `Format` und `Value`

**Client** - HomeKit-Client (iPhone, iPad, MacBook oder Open-Source-Bibliothek)

- ClientID - statische zufällige UUID
- ClientPublic/ClientPrivate - statisches zufälliges 32-Byte-Schlüsselpaar
- kann sich mit dem Device paaren (Austausch von ClientID/ClientPublic, ServerID/ServerPublic über PIN)
- kann sich mit ClientPrivate beim Device authentifizieren
- hält eine dauerhafte sichere Verbindung zum Gerät
- kann die Accessories des Geräts lesen
- kann die Characters des Geräts lesen und schreiben
- kann Änderungen der Characters des Geräts abonnieren (Event)

**Server** - HomeKit-Server (Software auf dem Endgerät oder Open-Source-Bibliothek)

- ServerID - identisch mit DeviceID (dient der Client-Authentifizierung)
- ServerPublic/ServerPrivate - statisches zufälliges 32-Byte-Schlüsselpaar

## AAC ELD 

Erfordert ffmpeg, das mit `--enable-libfdk-aac` gebaut wurde

```
-acodec libfdk_aac -aprofile aac_eld 
```

| SampleRate | RTPTime | constantDuration   | objectType   |
|------------|---------|--------------------|--------------|
| 8000       | 60      | =8000/1000*60=480  | 39 (AAC ELD) |
| 16000      | 30      | =16000/1000*30=480 | 39 (AAC ELD) |
| 24000      | 20      | =24000/1000*20=480 | 39 (AAC ELD) |
| 16000      | 60      | =16000/1000*60=960 | 23 (AAC LD)  |
| 24000      | 40      | =24000/1000*40=960 | 23 (AAC LD)  |

## Nützliche Links

- https://github.com/apple/HomeKitADK/blob/master/Documentation/crypto.md
- https://github.com/apple/HomeKitADK/blob/master/HAP/HAPPairingPairSetup.c
- [Extrahieren von HomeKit-Pairing-Schlüsseln](https://pvieito.com/2019/12/extract-homekit-pairing-keys)
- [HAP im AirPlay2-Empfänger](https://github.com/openairplay/airplay2-receiver/blob/master/ap2/pairing/hap.py)
- [Inoffizielle Spezifikation für HomeKit Secure Video](https://github.com/Supereg/secure-video-specification)
- [Homebridge Camera FFmpeg](https://sunoo.github.io/homebridge-camera-ffmpeg/configs/)
- https://github.com/ljezny/Particle-HAP/blob/master/HAP-Specification-Non-Commercial-Version.pdf
