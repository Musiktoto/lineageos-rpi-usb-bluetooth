# USB Bluetooth for LineageOS 1.1.1 (candidate)

Lokaler Testbuild für den Raspberry Pi 4 mit Kernel `6.18.62-g6a08ef0fe6e1-v8`. Modul-ID `usb_bluetooth`, VersionCode `111`.

## In WSL bauen

Im Verzeichnis mit `build.sh` ausführen. Das Input-Verzeichnis muss die drei `.ko`-Dateien, die beiden Realtek-Firmwaredateien in `firmware/rtl_bt/` enthalten. Der originalgetreue Realtek-Lizenztext wird automatisch aus `licenses/LICENCE.rtlwifi_firmware.txt` übernommen.

```bash
mkdir -p "$PWD/dist"
bash build.sh /path/to/verified-inputs "$PWD/dist"
```

Benötigt werden Bash, GNU-Coreutils, zip, unzip und modinfo. Der Build prüft die SHA-256-Summen der drei Treiber und der zwei RTL8761BU-Dateien. Broadcom-Firmware wird nicht mitgeliefert; siehe [FIRMWARE.md](FIRMWARE.md). Die drei Treiber müssen zum Zielkernel passen. Eine bereits vorhandene ZIP wird geschützt. Die RTL8761CU-Dateien werden für den getesteten UB600 nicht benötigt.

## Vor dem Pi-Test

Die folgenden Abfragen sind lesend. Der Pi kann dabei mit dem derzeit laufenden UB600 weiterbetrieben werden. Bei mehreren ADB-Geräten die Befehle mit `-s <Seriennummer>` auf den Pi richten.

```powershell
$adb = 'C:\Program Files\adblink\adbfiles\adb.exe'
& $adb devices
& $adb shell 'id; uname -r; getenforce'
& $adb shell 'ls -l /sys/class/bluetooth; lsmod'
& $adb shell 'dumpsys -t 3 bluetooth_manager'
& $adb shell 'tar -tzf /data/local/tmp/usb_bluetooth-v1.0.0-backup.tar.gz'
```

Die Ausgabe sollte den erwarteten Kernel, den UB600 und Bluetooth im Zustand `ON` bestätigen. Für den späteren Wiederherstellungstest muss ein unabhängiger Zugriff per Root-ADB funktionieren. Eine USB-Tastatur ist als zusätzliche Bedienmöglichkeit sinnvoll. Der manuelle Treibertest aus 1.0.0-Zeiten lief unter SELinux `Permissive`. Für `Enforcing` steht ein eigener Test aus. Das Modul ändert den SELinux-Modus nicht.

## Geplanter Hardwaretest

