# Hardware- & Lötanleitung – X-Playlist for Kids

[← Zurück zur Übersicht (README.md)](README.md) · [FAQ & Praxistipps (FAQ.md)](FAQ.md) · [Entwickler-Doku (DEVELOPER.md)](DEVELOPER.md)

Diese Anleitung beschreibt alle benötigten Bauteile (inkl. Einkaufsliste), die vollständige GPIO-Pinbelegung sowie die schrittweise Verkabelung für deine Raspberry-Pi-Nodes (`pi-admin1` sowie `pi-kind1` bis `pi-kind3`).

> **Hinweis zum Admin-Pi (`pi-admin1`):** Plane für den Admin-Pi die **4- bis 5-fache microSD-Kapazität** gegenüber den Kinder-Pis ein, da dort die MP3-Sammlungen aller Kinder physisch zusammenlaufen. Auch der Admin-Pi kann auf Wunsch mit 6-Bit-Button-Leiste, Piezo und Status-LED ausgestattet werden (ideal für Tests und Präsentationen; in `.env` einfach `ENABLE_HARDWARE_CTRL=true` belassen).

---

## 1. Einkaufsliste & Stückliste

*(Hinweis: Kauflinks können sich im Laufe der Zeit ändern – die Spalte «Suchbegriff / Spezifikation» beschreibt deshalb jedes Bauteil eindeutig für den Nachkauf.)*

