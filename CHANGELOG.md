# USB Bluetooth for LineageOS

## 1.1.0

- Unterstützt Kinivo BTD-400 und TP-Link UB600 (RTL8761BU).
- Erkennt den USB-HCI anhand des Gerätepfads und der USB-ID.
- Begrenzt die Wartezeiten beim Booten und bei der Bluetooth-Umschaltung. Versucht bei Fehlern, das interne Bluetooth wiederherzustellen.
- Prüft den Kernel bei Installation und Start. Zielkernel: `6.18.62-g6a08ef0fe6e1-v8`.
- Ergänzt die Magisk-OTA-Metadaten für das Musiktoto-Repository.