Erst nach den Vorprüfungen im vorgesehenen Testfenster in der Magisk-App über **Module → Aus Speicher installieren** das ZIP auswählen. Den Installationsbericht lesen und bei Fehlern vor dem Neustart abbrechen. Das ZIP ist für diesen Installationsweg gebaut. [Magisk-Entwicklerdokumentation](https://topjohnwu.github.io/Magisk/guides.html#magisk-module-installer)

1. Mit eingestecktem UB600 starten. Modullog, Android-Status `ON` und Firmwaremeldung `RTL: fw version 0xdfc6d922` prüfen. Die Fernbedienung ausprobieren und die Wiederverbindung nach Standby und erneutem Start testen. Neue Abstürze in `dumpsys` prüfen.
2. Den Test mit dem Kinivo BTD-400 zunächst ohne Firmware (internes Bluetooth muss unverändert bleiben) und dann mit lokal bereitgestellter Firmware wiederholen. Seine USB-ID ist `0a5c:21e8`. Pro Test ist genau ein unterstützter Adapter eingesteckt.
3. Ohne USB-Adapter starten. Das Log soll melden, dass kein eindeutiger unterstützter Adapter gefunden wurde. Internes Bluetooth und die Bedienung prüfen.
4. Mit deaktiviertem Bluetooth starten. Das Modul lässt es ausgeschaltet und überspringt den Wechsel. Für einen späteren USB-Wechsel Bluetooth einschalten und mit dem USB-Adapter neu starten.
5. Für einen Rückfalltest den Adapter beim ersten Startversuch im Testfenster nach der im Log sichtbaren HCI-Erkennung abziehen. Im nächsten Log prüfen, ob der interne UART wieder gebunden und Bluetooth wieder `ON` ist. Nach abgeschlossener Umschaltung läuft keine Hotplug-Überwachung.

```powershell
& $adb shell 'cat /data/adb/usb_bluetooth.log'
& $adb shell 'ls -l /sys/class/bluetooth /sys/bus/serial/drivers/hci_uart_bcm'
& $adb shell 'dumpsys -t 3 bluetooth_manager'
& $adb shell 'dmesg | grep -iE "RTL:|BCM:|firmware|avc:" | tail -n 80'
```

`ON` und die USB-HCI-Zuordnung bestätigen den Systemzustand. Die erfolgreiche Verbindung der Fernbedienung wird am Gerät geprüft. Wenn der Start bereits einen geladenen `btusb` vorfindet, überspringt das Modul den Wechsel. Bei einem Hardware- oder Dienstfehler während der Umschaltung versucht es, seine Treiber zu entfernen, den Firmware-Suchpfad zurückzusetzen, den internen UART wieder zu binden und Android-Bluetooth einzuschalten. Kann es Bluetooth dabei nicht sicher ausschalten, protokolliert es den Abbruch.

## Wiederherstellung über ADB

Bei Problemen nach dem ersten Start von 1.1.1 das Log sichern. Mit Root-ADB zuerst prüfen, dass 1.1.1 das aktive Modul ist und kein Magisk-Update mehr bereitliegt.

```powershell
& $adb shell 'id; cat /data/adb/modules/usb_bluetooth/module.prop; ls -ld /data/adb/modules_update/usb_bluetooth'
```

Wenn das aktive Modul 1.1.1 ist und `modules_update/usb_bluetooth` fehlt, über folgenden Befehl für den nächsten Systemstart deaktivieren.

```powershell
& $adb shell 'touch /data/adb/modules/usb_bluetooth/disable'
```

Danach im Testfenster ohne USB-Stick neu starten und das interne Bluetooth prüfen. Falls 1.0.0 wiederhergestellt werden soll, zuerst die deaktivierte 1.1.1-Installation sichern, indem ihr Verzeichnis an einen freien Ort außerhalb von `/data/adb/modules` verschoben wird. Danach kann das unveränderte Backup als Root nach `/data/adb/modules` ausgepackt werden. Der alte Treibersatz ist für den zuvor verwendeten Kinivo vorgesehen. Der UB600 braucht für die getestete Realtek-Initialisierung die neuen Treiber.

## OTA

`update.json` und `CHANGELOG.md` liegen für den vorgesehenen Branch `main` bereit. Die ZIP-URL verweist auf das Release-Asset `usb_bluetooth-v1.1.1.zip` unter Tag `v1.1.1` im Repository `Musiktoto/lineageos-rpi-usb-bluetooth`. Das Repository ist privat. Ein automatischer Abruf der JSON- und ZIP-URLs durch Magisk ohne GitHub-Authentifizierung ist daher nicht verfügbar. Keine Zugangstokens in `module.prop`, `update.json` oder die ZIP aufnehmen. Berechtigte Nutzer laden das freigegebene ZIP angemeldet über GitHub Releases und installieren es manuell in Magisk.

Vor einer Freigabe den kompletten Hardwaretest durchführen und die Weitergaberechte für die mitgelieferte Firmware und die Kernelmodule einschließlich etwaiger Quellcodepflichten und Lizenzhinweise klären. Die echte Modul-ZIP und eine SHA-256-Prüfsumme als Release-Assets anhängen; die automatisch erzeugten Quellcodearchive sind keine installierbaren Magisk-Pakete.
