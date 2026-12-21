![X-Playlist for Kids Banner](images/playlist4kids-banner.jpg)

# X-Playlist for Kids – Die bildschirmfreie Kinder-Musikbox

Bildschirmfreies Multi-Pi-Musiksystem für Familien – mit **slskd**, **Navidrome**, **Syncthing**, Löschschutz, microSD-Kopfhörern und Langzeit-Backup.

---

## Warum dieses Projekt?

Kinder wollen ihre Lieblingslieder und Playlisten hören – doch im Alltag landet dafür fast immer das Eltern-Smartphone in Kinderhänden. Kurz darauf laufen Videos, Werbung und endlose Vorschläge statt einfach nur Musik.

![Bildschirmstress vs. entspanntes Hören per Knopfdruck](images/die-bildschirmfreie-kinder-musikbox.jpg)

**X-Playlist for Kids** trennt Musik konsequent vom Bildschirm:

* **Kein Smartphone im Kinderzimmer:** Bedienung per 6-Bit-Tastenleiste (mit aktivem 3-Pin-Piezo und Status-LED) sowie über Offline-Kopfhörer mit microSD-Kartenslot.
* **Kein Abo, keine Cloud-Abhängigkeit beim Hören, kein Algorithmus:** Alle Dateien liegen lokal im eigenen Heimnetz.
* **Entlastung für Eltern:** Das Eltern-Handy bleibt liegen – die Kinder steuern ihre Playlisten selbstständig.

---

## Systemarchitektur (Multi-Pi-Verbund)

Das System besteht aus einem zentralen **Admin-Pi** und bis zu drei unabhängigen **Kinder-Pis**, die ihre Musikordner lokal über **Syncthing** abgleichen:

| Knoten | Rolle | Aufgaben |
| :--- | :--- | :--- |
| **`pi-admin1`** | Verwaltung & Zentrale | Musiksuche über `slskd` (Soulseek), zentrale Übersicht, Backup-Master |
| **`pi-kind1`** | Kinder-Node 1 | Eigenes Navidrome, eigene Ordner, 6-Tasten-Steuerung, microSD-Export |
| **`pi-kind2`** | Kinder-Node 2 | Eigenes Navidrome, eigene Ordner, 6-Tasten-Steuerung, microSD-Export |
| **`pi-kind3`** | Kinder-Node 3 | Eigenes Navidrome, eigene Ordner, 6-Tasten-Steuerung, microSD-Export |

![Zentrale Verwaltung durch den Admin-Pi für alle Kinder-Nodes](images/verantwortlich-ist-der-admin.jpg)

---

## So funktioniert der Workflow

### 1. Musik finden mit `slskd` (Soulseek)

Neue Wunschmusik wird zentral über die Weboberfläche von `slskd` im Peer-to-Peer-Netzwerk gesucht und direkt im passenden Kinderordner abgelegt.

![Musikbeschaffung über den Soulseek-MP3-Pool](images/soulseek-mp3-pool.jpg)

### 2. Playlisten verwalten mit Navidrome

**Navidrome** indiziert die lokale Musiksammlung automatisch. Die Playlisten lassen sich sauber pro Kind pflegen und direkt auf die 6 Tasten der Musikbox legen.

![Playlisten erstellen mit Navidrome und auf die 6 Tasten legen](images/playlisten-erstellen-mit-navidrome.jpg)

### 3. Bildschirmfrei hören über microSD-Kopfhörer

Für unterwegs oder ruhige Momente werden die gewünschten Songs am Pi auf eine microSD-Karte kopiert und direkt in den Kopfhörer gesteckt – ganz ohne Handy, WLAN oder Bildschirm.

![Songs werden auf die microSD-Karte kopiert und direkt im Kopfhörer abgespielt](images/songs-sind-auf-der-mikrosd-karte.jpg)

### 4. Hardware & DIY-Aufbau

