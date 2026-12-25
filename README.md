![X-Playlist for Kids Banner](images/playlist4kids-banner.jpg)

# X-Playlist for Kids – Die bildschirmfreie Kinder-Musikbox

![Version](https://img.shields.io/badge/Version-1.0-orange)
![OS](https://img.shields.io/badge/OS-Raspberry%20Pi%20OS%20Lite-blue)
![Hardware](https://img.shields.io/badge/Hardware-Raspberry%20Pi%203%2F4-green)
![Stack](https://img.shields.io/badge/Stack-Docker%20%7C%20Python%203-ffd343)
![Lizenz](https://img.shields.io/badge/Lizenz-CC%20BY--NC--SA%204.0-lightgrey)
![Vibe](https://img.shields.io/badge/Vibe-100%25%20Bildschirmfrei-orange)
![Ziel](https://img.shields.io/badge/Ziel-Familienfrieden-success)
![Modus](https://img.shields.io/badge/Modus-Lokal%20%26%20Offline-red)

Bildschirmfreies Multi-Pi-Musiksystem für Familien – mit **slskd**, **Navidrome**, **Syncthing**, automatischem MP3-Konverter, Löschschutz, microSD-Kopfhörern und Langzeit-Backup.

> **Direkt loslegen:** Du willst erst sehen, wie einfach die Einrichtung in wenigen Schritten läuft? **[→ Direkt zum Schnellstart (Vorbereitung, Installation & Rückbau)](#schnellstart-vorbereitung-installation--rückbau)**

---

## Warum dieses Projekt?

Kinder wollen ihre Lieblingslieder und Playlisten hören – doch im Alltag landet dafür fast immer das Eltern-Smartphone in Kinderhänden. Kurz darauf laufen Videos, Werbung und endlose Vorschläge statt einfach nur Musik.

![Bildschirmstress vs. entspanntes Hören per Knopfdruck](images/die-bildschirmfreie-kinder-musikbox.jpg)

**X-Playlist for Kids** trennt Musik konsequent vom Bildschirm:

* **Kein Smartphone im Kinderzimmer:** Bedienung per 6-Bit-Tastenleiste (mit aktivem 3-Pin-Piezo und Status-LED) sowie über Offline-Kopfhörer mit microSD-Kartenslot.
* **Kein Abo, keine Cloud-Abhängigkeit beim Hören, kein Algorithmus:** Alle Dateien liegen lokal im eigenen Heimnetz.
* **Entlastung für Eltern & echte Selbstständigkeit:** Das Eltern-Handy bleibt liegen – die Kinder suchen ihre Wunschmusik selbst, pflegen eigene Playlisten und starten sie per Knopfdruck.

---

## Systemarchitektur (Multi-Pi-Verbund)

Das System besteht aus einem **Admin-Pi** und bis zu drei unabhängigen **Kinder-Pis**, die ihre Musikordner lokal über **Syncthing** abgleichen. Auf **allen** Knoten laufen die Core-Dienste **`slskd`**, **`Navidrome`** und **`Syncthing`** – so können die Kinder ihre Lieblingsmusik und Playlisten komplett eigenständig verwalten, während über `.env` gezielt gesteuert wird, ob nur der Admin löschen darf:

| Knoten | Rolle | Speicher & Aufgaben |
| :--- | :--- | :--- |
| **`pi-admin1`** | Verwaltung & Zentrale | **4- bis 5-fache microSD-Kapazität** gegenüber den Kinder-Pis (nimmt physisch die MP3-Sammlungen aller Kinder als Master-Archiv auf), volle Löschrechte, eigenes `slskd` & `Navidrome`, optional ebenfalls mit Tastenleiste, Piezo & LED (z. B. für Tests und Demos) |
| **`pi-kind1`** | Kinder-Node 1 | Eigenes `slskd` (selbst Musik suchen) & `Navidrome` (eigene Playlisten erstellen), 6-Tasten-Steuerung, microSD-Export |
| **`pi-kind2`** | Kinder-Node 2 | Eigenes `slskd` (selbst Musik suchen) & `Navidrome` (eigene Playlisten erstellen), 6-Tasten-Steuerung, microSD-Export |
| **`pi-kind3`** | Kinder-Node 3 | Eigenes `slskd` (selbst Musik suchen) & `Navidrome` (eigene Playlisten erstellen), 6-Tasten-Steuerung, microSD-Export |

![Zentrale Verwaltung durch den Admin-Pi für alle Kinder-Nodes](images/verantwortlich-ist-der-admin.jpg)

---

## So funktioniert der Workflow

### 1. Musik selbst finden mit `slskd` (Soulseek)

Die Kinder (oder Eltern) suchen neue Wunschmusik direkt über die Weboberfläche von `slskd` im Peer-to-Peer-Netzwerk – die geladenen Titel landen automatisch im eigenen Kinderordner. Fremdformate wie FLAC, M4A oder OGG werden im Hintergrund automatisch in kopfhörertaugliche **320-kbps-MP3-Dateien** umgewandelt.

![Musikbeschaffung über den Soulseek-MP3-Pool](images/soulseek-mp3-pool.jpg)

### 2. Eigene Playlisten erstellen mit Navidrome

**Navidrome** indiziert die lokale Musiksammlung automatisch. Jedes Kind kann seine eigenen Playlisten zusammenstellen und direkt auf die 6 Tasten der Musikbox legen.

![Playlisten erstellen mit Navidrome und auf die 6 Tasten legen](images/playlisten-erstellen-mit-navidrome.jpg)

### 3. Bildschirmfrei hören über microSD-Kopfhörer

Für unterwegs oder ruhige Momente werden die gewünschten Songs am Pi auf eine microSD-Karte kopiert und direkt in den Kopfhörer gesteckt – ganz ohne Handy, WLAN oder Bildschirm.

![Songs werden auf die microSD-Karte kopiert und direkt im Kopfhörer abgespielt](images/songs-sind-auf-der-mikrosd-karte.jpg)

### 4. Hardware & DIY-Aufbau

Jeder Kinder-Node (und auf Wunsch auch der Admin-Pi) läuft auf einem **Raspberry Pi (mind. 1 GB RAM, empfohlen Pi 3B / 3B+ / 4)** mit stabilem **5 V / 2,5 A Netzteil**, einer **6-Bit-Button-Leiste (7 Kabel)**, einem **aktiven 3-Pin-Piezo-Modul** und einer **grünen Status-LED (mit 330 Ω Vorwiderstand)**.

![DIY-Aufbau der vier Kinder-Musikboxen in der Werkstatt](images/diy-musikbox1.jpg)

> Alle exakten SVG-Lötschemen, die geprüfte GPIO-Pinbelegung und die Einkaufsliste findest du in der **[Hardware- & Lötanleitung (HARDWARE.md)](HARDWARE.md)**.

### 5. Schreibtisch-Grundplatten (150 × 65 mm, 9 Themes & Alu-Sammelbogen)

Für die intuitive Bedienung auf dem Schreibtisch stehen **9 kindgerechte Vektor-Vorlagen (`150 × 65 mm`)** bereit – optimiert für den Direktdruck auf **3 mm Alu-Dibond (matt laminiert)**:

<table>
  <tr>
    <td align="center" width="50%">
      <a href="images/grundplatte-150x65mm-01-greifvogel.svg">
        <img src="images/grundplatte-150x65mm-01-greifvogel.svg" alt="Grundplatte Theme 01 – Greifvogel" width="100%" />
      </a>
      <br /><sub><b>01 – Greifvogel (Alpenhimmel)</b></sub>
    </td>
    <td align="center" width="50%">
      <a href="images/grundplatte-150x65mm-04-classic.svg">
        <img src="images/grundplatte-150x65mm-04-classic.svg" alt="Grundplatte Theme 04 – Classic" width="100%" />
      </a>
      <br /><sub><b>04 – Classic (Dunkelblau / Tech)</b></sub>
    </td>
  </tr>
</table>

* **Alle 9 Einzel-Themes (`/images/`):** [01 Greifvogel](images/grundplatte-150x65mm-01-greifvogel.svg) · [02 Ozean](images/grundplatte-150x65mm-02-ozean.svg) · [03 Blumenwiese](images/grundplatte-150x65mm-03-blumenwiese.svg) · [04 Classic](images/grundplatte-150x65mm-04-classic.svg) · [05 Dschungel](images/grundplatte-150x65mm-05-dschungel.svg) · [06 Garten](images/grundplatte-150x65mm-06-garten.svg) · [07 Märchenwald](images/grundplatte-150x65mm-07-maerchenwald.svg) · [08 Kids](images/grundplatte-150x65mm-08-kids.svg) · [09 Konzert](images/grundplatte-150x65mm-09-konzert.svg)
* **Druckfertiger Alu-Dibond-Sammelbogen (alle 9 Themes auf `456 × 201 mm` + 3 mm Beschnitt = `462 × 207 mm`):** [grundplatten-sammelbogen-462x207mm.pdf](images/grundplatten-sammelbogen-462x207mm.pdf) | [grundplatten-sammelbogen-462x207mm.svg](images/grundplatten-sammelbogen-462x207mm.svg) *(Details zu Bohrmassen & Zuschnitt siehe [HARDWARE.md](HARDWARE.md) und [FAQ.md](FAQ.md))*

---

## Konfiguration, Kindersicherheit & Langzeit-Archiv

* **Flache Master-Konfiguration (`.env`):** Jeder Pi wird über eine einzige `.env`-Datei mit vollständig ausgeschriebenen absoluten Pfaden sowie klar getrennten Skripten (`setup.sh` und `uninstall.sh`) eingerichtet und bei Bedarf sauber zurückgebaut.
* **Löschschutz pro Kind (`ALLOW_CHILD_DELETE`):** Kinder dürfen Musik suchen und Playlisten erstellen – über `true` oder `false` legt der Admin pro Node fest, ob Dateien auch vom Kind gelöscht werden dürfen oder ob nur der Admin löschen darf.
* **Langzeit-Backup als Jahres-Zeitkapsel + Cloud-Historie:** Alle MP3-Dateien, Klartext-Playlisten (`.m3u`) und der Navidrome-Datenbank-Snapshot (`navidrome-backup.db`) liegen sauber getrennt in eigenen Ordnern und werden in die Cloud synchronisiert. Die Playlisten tragen bewusst **nur die Jahreszahl** im Namen (z. B. `My-Fav-List-2026.m3u`, `My-Fav-List-2027.m3u`, `My-Fav-List-2028.m3u`) – innerhalb eines Jahres überschreibt der Export dieselbe Datei (tägliche Änderungen sichert die Cloud-Historie), am Jahreswechsel entsteht automatisch die nächste Zeitkapsel. So sieht das Kind auch nach 10 oder 20 Jahren auf einen Blick und unabhängig von jeder Cloud-Historie, welche Lieder in welchem Jahr seine Favoriten waren.

![Zentrale Konfiguration über .env sowie setup.sh und uninstall.sh](images/zentrale-konfiguration.jpg)

---

## Projektstruktur

```text
playlist4kids/
├── README.md          # Projektübersicht & Schnellstart (diese Seite)
├── HARDWARE.md        # Einkaufsliste, GPIO-Belegung & SVG-Lötschemen
├── FAQ.md             # Praxistipps (VPN, Ports, Such-Trick, WLAN-Fix, Swap)
├── DEVELOPER.md       # Technik-Details (3-fach-Tasten, Piezo-Töne, Konverter)
├── .env.example       # Vorlage für die Master-Konfiguration
├── .gitignore         # Schützt lokale .env-Passwörter vor versehentlichem Upload
├── setup.sh           # Automatische Einrichtung eines Pi-Nodes
├── uninstall.sh       # Saubere Deinstallation / Rückbau
├── LICENSE            # CC BY-NC-SA 4.0 Lizenz
└── images/            # Projektgrafiken, Icons & technische SVG-Schemen
```

---

## Schnellstart (Vorbereitung, Installation & Rückbau)

### 1. Vorbereitung: Raspberry Pi mit dem Raspberry Pi Imager aufsetzen

Bevor `setup.sh` läuft, muss das Betriebssystem sauber auf die System-microSD geschrieben werden:

1. Lade den offiziellen **[Raspberry Pi Imager](https://www.raspberrypi.com/software/)** auf deinen PC/Laptop und stecke die System-microSD ein (Kinder-Pi z. B. 32–64 GB; Admin-Pi 4- bis 5-fach grösser, z. B. 128–256 GB).
2. Wähle dein Raspberry-Pi-Modell und als Betriebssystem **Raspberry Pi OS Lite (64-Bit)** *(ohne Desktop-Oberfläche – spart RAM und sorgt für maximale Stabilität)*.
3. Öffne vor dem Schreiben die **Einstellungen (OS Customisation)** und konfiguriere:
   * **Hostname:** z. B. `pi-admin1`, `pi-kind1`, `pi-kind2` oder `pi-kind3`
   * **Benutzername & Passwort:** eigenen Linux-Benutzer anlegen *(Standard in `.env.example`: `sysadmin`)*
   * **WLAN & Zeitzone:** Heimnetz-WLAN sowie Zeitzone `Europe/Zurich` eintragen
   * **Dienste:** **SSH aktivieren** (mit Passwort-Authentifizierung)
4. Image schreiben, microSD in den Pi einlegen, einschalten und 2 Minuten warten.
5. **Fixe IP-Adresse im Router vergeben:** Reserviere im Router per DHCP-Reservierung für jeden Pi eine dauerhafte IP-Adresse. So bleiben Browser-Lesezeichen, Port-Forwarding (`Kind 1–3: 50301–50303`, `Admin: 50309` bzw. `50301`) und VPN-Zugriffe von unterwegs dauerhaft stabil.

---

### 2. INSTALLATION (Raspberry Pi Node einrichten)

Verbinde dich per SSH mit dem Pi (`ssh sysadmin@<PI-IP>`). Die Datei `.env.example` dient als **Vorlage** und bleibt unverändert – kopiere sie direkt im Ordner `playlist4kids` nach **`.env`** und passe sie gemäss der Checkliste ganz oben in der Datei an:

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

`setup.sh` richtet automatisch die Core-Docker-Container (`slskd` inkl. optimierter `slskd.yml`, `Navidrome` und `Syncthing`), den dauerhaften WLAN-Powersave-Fix (`wifi.powersave = 2`), den automatischen MP3-Konverter (`ffmpeg`, alle 5 Min.), das nächtliche Zeitkapsel-Backup sowie den GPIO-Hardware-Dienst ein.

---

### 3. Web-Oberflächen im Browser starten

Nach Abschluss der Installation öffnest du alle Dienste bequem von jedem PC, Tablet oder Smartphone im Heimnetz (oder von unterwegs per VPN) direkt im Browser – ersetze `<PI-IP>` durch die fixe IP-Adresse deines Raspberry Pi:

| Dienst | Browser-Adresse | Aufgabe |
| :--- | :--- | :--- |
| **`slskd` (Soulseek)** | `http://<PI-IP>:5030` | Neue Wunschmusik suchen & direkt in den Musikordner laden |
| **`Navidrome`** | `http://<PI-IP>:4533` | Musikbibliothek durchstöbern & Playlisten erstellen |
| **`Syncthing`** | `http://<PI-IP>:8384` | Ordner zwischen Admin-Pi und Kinder-Pis abgleichen |

---

> **ACHTUNG – DEINSTALLATION / RÜCKBAU:** Der folgende Befehl **deinstalliert** alle Dienste, Container, den MP3-Konverter, den Backup-Cronjob, den WLAN-Fix und den Programmordner `/opt/playlist4kids` wieder. Deine Musik- und Playlist-Archive (`MUSIC_DIR` und `PLAYLIST_DIR`) werden dabei **nicht** gelöscht:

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

* **[HARDWARE.md](HARDWARE.md)** – Einkaufsliste, exakte Pinbelegung, 6-Bit-Tastenleiste, 3-Pin-Piezo, Status-LED, Alu-Grundplatte (`150 × 65 mm`) und alle 4 SVG-Lötschemen
* **[FAQ.md](FAQ.md)** – VPN-Zugriff, Router Port-Forwarding & `canyouseeme.org`, `slskd.yml`-MOD, MP3-Konverter, Such-Trick, WLAN-Fix, Swapfile und alle 9 Grundplatten-Themes
* **[DEVELOPER.md](DEVELOPER.md)** – Technische Architektur, 3-fach-Belegung der 6 Tasten, Piezo-Signaltöne, LED-Zustände und Skript-Interna

---

## Lizenz & Tags

Creative Commons Attribution-NonCommercial-ShareAlike 4.0 International (CC BY-NC-SA 4.0)

### Mitwirkende

* **Vision & Pädagogische Gesamtleitung:** Albertus Zerk
* **Technik-Partner:** Gemini AI

**Hashtags:** #playlist4kids #xplaylist4kids #albertuszerk #raspberrypi #navidrome #slskd #soulseek #syncthing #docker #linux #opensource #selfhosted #screenfree #bildschirmfrei #kindermusikbox #musicbox #microsd #offlineaudio #gpio #diy #maker #medienkompetenz #digitalsouveraenitaet #digitalautonomie #dataownership #privacybydesign #pedagogy #familienprojekt #handyfrei #zeitkapsel #m3u
