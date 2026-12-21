# Hardware- & Lötanleitung – X-Playlist for Kids

[← Zurück zur Übersicht (README.md)](README.md)

Diese Anleitung beschreibt alle benötigten Bauteile, die vollständige GPIO-Pinbelegung sowie die schrittweise Verkabelung für einen Kinder-Node (`pi-kind1` bis `pi-kind3`). Der zentrale Admin-Node (`pi-admin1`) benötigt nur den Raspberry Pi, ein stabiles Netzteil und eine microSD-Karte – Tasterleiste, Piezo und Status-LED sind dort optional.

---

## 1. Stückliste (pro Kinder-Node)

| Komponente | Empfohlene Spezifikation | Hinweis |
| :--- | :--- | :--- |
| **Raspberry Pi** | **Pi 3B, Pi 3B+ oder Pi 4** (mind. 1 GB RAM) | Pi Zero 2 W (512 MB RAM) läuft im Testbetrieb am Limit – für den Dauerbetrieb mind. 1 GB RAM wählen |
| **Netzteil** | **5 V / mind. 2,5 A** (stabilisiertes Markennetzteil) | Verhindert Unterspannung und WLAN-Abbrüche bei Downloads |
| **System-microSD** | 32 GB – 128 GB (Class 10 / A1 oder A2) | Für Betriebssystem, Docker-Container und lokale Musiksammlung |
| **6-Bit-Button-Leiste** | Taster-Platine mit **6 Tasten und 7 Anschlüssen** (`GND` + `K1` bis `K6`) | Platinenaufdruck: `MODE`, `PLAY`, `PREV`, `NEXT`, `VOL-`, `VOL+` |
| **Aktives Piezo-Modul** | **3-Pin-Modul** (`VCC`, `I/O`, `GND`), geeignet für 3,3 V | Liefert akustische Rückmeldung (Tastendruck, Status, Fehler) |
| **Status-LED** *(neu)* | 1× LED 5 mm (grün) + **1× 330 Ω Vorwiderstand** | Farbcode 4-Ring-Widerstand: Orange – Orange – Braun – Gold |
| **Kabel & Isolierung** | Dupont-Steckbrücken / Litze (0,14–0,25 mm²), Schrumpfschlauch | Alle freien Lötstellen sauber isolieren |
| **Offline-Wiedergabe** | USB-microSD-Kartenleser + microSD-Karte + Kopfhörer mit microSD-Slot | Ermöglicht komplett bildschirmfreies Hören überall |

---

## 2. Externe Anschlüsse & microSD-Workflow

Im regulären Betrieb sind weder Monitor noch Tastatur angeschlossen. Die Musikpflege erfolgt bequem über den Browser (`slskd` und `Navidrome`), die Wiedergabe komplett bildschirmfrei über die Tastenleiste oder per microSD-Karte direkt im Offline-Kopfhörer.

![Externe Anschlüsse am Raspberry Pi](images/loetschema-4-anschluesse.jpg)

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
| **Status-LED (grün)** | `+ Anode` (über **330 Ω**) | **Pin 11** | `GPIO 17` | Beim Booten standardmässig AUS (Pull-Down) |
| **Status-LED (grün)** | `– Kathode` (abgeflacht) | **Pin 9** | `GND` | Direkt neben Pin 11 (2-Pin-Dupont passt direkt) |

---

## 4. Anschluss im Detail

### A) 6-Bit-Button-Leiste (7 Kabel)

Die 6 Tasten teilen sich auf der Platine bereits eine gemeinsame Masse-Leiterbahn. Es werden keine externen Widerstände benötigt, da die internen Pull-Up-Widerstände des Raspberry Pi genutzt werden.

![Lötschema 2: 6-Bit-Button-Leiste mit 7 Kabeln](images/loetschema-2-tasterleiste.svg)

**Bedienkonzept der 6 Tasten (3-fach-Belegung):**

* **Einfachklick (kurz):** Startet Playlist 1 bis 6 (`K1` bis `K6`).
* **Doppelklick:** Startet Playlist 7 bis 12.
* **1 Sekunde halten:** Löst Sonderfunktionen aus (z. B. Zufallsmix oder Systemcheck).

---

### B) Aktives 3-Pin-Piezo-Modul & grüne Status-LED

Das Piezo-Modul wird direkt über drei Leitungen versorgt und angesteuert. Bei der Status-LED muss der **330 Ω Vorwiderstand** zwingend in Reihe zur Anode (`+`, langes Bein) eingelötet werden – alle blanken Lötstellen anschliessend mit Schrumpfschlauch isolieren.

![Lötschema 3: 3-Pin-Piezo-Modul und Status-LED mit 330 Ohm](images/loetschema-3-piezo-led.svg)

**Geplante Rückmeldung über Status-LED & Piezo:**

| Zustand | Status-LED (`GPIO 17`) | Piezo-Summer (`GPIO 5`) |
| :--- | :--- | :--- |
| **System startet** | Aus | Stumm |
| **System bereit** | Leuchtet dauerhaft | Kurzer Bestätigungston |
| **Tastendruck erkannt** | Kurzes Aufblinken | Kurzer Quittungston |
| **Aktion / Sync aktiv** | Langsames Blinken | Stumm |
| **Fehler / Warnung** | Schnelles Blinken | Doppelter Warnton |

---

## 5. Kurz-Check vor dem ersten Einschalten

1. **Sichtprüfung auf Kurzschlüsse:** Berühren sich benachbarte Pins am 40-Pin-Header oder blanke Drähte an der LED/am Widerstand?
2. **Piezo-Spannung prüfen:** Sitzt `VCC` des Piezo-Moduls wirklich auf **Pin 17 (`3,3 V`)** und nicht versehentlich auf einem `5 V`-Pin (Pin 2 / Pin 4)?
3. **LED-Polarität & Widerstand:** Ist der **330 Ω Vorwiderstand** in der Leitung zum langen Bein (`+` Anode → Pin 11) eingelötet und sitzt das kurze, abgeflachte Bein (`–` Kathode) auf Pin 9 (`GND`)?
4. **Button-Leiste gegenprüfen:** Stimmt der Aufdruck auf deiner Platine (`GND`, `K1`–`K6`) mit den 7 gesteckten Kabeln überein?
5. **Erst dann das 2,5-A-Netzteil einstecken.**