Jeder Kinder-Node läuft auf einem **Raspberry Pi (mind. 1 GB RAM, empfohlen Pi 3B / 3B+ / 4)** mit stabilem **5 V / 2,5 A Netzteil**, einer **6-Bit-Button-Leiste (7 Kabel)**, einem **aktiven 3-Pin-Piezo-Modul** und einer **grünen Status-LED (mit 330 Ω Vorwiderstand)**.

![DIY-Aufbau der vier Kinder-Musikboxen in der Werkstatt](images/diy-musikbox1.jpg)

> Alle exakten SVG-Lötschemen, die geprüfte GPIO-Pinbelegung und die Stückliste findest du in der **[Hardware- & Lötanleitung (HARDWARE.md)](HARDWARE.md)**.

---

## Konfiguration, Kindersicherheit & Langzeit-Archiv

* **Flache Master-Konfiguration (`.env`):** Jeder Pi wird über eine einzige `.env`-Datei mit vollständig ausgeschriebenen Pfaden (ohne verschachtelte Parameter) sowie klar getrennten Skripten (`setup.sh` und `uninstall.sh`) eingerichtet und bei Bedarf sauber zurückgebaut.
* **Löschschutz pro Kind (`ALLOW_CHILD_DELETE`):** Über `true` oder `false` lässt sich pro Node festlegen, ob Dateien gelöscht werden dürfen oder die Sammlung vor versehentlichem Entfernen geschützt bleibt.
* **Langzeit-Backup als Jahres-Zeitkapsel + Cloud-Historie:** Alle MP3-Dateien, Klartext-Playlisten (`.m3u`) und der Navidrome-Datenbank-Snapshot (`navidrome-backup.db`) liegen sauber getrennt unter `/soulseek/namekindX/` und `/soulseek/namekindX-playlist/` und werden in die Cloud synchronisiert. Die Playlisten tragen bewusst **nur die Jahreszahl** im Namen (z. B. `My-Fav-List-2026.m3u`, `My-Fav-List-2027.m3u`, `My-Fav-List-2028.m3u`) – innerhalb eines Jahres überschreibt der Export dieselbe Datei (tägliche Änderungen sichert die Cloud-Historie), am Jahreswechsel entsteht automatisch die nächste Zeitkapsel. So sieht das Kind auch nach 10 oder 20 Jahren auf einen Blick und unabhängig von jeder Cloud-Historie, welche Lieder in welchem Jahr seine Favoriten waren.

![Zentrale Konfiguration über .env sowie setup.sh und uninstall.sh](images/zentrale-konfiguration.jpg)

---

## Projektstruktur

```text
playlist4kids/
├── README.md          # Projektübersicht (diese Seite)
├── HARDWARE.md        # Stückliste, GPIO-Belegung & SVG-Lötschemen
├── FAQ.md             # Praxistipps (Soulseek-Filter, WLAN-Fix, Peers)
├── .env.example       # Vorlage für die flache Master-Konfiguration
├── .gitignore         # Schützt lokale .env-Passwörter vor versehentlichem Upload
├── setup.sh           # Automatische Einrichtung eines Pi-Nodes
├── uninstall.sh       # Saubere Deinstallation / Rückbau
└── images/            # Projektgrafiken & technische SVG-Schemen
```

---

## Schnellstart (Installation & Rückbau)

### INSTALLATION (Raspberry Pi Node einrichten)

Die Datei `.env.example` dient als **Vorlage** und bleibt unverändert. Für den Betrieb kopierst du sie auf dem jeweiligen Raspberry Pi direkt im Projektordner nach **`.env`** und passt dort die Werte gemäss der Checkliste ganz oben in der Datei an (für `pi-admin1` oder `pi-kind1` bis `pi-kind3`):

1. **Repository herunterladen & in den Ordner wechseln:**
   ```bash
   git clone [https://github.com/albertuszerk/playlist4kids.git](https://github.com/albertuszerk/playlist4kids.git) && cd playlist4kids
   ```