| Komponente | Spezifikation / Suchbegriff | Menge (pro Node) | Hinweis / Kauflink |
| :--- | :--- | :---: | :--- |
| **Raspberry Pi**<br>![Raspberry Pi](images/icon-raspberry-pi.svg) | **Pi 3B, Pi 3B+ oder Pi 4** (mind. 1 GB RAM) | 1× | Pi Zero 2 W (512 MB RAM) nur für Testbetrieb (siehe [FAQ.md](FAQ.md)) [t1p.de/tmrf0](https://t1p.de/tmrf0) |
| **Netzteil** | **5 V / mind. 2,5 A** (stabilisiertes Markennetzteil) | 1× | Verhindert Unterspannung & WLAN-Abbrüche [t1p.de/277cm](https://t1p.de/277cm) |
| **Kühlsatz** | **3-teilig mit 3M-Klebefolie** | 1× | Passive Kühlung [t1p.de/pwq2n](https://t1p.de/pwq2n) |
| **System-microSD**<br>![System-microSD](images/icon-microsd.svg) | Marken-microSD (Class 10 / A1 oder A2) | 1× | Kinder-Pi: 32–64 GB · **Admin-Pi: 4- bis 5-fach grösser (z. B. 128–256 GB)** [t1p.de/1dd4l](https://t1p.de/1dd4l) |
| **Berührungsschutzgehäuse**<br>![Berührungsschutzgehäuse](images/icon-gehaeuse.svg) | Passendes Raspberry-Pi-Gehäuse mit GPIO-Zugang | 1× | Schützt die Platine im Kinderzimmer [t1p.de/hj58u](https://t1p.de/hj58u) |
| **6-Bit-Button-Leiste**<br>![6-Bit-Button-Leiste](images/icon-button-leiste.svg) | 6-Tasten-Platine mit **7 Anschlüssen** (`GND` + `K1`–`K6`) | 1× | [t1p.de/43qgv](https://t1p.de/43qgv) |
| **Aktives Piezo-Modul**<br>![Aktives Piezo-Modul](images/icon-piezo.svg) | **3-Pin-Summer-Modul** (`VCC`, `I/O`, `GND`), 3,3-V-tauglich | 1× | Akustische Rückmeldung (Tastendruck, Status, Warnung) [t1p.de/t5k26](https://t1p.de/t5k26) |
| **Status-LED (grün)** | LED 5 mm (grün) + **330 Ω Vorwiderstand** (¼ W) + Einbaufassung (`Ø 8 mm`) | je 1× | Farbcode 4-Ring: Orange – Orange – Braun – Gold |
| **Kabel & Isolierung** | Dupont-Steckbrücken / Cat.6-Patchkabel (8-adrig), Gummitülle (`Ø 7,5 mm`), Schrumpfschlauch | Set | Alle freien Lötstellen sauber isolieren |
| **Offline-Kopfhörer**<br>![Offline-Kopfhörer](images/icon-kopfhoerer.svg) | Bluetooth-Kopfhörer mit **microSD-Kartenslot** | 1× pro Kind | Bildschirmfreies Hören ohne Handy & WLAN [t1p.de/plwd8](https://t1p.de/plwd8) (Kopfhörer) [t1p.de/do4yj](https://t1p.de/do4yj) (Musikbox) |
| **Kinder-microSD-Karte** | 32 GB microSD-Karte (FAT32) | 1× pro Kind | Steckt direkt im Offline-Kopfhörer [t1p.de/1dd4l](https://t1p.de/1dd4l) |
| **Kartenleser & Kabel** | USB-C-microSD-Kartenleser + USB-A-auf-USB-C-Kabel | 1× | Zum Kopieren der MP3-Playlisten am Pi [t1p.de/vfetz](https://t1p.de/vfetz) (Kartenleser) [t1p.de/0ycpl](https://t1p.de/0ycpl) (USB-Kabel) |

---

## 2. Externe Anschlüsse & microSD-Workflow

Im regulären Betrieb sind weder Monitor noch Tastatur angeschlossen. Die Musikpflege erfolgt bequem über den Browser (`slskd` und `Navidrome`), die Wiedergabe komplett bildschirmfrei über die Tastenleiste oder per microSD-Karte direkt im Offline-Kopfhörer.

![Externe Anschlüsse am Raspberry Pi](images/loetschema-4-anschluesse.svg)

---

## 3. Gesamt-Pinbelegung (40-Pin GPIO-Leiste)

Alle Angaben gelten einheitlich für Raspberry Pi 3B, 3B+ und 4 (Draufsicht auf die Stiftleiste, Pin 1 = eckiges Pad auf der SD-Karten-Seite).

![Lötschema 1: Raspberry Pi 40-Pin-GPIO-Gesamtbelegung](images/loetschema-1-gpio.svg)

| Bauteil | Anschluss am Bauteil | Physischer Pin | BCM / Funktion | Hinweis |
| :--- | :--- | :---: | :--- | :--- |
| **6-Bit-Button-Leiste** | `GND` (gemeinsame Masse) | **Pin 20** | `GND` | Gemeinsame Masse für alle 6 Tasten |
| **6-Bit-Button-Leiste** | `K1` · Taste 1 (`MODE`) | **Pin 18** | `GPIO 24` | Interner Pull-Up im Pi aktiv |
| **6-Bit-Button-Leiste** | `K2` · Taste 2 (`PLAY`) | **Pin 22** | `GPIO 25` | Interner Pull-Up im Pi aktiv |
| **6-Bit-Button-Leiste** | `K3` · Taste 3 (`PREV`) | **Pin 38** | `GPIO 20` | Interner Pull-Up im Pi aktiv |
| **6-Bit-Button-Leiste** | `K4` · Taste 4 (`NEXT`) | **Pin 16** | `GPIO 23` | Interner Pull-Up im Pi aktiv |
| **6-Bit-Button-Leiste** | `K5` · Taste 5 (`VOL-`) | **Pin 15** | `GPIO 22` | Interner Pull-Up im Pi aktiv |
| **6-Bit-Button-Leiste** | `K6` · Taste 6 (`VOL+`) | **Pin 13** | `GPIO 27` | Interner Pull-Up im Pi aktiv |
| **3-Pin-Piezo-Modul** | `VCC` | **Pin 17** | `3,3 V` | Versorgungsspannung |
| **3-Pin-Piezo-Modul** | `I/O` (Signal) | **Pin 29** | `GPIO 5` | Steuersignal für Signaltöne |
| **3-Pin-Piezo-Modul** | `GND` | **Pin 30** | `GND` | Masse |
| **Status-LED (grün)** | `+ Anode` (über **330 Ω**) | **Pin 11** | `GPIO 17` | Beim Booten & im Standby AUS (kein Nachtlicht) |
| **Status-LED (grün)** | `– Kathode` (abgeflacht) | **Pin 9** | `GND` | Direkt neben Pin 11 (2-Pin-Dupont passt direkt) |

---

## 4. Anschluss im Detail

### A) 6-Bit-Button-Leiste (7 Kabel)

Die 6 Tasten teilen sich auf der Platine bereits eine gemeinsame Masse-Leiterbahn. Es werden keine externen Widerstände benötigt, da die internen Pull-Up-Widerstände des Raspberry Pi genutzt werden.

![Lötschema 2: 6-Bit-Button-Leiste mit 7 Kabeln](images/loetschema-2-tasterleiste.svg)

**Bedienkonzept der 6 Tasten (3-fach-Belegung):**

* **Einfachklick (kurz):** Startet Playlist 1 bis 6 (`K1` bis `K6`).
* **Doppelklick:** Startet Playlist 7 bis 12.
* **1 Sekunde halten:** Löst Sonderfunktionen aus (`AUTO MIX`, `AUTO NEU`, `AUTO ♥`, `"Mitlesen normal"`, `"Mitlesen langsam"`, `RAUS` – Details siehe [DEVELOPER.md](DEVELOPER.md)).

---

### B) Aktives 3-Pin-Piezo-Modul & grüne Status-LED

Das Piezo-Modul wird direkt über drei Leitungen versorgt und angesteuert. Bei der Status-LED muss der **330 Ω Vorwiderstand** zwingend in Reihe zur Anode (`+`, langes Bein) eingelötet werden – alle blanken Lötstellen anschliessend mit Schrumpfschlauch isolieren.

![Lötschema 3: 3-Pin-Piezo-Modul und Status-LED mit 330 Ohm](images/loetschema-3-piezo-led.svg)

**Kinderzimmertaugliche Rückmeldung über Status-LED & Piezo (Standby = AUS):**

| Zustand | Status-LED (`GPIO 17`) | Piezo-Summer (`GPIO 5`) |
| :--- | :--- | :--- |
| **System startet** | Aus | Stumm |
| **System bereit (Standby)** | **Aus** *(kein störendes Nachtlicht)* | 1× kurzer Bestätigungston beim Start |
| **Tastendruck erkannt** | Kurzes Aufblitzen | 1× kurzer Quittungston |
| **Aktion / Kopieren aktiv** | Langsames Blinken | Stumm |
| **Export fertig / Karte bereit** | **3 s Dauerleuchten, danach Aus** | 2× kurzer Bestätigungston |
| **Fehler / Warnung** | Schnelles Blinken, danach Aus | Doppelter Warnton |

---

## 5. Schreibtisch-Grundplatte (`150 × 65 mm`) & Alu-Sammelplatte

Für den Kinderzimmer-Schreibtisch liegen **9 Themen-Grundplatten (`150 × 65 mm`)** sowie ein druckfertiger **3×3-Sammelbogen für 3 mm Alu-Dibond (matt laminiert)** im Ordner `/images/` bereit ([PDF](images/grundplatten-sammelbogen-464x209mm.pdf) | [SVG](images/grundplatten-sammelbogen-464x209mm.svg)).

* **Bohrbild (`150 × 65 mm`):**
  * **4× M3-Eckbohrungen (`Ø 3,0 mm`):** bei `(6/6)`, `(144/6)`, `(6/59)` und `(144/59 mm)` für ca. 10 mm hohe Abstandsbolzen (genug Luft unter der Platte für Kabel und Gummitülle).
  * **6-Button-Modul (`Ø 3,0 mm`):** bei `(21/35)` und `(71/35 mm)` (exakt `50 mm` Lochabstand).
  * **Kabeldurchführung (`Ø 7,5 mm`):** nach hinten bündig an die obere Modulkante verschoben (`46 / 31,25 mm`), von vorne praktisch unsichtbar. **Wichtig:** Nicht das ganze Cat.6-Kabel durch das Loch zwängen – Mantel unter der Platte absetzen und nur die **einzelnen Litzen** durch die Gummitülle führen.
  * **Status-LED-Fassung (`Ø 8,0 mm`):** bei `(98 / 8,2 mm)` (`Ø 11 mm` Fassungs-Aussenrand).
* **Sammelplatte drucken & sägen (`458 × 203 mm` Endformat / `464 × 209 mm` inkl. 3 mm Beschnitt):**
  * Alle 9 Themes sind für ein **3-mm-Sägeblatt inkl. je 0,5 mm Nachschliff** (= **4 mm Fuge**: `150 + 4 + 150 + 4 + 150 = 458 mm`, `65 + 4 + 65 + 4 + 65 = 203 mm`) angelegt – **nur 4 gerade Trennschnitte** ohne äussere Bildlinie.
  * Vor dem Sägen und Bohren die bedruckte Oberseite mit glattem Maler-Kreppband abkleben.
* **Admin-Etikett (Unterseite):** Hostname, lokale IP und Ports (ohne Passwörter) gehören als wechselbares Etikett auf die **Unterseite** der Aluplatte – so bleibt die Front bei Routerwechseln zeitlos.

---

## 6. Kurz-Check vor dem ersten Einschalten

1. **Sichtprüfung auf Kurzschlüsse:** Berühren sich benachbarte Pins am 40-Pin-Header oder blanke Drähte an der LED/am Widerstand?
2. **Piezo-Spannung prüfen:** Sitzt `VCC` des Piezo-Moduls wirklich auf **Pin 17 (`3,3 V`)** und nicht versehentlich auf einem `5 V`-Pin (Pin 2 / Pin 4)?
3. **LED-Polarität & Widerstand:** Ist der **330 Ω Vorwiderstand** in der Leitung zum langen Bein (`+` Anode → Pin 11) eingelötet und sitzt das kurze, abgeflachte Bein (`–` Kathode) auf Pin 9 (`GND`)?
4. **Button-Leiste gegenprüfen:** Stimmt der Aufdruck auf deiner Platine (`GND`, `K1`–`K6`) mit den 7 gesteckten Kabeln überein?
5. **Erst dann das 2,5-A-Netzteil einstecken.**
