# Häufige Fragen & Praxistipps (FAQ) – X-Playlist for Kids

[← Zurück zur Übersicht (README.md)](README.md) · [Hardware & Löten (HARDWARE.md)](HARDWARE.md) · [Entwickler-Doku (DEVELOPER.md)](DEVELOPER.md)

Hier findest du bewährte Tricks aus der Praxis, Netzwerkgrundlagen (Port-Forwarding & VPN), Erklärungen für Kinder und Eltern sowie Lösungen für typische Stolperfallen rund um **Soulseek (`slskd`)**, **Navidrome**, **Syncthing** und den **Raspberry Pi**.

---

## Inhaltsverzeichnis

1. [Wie starte ich slskd, Navidrome und Syncthing im Browser?](#1-wie-starte-ich-slskd-navidrome-und-syncthing-im-browser)
2. [Warum liefert Soulseek bei manchen Weltstars «0 Treffer»? (Der Such-Trick)](#2-warum-liefert-soulseek-bei-manchen-weltstars-0-treffer-der-such-trick)
3. [Was sind eigentlich «Peers»? (Einfach erklärt)](#3-was-sind-eigentlich-peers-einfach-erklärt)
4. [Download-Ordner als Upload-Share und der slskd-MOD](#4-download-ordner-als-upload-share-und-der-slskd-mod)
5. [Router Port-Forwarding, Port-Nummerierung und Test mit canyouseeme.org](#5-router-port-forwarding-port-nummerierung-und-test-mit-canyouseemeorg)
6. [Wie ändere ich Passwörter, Soulseek-Zugangsdaten oder Einstellungen nachträglich?](#6-wie-ändere-ich-passwörter-soulseek-zugangsdaten-oder-einstellungen-nachträglich)
7. [Wie greifen Kinder von unterwegs per VPN auf ihre Musik zu?](#7-wie-greifen-kinder-von-unterwegs-per-vpn-auf-ihre-musik-zu)
8. [Werden Nicht-MP3-Dateien automatisch in MP3 umgewandelt?](#8-werden-nicht-mp3-dateien-automatisch-in-mp3-umgewandelt)
9. [Pi Zero 2 W vs. Pi 3/4 und 1-GB-Swapfile für den Testbetrieb](#9-pi-zero-2-w-vs-pi-34-und-1-gb-swapfile-für-den-testbetrieb)
10. [Warum bricht das WLAN bei Downloads ab (No route to host)?](#10-warum-bricht-das-wlan-bei-downloads-ab-no-route-to-host)
11. [Wie funktioniert die Jahres-Zeitkapsel beim Backup?](#11-wie-funktioniert-die-jahres-zeitkapsel-beim-backup)
12. [Wie schütze ich die Musiksammlung vor versehentlichem Löschen?](#12-wie-schütze-ich-die-musiksammlung-vor-versehentlichem-löschen)
13. [Wie kommen die Lieder auf die Offline-Kopfhörer?](#13-wie-kommen-die-lieder-auf-die-offline-kopfhörer)
14. [Was tun, wenn ein bestimmtes Album gar nicht auffindbar ist?](#14-was-tun-wenn-ein-bestimmtes-album-gar-nicht-auffindbar-ist)
15. [Wie müssen die Playlisten in Navidrome benannt werden? (Beschriftungs-How-to)](#15-wie-müssen-die-playlisten-in-navidrome-benannt-werden-beschriftungs-how-to)
16. [Schreibtisch-Grundplatten (150 × 65 mm) & Alu-Sammelplatte](#16-schreibtisch-grundplatten-150--65-mm--alu-sammelplatte)
17. [Warum leuchtet die grüne Status-LED im Standby nicht?](#17-warum-leuchtet-die-grüne-status-led-im-standby-nicht)

---

## 1. Wie starte ich slskd, Navidrome und Syncthing im Browser?

Die Raspberry Pis laufen komplett ohne Monitor und Tastatur. Alle drei Dienste werden bequem über jeden Browser (PC, Laptop, Tablet oder Smartphone) im Heimnetz aufgerufen – ersetze `<PI-IP>` durch die fixe IP-Adresse des jeweiligen Pi (z. B. `192.168.1.51`):

| Dienst | Browser-Adresse | Login & Aufgabe |
| :--- | :--- | :--- |
| **`slskd` (Soulseek)** | `http://<PI-IP>:5030` | Login gemäss `.env` (`SLSKD_WEB_USER` / `SLSKD_WEB_PASS`) · Wunschmusik suchen & laden |
| **`Navidrome`** | `http://<PI-IP>:4533` | Beim ersten Aufruf eigenen Benutzer anlegen · Musik hören & Playlisten pflegen |
| **`Syncthing`** | `http://<PI-IP>:8384` | Lokale Ordner-Synchronisation zwischen Admin-Pi und Kinder-Pis einrichten |

**Tipp:** Lege für jedes Kind auf dem Familien-PC oder Laptop direkte Lesezeichen auf `slskd` und `Navidrome` seines eigenen Pi an.

---

## 2. Warum liefert Soulseek bei manchen Weltstars «0 Treffer»? (Der Such-Trick)

Beim Praxistest mit 50 Wunschkünstlern fiel sofort auf: Selbst kleinere Künstler und lokale Bands aus dem deutschsprachigen Raum liefern dutzende bis hunderte Treffer – doch ausgerechnet bei einigen globalen Megastars (z. B. **Lady Gaga**, **Beyoncé**, **Adele** oder **Rihanna**) zeigt `slskd` exakt **0 Ergebnisse**.

**Der Grund:** Das Soulseek-Netzwerk filtert bestimmte, sehr bekannte Künstlernamen serverseitig aus der direkten Suche heraus. Die Dateien selbst sind aber bei tausenden Nutzern vorhanden.

![Soulseek-Suchfilter-Trick: Bei 0 Treffern nach dem Songtitel suchen](images/such-tricks.jpg)

**Die Lösung (Pflicht-Trick):**
* Suche **nicht nach dem Künstlernamen**, sondern direkt nach dem **Songtitel** oder dem **Albumnamen**.
* *Beispiele:*
  * Statt `Adele` → `Rolling in the Deep` oder `21` suchen.
  * Statt `Lady Gaga` → `Poker Face` oder `Bad Romance` suchen.
  * Statt `Rihanna` → `Umbrella` oder `Diamonds` suchen.
  * Statt `Beyoncé` → `Halo` oder `Crazy in Love` suchen.
* **Tipp:** Schreibfehler oder zusätzliche Wörter weglassen – oft reichen die 2–3 markantesten Wörter aus dem Songtitel.

---

## 3. Was sind eigentlich «Peers»? (Einfach erklärt)

Bei Diensten wie Spotify liegt alle Musik auf riesigen zentralen Firmen-Servern. **Soulseek (`slskd`)** funktioniert anders: Es gibt keinen zentralen Musikserver, sondern ein direktes Tauschnetzwerk von Musik-Fans auf der ganzen Welt.

* **Peers** (englisch für *Gleichgesinnte*) sind schlicht die Computer anderer Musik-Fans, die gerade online sind und ihre Musiksammlung direkt teilen.
* **Kurz für Kinder erklärt:** *«Peers sind Musik-Fans weltweit, die ihre Lieder direkt miteinander teilen.»*
* **Gut zu wissen:** Da echte Menschen dahinterstecken, schwankt die Anzahl der Treffer je nach Tageszeit. Bei seltenen oder lokalen Künstlern lohnt es sich, die Suche **abends** noch einmal zu wiederholen – dann sind deutlich mehr europäische Peers online.

---

## 4. Download-Ordner als Upload-Share und der slskd-MOD

Soulseek lebt vom gegenseitigen Geben und Nehmen: Wer selbst gar nichts freigibt, wird von vielen Peers automatisch in der Warteschlange nach hinten gestellt oder blockiert. Bewusst gibt es deshalb keinen Schalter, der den Upload komplett abschaltet – wer teilnimmt, gibt fair ein kleines Stück zurück.

**Deshalb konfiguriert `setup.sh` den Download-Ordner (`MUSIC_DIR`) gleichzeitig als Upload-Ordner für die Welt** – unter dem neutralen Share-Namen `[Musik]/downloads`. Damit der Raspberry Pi und dein Heimnetz-Internet dabei niemals überlastet werden, erzeugt `setup.sh` automatisch eine optimierte `slskd.yml` (unser `slskd`-MOD):

* **Upload-Slots begrenzt (`3`):** Maximal drei fremde Peers gleichzeitig – schützt CPU und microSD.
* **Upload-Geschwindigkeit gedrosselt (`200 KiB/s`):** Dein Internetanschluss zu Hause bleibt für Videocalls und Surfen völlig unberührt.
* **Tages-Traffic-Limit (`2.000 MB / Tag`):** Verhindert Dauerlast rund um die Uhr.
* **Download-Slots begrenzt (`5`):** Schont SD-Karte und Arbeitsspeicher des Pi.
* **Strikte Regex-Filter:** Temporäre Dateien (`.tmp`, `.part`, `.converting-*`), Syncthing-Metadaten (`.stfolder`, `.stignore`, `.syncthing.*`), Playlisten (`.m3u`) und Datenbanken (`.db`) werden automatisch vom Teilen ausgeschlossen – nach draussen gehen ausschliesslich fertige Musikdateien.

Alle Grenzwerte lassen sich bei Bedarf zentral in deiner `.env` anpassen.

---

## 5. Router Port-Forwarding, Port-Nummerierung und Test mit canyouseeme.org

Damit `slskd` zuverlässig und ohne Abbrüche laden kann, muss jeder Raspberry Pi von aussen über seinen eigenen **P2P-Port** erreichbar sein.

### Merksichere Port-Nummerierung bei mehreren Pis im gleichen Haushalt

Wenn mehrere Pis im selben Heimnetz laufen, darf jeder Port nur **einmal** weitergeleitet werden. Vergib deshalb pro Kind eine intuitive Nummerierung in der `.env` und leite jeden Port im Router **1:1 (TCP und UDP)** auf die **fixe IP-Adresse** (DHCP-Reservierung) des jeweiligen Pi weiter:

| Knoten | Empfohlener `SLSKD_LISTEN_PORT` | Router Port-Forwarding (extern → intern) |
| :--- | :---: | :--- |
| **`pi-kind1`** | `50301` | Port `50301` (TCP/UDP) → fixe IP von `pi-kind1` auf Port `50301` |
| **`pi-kind2`** | `50302` | Port `50302` (TCP/UDP) → fixe IP von `pi-kind2` auf Port `50302` |
| **`pi-kind3`** | `50303` | Port `50303` (TCP/UDP) → fixe IP von `pi-kind3` auf Port `50303` |
| **`pi-admin1`** | `50309` *(oder `50301`)* | Port `50309` (TCP/UDP) im selben Haushalt · in einem eigenen Haushalt ebenfalls `50301` |

*(Hinweis: Jeder Pi benötigt zusätzlich einen eigenen Soulseek-Benutzernamen in seiner `.env`, damit sich die Knoten im Soulseek-Netzwerk nicht gegenseitig abmelden.)*

### Erreichbarkeit prüfen mit `canyouseeme.org`

1. Stelle sicher, dass `slskd` auf dem jeweiligen Pi läuft.
2. Öffne im Browser **[canyouseeme.org](https://canyouseeme.org/)** (oder einen anderen Port-Checker).
3. Trage deinen weitergeleiteten Port (z. B. `50301`) ein und klicke auf **Check Port**.
4. **Ergebnis «Success»:** Port-Forwarding funktioniert perfekt. **Ergebnis «Error»:** Prüfe im Router, ob TCP **und** UDP auf die korrekte fixe IP zeigen und ob dein Internetanbieter evtl. DS-Lite / CGNAT nutzt.

---

## 6. Wie ändere ich Passwörter, Soulseek-Zugangsdaten oder Einstellungen nachträglich?

**Goldene Regel (Single Source of Truth):** Ändere Einstellungen **niemals** von Hand direkt in `docker-compose.yml` oder `slskd.yml`, sondern **immer ausschliesslich in deiner `.env`** – und stosse danach `setup.sh` erneut an.

**Standardisiertes Vorgehen (gilt für `SLSKD_SLSK_USER`, `SLSKD_SLSK_PASS`, `SLSKD_WEB_PASS`, Ports, Limits, GPIO usw.):**

1. **Per SSH mit dem betroffenen Pi verbinden** *(IP-Adresse anpassen)*:
   ```bash
   ssh sysadmin@<PI-IP>
   ```
2. **In den Projektordner wechseln und `.env` anpassen** *(speichern mit `Strg+O`, schliessen mit `Strg+X`)*:
   ```bash
   cd ~/playlist4kids && nano .env
   ```
3. **`setup.sh` erneut ausführen** *(übernimmt alle neuen Werte sauber in Container, `slskd.yml`, Cronjob und Dienste – deine Musik, Playlisten und Datenbank bleiben dabei komplett erhalten)*:
   ```bash
   sudo bash setup.sh
   ```
4. **Nur falls du reine `slskd.yml`-Limits geändert hast** *(z. B. Upload-Slots oder Bandbreite)*, den `slskd`-Container noch kurz neu laden *(bei Benutzer- oder Passwortwechsel startet Docker den Container bereits in Schritt 3 automatisch neu)*:
   ```bash
   sudo docker restart playlist4kids-slskd
   ```

*Verifikation:* Mit `docker ps` prüfen, ob `playlist4kids-slskd` sauber läuft, und im Browser kurz `http://<PI-IP>:5030` öffnen.

---

## 7. Wie greifen Kinder von unterwegs per VPN auf ihre Musik zu?

Ob im Ferienlager, bei den Grosseltern oder im Zug: Über ein **heimisches VPN** (z. B. **WireGuard** direkt auf dem eigenen Router wie GL.iNet, FRITZ!Box oder pfSense/OPNsense) können Kinder und Eltern von unterwegs sicher mit Smartphone oder Laptop auf den eigenen Musik-Pool zugreifen – ganz ohne Navidrome ungeschützt ins Internet zu stellen.

**So funktioniert es:**
1. VPN-Verbindung (z. B. WireGuard-App) auf dem Smartphone oder Laptop einschalten.
2. Im Browser (oder einer Subsonic-kompatiblen Musik-App) einfach die gewohnte lokale Adresse `http://<PI-IP>:4533` öffnen.
3. Dank fixer IP-Adresse per DHCP-Reservierung im Router funktioniert der Zugriff jederzeit zuverlässig – die gesamte eigene Musikbibliothek und alle Playlisten sind weltweit abrufbar.

---

## 8. Werden Nicht-MP3-Dateien automatisch in MP3 umgewandelt?

**Ja.** Über Soulseek landen immer wieder Titel in Formaten wie **FLAC**, **M4A**, **OGG**, **WAV**, **OPUS**, **WMA** oder **AAC** im Download-Ordner. Einfache microSD-Kopfhörer spielen jedoch oft nur reine **MP3-Dateien** zuverlässig ab.

`setup.sh` richtet deshalb automatisch den Hintergrunddienst **`playlist4kids-mp3-converter.timer`** ein (`ENABLE_MP3_CONVERTER=true`):
* Prüft alle **5 Minuten** den Musikordner (`MUSIC_DIR`).
* Verarbeitet nur Dateien, die mindestens 2 Minuten alt sind, und ignoriert `.syncthing.*`-, `.tmp`- und `.part`-Dateien – **aktive Downloads und Syncthing werden niemals gestört**.
* Wandelt Fremdformate per `ffmpeg` in hochwertige **320-kbps-MP3-Dateien** um (inkl. Erhalt aller ID3-Metadaten wie Titel, Künstler und Album).
* Löscht die Originaldatei erst, nachdem die neue MP3 fehlerfrei geschrieben wurde.

---

## 9. Pi Zero 2 W vs. Pi 3/4 und 1-GB-Swapfile für den Testbetrieb

Unsere Praxistests haben gezeigt: Der komplette Stack aus **`slskd` + `Navidrome` + `Syncthing`** läuft zwar auf einem **Raspberry Pi Zero 2 W (512 MB RAM)**, bewegt sich dort aber dauerhaft an der Speichergrenze.

![Ressourcen-Check: Mindestens 1 GB RAM, 2,5-A-Netzteil und deaktivierter WLAN-Powersave](images/ressourcen-check.jpg)

**Empfehlung für den stabilen Familien-Alltag:**
* **Arbeitsspeicher:** Mindestens **1 GB RAM** (z. B. **Raspberry Pi 3B, 3B+ oder Pi 4**).
* **Stromversorgung:** Ein echtes, stabilisiertes **5 V / mind. 2,5 A Netzteil** (keine schwachen Handy-Ladegeräte).
* **Speicherkarte:** Marken-microSD (Class 10 / A1 oder A2); beim **Admin-Pi** die **4- bis 5-fache Kapazität** gegenüber den Kinder-Pis einplanen, da dort die MP3-Sammlungen aller Kinder zusammenlaufen.

### Optional: 1-GB-Swapfile für den Testbetrieb auf einem Pi Zero 2 W

Wenn du das System testhalber auf einem **Pi Zero 2 W (512 MB RAM)** betreibst, verhindert ein 1-GB-Swapfile Abstürze bei parallelen Downloads (`setup.sh` greift bewusst nicht automatisch in den Swap ein, um microSD-Karten nicht ungefragt zu belasten).

**INSTALLATION / EINRICHTUNG (1-GB-Swapfile dauerhaft anlegen):**
```bash
sudo fallocate -l 1G /swapfile && sudo chmod 600 /swapfile && sudo mkswap /swapfile && sudo swapon /swapfile && echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab
```
*Prüfen mit:* `free -h && swapon --show`

---

> **ACHTUNG – DEINSTALLATION / RÜCKBAU:** Der folgende Befehl **deaktiviert und löscht** das 1-GB-Swapfile wieder vollständig und entfernt den Eintrag aus `/etc/fstab`:
```bash
sudo swapoff /swapfile && sudo sed -i '\|/swapfile none swap sw 0 0|d' /etc/fstab && sudo rm -f /swapfile
```

---

## 10. Warum bricht das WLAN bei Downloads ab (No route to host)?

Auf aktuellen Raspberry-Pi-OS-Systemen schaltet der NetworkManager das WLAN-Modul gerne in einen Energiesparmodus. Sobald `slskd` oder `Syncthing` viele gleichzeitige Verbindungen aufbauen, «schläft» der WLAN-Chip weg – der Pi ist im Netz nicht mehr erreichbar (`No route to host`) und Downloads brechen ab.

**Die dauerhafte Lösung:** WLAN-Powersave über NetworkManager fest abschalten (`wifi.powersave = 2`). Das `setup.sh`-Skript übernimmt dies automatisch (`ENABLE_WIFI_POWERSAVE_FIX=true`).

**Manuelle INSTALLATION / EINRICHTUNG (WLAN-Powersave dauerhaft deaktivieren):**
```bash
printf '[connection]\nwifi.powersave = 2\n' | sudo tee /etc/NetworkManager/conf.d/99-wifi-powersave-off.conf && sudo systemctl restart NetworkManager
```

---

> **ACHTUNG – DEINSTALLATION / RÜCKBAU:** Der folgende Befehl **entfernt** die WLAN-Powersave-Konfiguration wieder und stellt das Standardverhalten von Raspberry Pi OS her:
```bash
sudo rm -f /etc/NetworkManager/conf.d/99-wifi-powersave-off.conf && sudo systemctl restart NetworkManager
```

---

## 11. Wie funktioniert die Jahres-Zeitkapsel beim Backup?

Viele Backup-Skripte erzeugen täglich Dateien mit vollem Datum und Uhrzeit (`2026-12-21_03-00_playlist.m3u`). Nach wenigen Jahren liegen tausende unübersichtliche Dateien im Ordner. Umgekehrt löschen viele Cloud-Anbieter alte Dateiversionen in ihrer Cloud-Historie bereits nach 30 bis 180 Tagen – für einen Rückblick über 10 oder 20 Jahre reicht die Cloud-Historie allein also nicht aus.

**Unsere Lösung kombiniert Cloud-Historie (kurzfristig) mit einer Jahres-Zeitkapsel (langfristig):**

![Synchronisation und Langzeit-Archiv mit Jahres-Zeitkapsel](images/sync-und-cloud-sicherung.jpg)

* **Saubere Trennung:** Musikdateien (`MUSIC_DIR`) und Playlisten (`PLAYLIST_DIR`) liegen in getrennten Ordnern.
* **Playlisten mit Jahreszahl (`Playlistname-JJJJ.m3u`):** Das nächtliche Export-Skript hängt ausschliesslich die vierstellige Jahreszahl an – kein Monat, kein Tag, keine Uhrzeit:
  ```text
  My-Fav-List-2026.m3u
  My-Fav-List-2027.m3u
  My-Fav-List-2028.m3u
  ```
  Innerhalb des laufenden Jahres wird immer dieselbe Jahresdatei überschrieben (tägliche Zwischenstände übernimmt die Cloud-Historie). Am 1. Januar des Folgejahres entsteht automatisch eine neue Jahresdatei – der Stand des Vorjahres bleibt dauerhaft eingefroren.
* **Datenbank-Snapshot ohne Datum (`navidrome-backup.db`):** Die technische Navidrome-SQLite-Datenbank behält einen einzigen festen Namen, weil hier nur aktuelle Wiederherstellungsstände über die Cloud-Historie relevant sind.
* **Der Vorteil nach 10 oder 20 Jahren:** Schaut dein Kind im Alter von 25 Jahren in seinen Ordner, sieht es sofort und ohne Cloud-Verlauf seine musikalische Entwicklung Jahr für Jahr im menschenlesbaren Klartext (`.m3u`).

---

## 12. Wie schütze ich die Musiksammlung vor versehentlichem Löschen?

Kinder suchen ihre Musik über `slskd` selbst und erstellen eigene Playlisten in `Navidrome`. Über den Parameter `ALLOW_CHILD_DELETE` in der `.env` lässt sich pro Kinder-Node steuern, wie streng die Sammlung vor versehentlichem Löschen geschützt wird:

* `ALLOW_CHILD_DELETE=false` → **Schutz aktiv (Standard für jüngere Kinder):** Nur der Admin darf Songs endgültig entfernen (in Syncthing auf dem Kinder-Pi entsprechend konfigurieren).
* `ALLOW_CHILD_DELETE=true` → **Freigegeben (für ältere Kinder/Jugendliche):** Das Kind darf seine eigene Musiksammlung selbst aufräumen.

Zusätzlich landen alle MP3-Sammlungen der Kinder physisch auf dem grösser dimensionierten **Admin-Pi** sowie in der Cloud-Historie.

---

## 13. Wie kommen die Lieder auf die Offline-Kopfhörer?

Offline-Bluetooth-Kopfhörer mit eingebautem **microSD-Kartenslot** machen Musik komplett unabhängig von Smartphone, WLAN und Bildschirm:

1. Kinder-microSD-Karte per USB-Kartenleser an den Pi (oder PC) stecken.
2. Die gewünschte Taste auf der Schreibtisch-Grundplatte drücken (die Karte wird geprüft, geleert, in exakter Reihenfolge bespielt und automatisch sicher ausgeworfen – dank automatischem MP3-Konverter liegen bereits alle Titel als kompatible MP3-Dateien vor).
3. Sobald der doppelte Bestätigungston ertönt (und die LED 3 Sekunden lang ruhig leuchtet), die Karte aus dem Leser ziehen, direkt in den Slot am Kopfhörer stecken und einschalten – fertig.

---

## 14. Was tun, wenn ein bestimmtes Album gar nicht auffindbar ist?

Falls ein gewünschtes Album trotz Songtitel-Such-Trick und abendlicher Suche nicht über Peers auftaucht, gibt es zwei stressfreie und abofreie Alternativen:

* **DRM-frei kaufen & herunterladen:** Plattformen wie **Bandcamp**, **Qobuz** oder **7digital** bieten Alben und einzelne Songs komplett ohne Kopierschutz als MP3 an – einmal geladen, gehören sie dauerhaft in euren lokalen Musikordner.
* **Gratis-Tipp Bibliothek:** Viele Gemeinde- und Stadtbibliotheken verleihen Musik- und Hörspiel-CDs kostenlos oder gegen eine kleine Jahresgebühr. Einmal sauber als MP3 eingelesen, landen sie direkt auf dem Pi.

---

## 15. Wie müssen die Playlisten in Navidrome benannt werden? (Beschriftungs-How-to)

Auf der Schreibtisch-Grundplatte sieht jedes Kind auf einen Blick, wie eine Playlist in **Navidrome** heissen muss – es gilt eine einfache Regel: **Der Name beginnt mit der Zahl oder dem Begriff von der Taste; alles dahinter ist frei wählbar** *(Gross-/Kleinschreibung spielt keine Rolle)*.

| Taste & Druckart | Aufdruck auf Grundplatte | Wie die Playlist in Navidrome heissen muss | Beispiel in Navidrome |
| :--- | :---: | :--- | :--- |
| **K1–K6 (1× kurz)** | `1…` bis `6…` | Beginnt mit der Zahl `1`–`6` (oder `01`–`06`) | `5 Party` oder `05 Lieblingslieder` |
| **K1–K6 (2× kurz)** | `7…` bis `12…` | Beginnt mit der Zahl `7`–`12` (oder `07`–`12`) | `11 Autofahrt` oder `07 Einschlafen` |
| **K1 (1 s halten)** | `AUTO MIX` *(gestrichelt)* | **Keine Playlist nötig** – der Pi wählt automatisch 50 zufällige MP3s | — |
| **K2 (1 s halten)** | `AUTO NEU` *(gestrichelt)* | **Keine Playlist nötig** – der Pi wählt automatisch die 50 neuesten MP3s | — |
| **K3 (1 s halten)** | `AUTO ♥` *(gestrichelt)* | **Keine Playlist nötig** – in Navidrome einfach bei den Lieblingssongs auf das **Herz-Symbol (♥)** klicken | — |
| **K4 (1 s halten)** | `"Mitlesen normal"` | Beginnt mit `Mitlesen normal` *(z. B. für vorbereitete Leseübungen in normalem Tempo)* | `Mitlesen normal` oder `Mitlesen normal - Buch` |
| **K5 (1 s halten)** | `"Mitlesen langsam"` | Beginnt mit `Mitlesen langsam` *(z. B. für vorbereitete Leseübungen in langsamem Tempo)* | `Mitlesen langsam` oder `Mitlesen langsam - Blatt 4` |
| **K6 (1 s halten)** | `RAUS` | **Keine Playlist nötig** – bricht das Kopieren ab und wirft die microSD sicher aus | — |

> **Tipp zu den Leseübungen (`Mitlesen normal` & `Mitlesen langsam`):** Der Raspberry Pi verändert die Abspielgeschwindigkeit der MP3-Dateien **nicht** selbst. Die beiden Geschwindigkeiten werden im Vorfeld am PC vorbereitet und als separate MP3s in den beiden Playlisten abgelegt – durch die gleiche Vorsilbe `Mitlesen ...` stehen sie in Navidrome sauber direkt untereinander.

---

## 16. Schreibtisch-Grundplatten (150 × 65 mm) & Alu-Sammelplatte

Für das 6-Button-Modul (`56 × 15 mm`, Lochdistanz `50 mm`, `Ø 3 mm`), die Status-LED (`Ø 8 mm`), die Kabeldurchführung (`Ø 7,5 mm`) und die magnetische Parkbucht **`MUSIK-TANK`** stehen **9 massstabsgetreue Vektor-Vorlagen (`150 × 65 mm`)** zum direkten Download bereit:

<table>
  <tr>
    <td align="center" width="50%">
      <a href="images/grundplatte-150x65mm-02-ozean.svg">
        <img src="images/grundplatte-150x65mm-02-ozean.svg" alt="Grundplatte Theme 02 – Ozean (Delfin)" width="100%" />
      </a>
      <br /><sub><b>02 – Ozean (Delfin)</b></sub>
    </td>
    <td align="center" width="50%">
      <a href="images/grundplatte-150x65mm-05-dschungel.svg">
        <img src="images/grundplatte-150x65mm-05-dschungel.svg" alt="Grundplatte Theme 05 – Dschungel (Kolibri)" width="100%" />
      </a>
      <br /><sub><b>05 – Dschungel (Kolibri)</b></sub>
    </td>
  </tr>
</table>

| # | Theme | Motiv | Direkt-Download (`.svg`) |
| :---: | :--- | :--- | :--- |
| **01** | **Alpenhimmel** | Greifvogel | [grundplatte-150x65mm-01-greifvogel.svg](images/grundplatte-150x65mm-01-greifvogel.svg) |
| **02** | **Ozean** | Delfin | [grundplatte-150x65mm-02-ozean.svg](images/grundplatte-150x65mm-02-ozean.svg) |
| **03** | **Blumenwiese** | Schmetterling | [grundplatte-150x65mm-03-blumenwiese.svg](images/grundplatte-150x65mm-03-blumenwiese.svg) |
| **04** | **Classic Tech** | Kopfhörer | [grundplatte-150x65mm-04-classic.svg](images/grundplatte-150x65mm-04-classic.svg) |
| **05** | **Dschungel** | Kolibri | [grundplatte-150x65mm-05-dschungel.svg](images/grundplatte-150x65mm-05-dschungel.svg) |
| **06** | **Frühlingsgarten** | Marienkäfer | [grundplatte-150x65mm-06-garten.svg](images/grundplatte-150x65mm-06-garten.svg) |
| **07** | **Märchenwald** | Schnecke | [grundplatte-150x65mm-07-maerchenwald.svg](images/grundplatte-150x65mm-07-maerchenwald.svg) |
| **08** | **Kids Party** | Trommel | [grundplatte-150x65mm-08-kids.svg](images/grundplatte-150x65mm-08-kids.svg) |
| **09** | **Konzertbühne** | Violine | [grundplatte-150x65mm-09-konzert.svg](images/grundplatte-150x65mm-09-konzert.svg) |

### Alle 9 Themes auf einer 3-mm-Alu-Dibond-Sammelplatte drucken

Statt einzelne Kleinplatten teuer anfertigen zu lassen, liegen alle 9 Themes fertig auf einem **3×3-Sammelbogen** für **3 mm Alu-Dibond mit mattem Schutzlaminat** – kalkuliert für ein **`3,0 mm`**-Sägeblatt mit positivem Spanwinkel inkl. **`0,5 mm`** Nachschliff-Reserve pro innerer Schnittkante (`4,0 mm` Mittelfuge):

![Abstrakte Segmenten-Zeichnung: Endformat 458 × 203 mm (Druckdatei 464 × 209 mm inkl. 3 mm Beschnitt)](images/grundplatten-sammelbogen-464x209mm-schema.svg)

* **Druck-PDF (Schriften in Pfade, TrimBox `458 × 203 mm`):** [grundplatten-sammelbogen-464x209mm.pdf](images/grundplatten-sammelbogen-464x209mm.pdf)
* **Offenes Arbeits-SVG (für Inkscape):** [grundplatten-sammelbogen-464x209mm.svg](images/grundplatten-sammelbogen-464x209mm.svg)

**Druck-, Säge- & Inkscape-Tipps:**
1. **Bestellung bei der Druckerei (z. B. print24):** Rechteck-Endformat **`458 × 203 mm`** wählen (keine Freiform / keine `cutting line`). Die Druckdatei enthält bereits rundherum **3 mm Beschnitt** (`464 × 209 mm`).
2. **Zuschneiden & Nachschleifen (nur 4 gerade Schnitte):** Zwischen benachbarten Themes liegt je **`2,0 mm`** Zusatzhintergrund (= **`4,0 mm`** Fuge: `3,0 mm` Sägeblatt + je `0,5 mm` Reserve zum Nachschleifen/Polieren). Ohne äussere Bildlinien bleiben kleinste Toleranzen optisch unsichtbar und es entstehen keine weissen Blitzer.
3. **Bohrhilfen (`hilfslinien-bohrung` / `hilfslinien-alle`):** Die Bohrmarkierungen sind als eigene Inkscape-Gruppe angelegt und auf dem Sammelbogen zum direkten Körnen mitgedruckt – nach der Montage verschwinden sie unter Schraubenköpfen, Modul und LED-Fassung.

---

## 17. Warum leuchtet die grüne Status-LED im Standby nicht?

Das ist bewusst so programmiert: Im Kinderzimmer stört eine dauerhaft brennende LED beim Einschlafen. Die Status-LED bleibt deshalb im Ruhezustand (Standby) komplett **aus**. Sobald eine Taste gedrückt wird, blitzt sie kurz auf, blinkt während des Kopierens langsam und leuchtet nach erfolgreichem Export **3 Sekunden ruhig durch**, bevor sie sich automatisch wieder abschaltet.