2. **Vorlage `.env.example` nach `.env` kopieren (bleibt direkt im Ordner `playlist4kids` liegen):**
   ```bash
   cp .env.example .env
   ```
3. **`.env` öffnen und Werte für Admin oder Kind eintragen (speichern mit `Strg+O`, schliessen mit `Strg+X`):**
   ```bash
   nano .env
   ```
4. **Installation starten:**
   ```bash
   sudo bash setup.sh
   ```

`setup.sh` liest deine `.env` automatisch ein und richtet Docker-Container (`Navidrome`, `Syncthing`, optional `slskd`), den dauerhaften WLAN-Powersave-Fix (`wifi.powersave = 2`), das nächtliche Zeitkapsel-Backup sowie auf Kinder-Nodes den GPIO-Hardware-Dienst ein.

---

> **ACHTUNG – DEINSTALLATION / RÜCKBAU:** Der folgende Befehl **deinstalliert** alle Dienste, Container, den Backup-Cronjob, den WLAN-Fix und den Programmordner `/opt/playlist4kids` wieder. Deine Musik- und Playlist-Archive (`/soulseek/...`) werden dabei **nicht** gelöscht:

```bash
cd ~/playlist4kids && sudo bash uninstall.sh
```

---

## Bildergalerie

Weitere Einblicke in Alltag, Technik und Praxistipps rund um **X-Playlist for Kids**:

| | |
| :---: | :---: |
| ![Ruhe und Gelassenheit dank X-Playlist for Kids](images/ruhe-und-gelassenheit-dank-playlist4kids.jpg)<br>**Ruhe & Gelassenheit:** Familienabend ohne Bildschirm-Diskussionen | ![X-Playlist for Kids reduziert Bildschirmzeit](images/playlist4kids-reduziert-screentime.jpg)<br>**Weniger Bildschirmzeit:** Handy und Tablet bleiben im Körbchen |
| ![Das Eltern-Smartphone bleibt unberührt](images/eltern-smartphone-bleibt-unberuehrt.jpg)<br>**Eltern-Entlastung:** Das Smartphone muss nicht mehr ausgeliehen werden | ![Handyfreier Einsatz für Gruppen und Unterricht](images/playlist4kids-fuer-den-handyfreien-schulunterricht.jpg)<br>**Handyfrei vernetzt:** Auch für Gruppen und handyfreien Schulunterricht |
| ![Innenleben und Verkabelung der DIY-Musikbox](images/diy-musikbox2.jpg)<br>**Blick ins Innere:** Saubere Verkabelung der Tasten am Pi | ![Automatische Synchronisation und Sicherung](images/sync-und-cloud-sicherung.jpg)<br>**Sync & Jahres-Zeitkapsel:** Automatischer Abgleich und Langzeit-Archiv |
| ![Soulseek-Suchfilter-Trick bei blockierten Künstlernamen](images/such-tricks.jpg)<br>**Such-Trick:** Bei `0` Treffern nach dem Songtitel suchen (siehe [FAQ.md](FAQ.md)) | ![Ressourcen-Check: RAM, Netzteil und WLAN-Powersave](images/ressourcen-check.jpg)<br>**Ressourcen-Check:** Mind. 1 GB RAM, 2,5 A Netzteil & `wifi.powersave = 2` |

---

## Weiterführende Dokumentation

* **[HARDWARE.md](HARDWARE.md)** – Exakte Pinbelegung, 6-Bit-Tastenleiste, 3-Pin-Piezo, Status-LED und alle 4 SVG-Lötschemen
* **[FAQ.md](FAQ.md)** – Soulseek-Suchfilter-Trick bei Megastars, WLAN-Powersave-Fix (`wifi.powersave = 2`), RAM-Erfahrungen, Jahres-Zeitkapsel und Peers einfach erklärt

---

## Lizenz

Dieses Projekt steht unter der im Repository hinterlegten Open-Source-Lizenz.
