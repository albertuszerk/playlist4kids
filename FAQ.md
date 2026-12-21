# Häufige Fragen & Praxistipps (FAQ) – X-Playlist for Kids

[← Zurück zur Übersicht (README.md)](README.md) · [Hardware- & Lötanleitung (HARDWARE.md)](HARDWARE.md)

Hier findest du bewährte Tricks aus der Praxis, Erklärungen für Kinder und Eltern sowie Lösungen für typische Stolperfallen rund um **Soulseek (`slskd`)**, **Navidrome**, **Syncthing** und den **Raspberry Pi**.

---

## Inhaltsverzeichnis

1. [Warum liefert Soulseek bei manchen Weltstars «0 Treffer»? (Der Such-Trick)](#1-warum-liefert-soulseek-bei-manchen-weltstars-0-treffer-der-such-trick)
2. [Was sind eigentlich «Peers»? (Einfach erklärt)](#2-was-sind-eigentlich-peers-einfach-erklärt)
3. [Welche Hardware brauche ich wirklich? (Pi Zero 2 W vs. Pi 3/4)](#3-welche-hardware-brauche-ich-wirklich-pi-zero-2-w-vs-pi-34)
4. [Warum bricht das WLAN bei Downloads ab (`No route to host`)?](#4-warum-bricht-das-wlan-bei-downloads-ab-no-route-to-host)
5. [Wie funktioniert die Jahres-Zeitkapsel beim Backup?](#5-wie-funktioniert-die-jahres-zeitkapsel-beim-backup)
6. [Wie schütze ich die Musiksammlung vor versehentlichem Löschen?](#6-wie-schütze-ich-die-musiksammlung-vor-versehentlichem-löschen)
7. [Warum sind alle Pfade in der `.env` vollständig ausgeschrieben?](#7-warum-sind-alle-pfade-in-der-env-vollständig-ausgeschrieben)
8. [Wie kommen die Lieder auf die Offline-Kopfhörer?](#8-wie-kommen-die-lieder-auf-die-offline-kopfhörer)
9. [Was tun, wenn ein bestimmtes Album gar nicht auffindbar ist?](#9-was-tun-wenn-ein-bestimmtes-album-gar-nicht-auffindbar-ist)

---

## 1. Warum liefert Soulseek bei manchen Weltstars «0 Treffer»? (Der Such-Trick)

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

## 2. Was sind eigentlich «Peers»? (Einfach erklärt)

Bei Diensten wie Spotify liegt alle Musik auf riesigen zentralen Firmen-Servern. **Soulseek (`slskd`)** funktioniert anders: Es gibt keinen zentralen Musikserver, sondern ein direktes Tauschnetzwerk von Musik-Fans auf der ganzen Welt.

* **Peers** (englisch für *Gleichgesinnte*) sind schlicht die Computer anderer Musik-Fans, die gerade online sind und ihre Musiksammlung direkt teilen.
* **Kurz für Kinder erklärt:** *«Peers sind Musik-Fans weltweit, die ihre Lieder direkt miteinander teilen.»*
* **Gut zu wissen:** Da echte Menschen dahinterstecken, schwankt die Anzahl der Treffer je nach Tageszeit. Bei seltenen oder lokalen Künstlern lohnt es sich, die Suche **abends** noch einmal zu wiederholen – dann sind deutlich mehr europäische Peers online.

---

## 3. Welche Hardware brauche ich wirklich? (Pi Zero 2 W vs. Pi 3/4)

Unsere Praxistests haben gezeigt: Der komplette Stack aus **`slskd` + `Navidrome` + `Syncthing`** läuft zwar theoretisch auch auf einem **Raspberry Pi Zero 2 W (512 MB RAM)**, bewegt sich dort aber dauerhaft im Swap-Grenzbereich und reagiert bei gleichzeitigen Downloads und Syncthing-Abgleichen spürbar träge.

![Ressourcen-Check: Mindestens 1 GB RAM, 2,5-A-Netzteil und deaktivierter WLAN-Powersave](images/ressourcen-check.jpg)

**Empfehlung für den stabilen Familien-Alltag:**
* **Arbeitsspeicher:** Mindestens **1 GB RAM** (z. B. **Raspberry Pi 3B, 3B+ oder Pi 4**).
* **Stromversorgung:** Ein echtes, stabilisiertes **5 V / mind. 2,5 A Netzteil** (keine schwachen Handy-Ladegeräte – Unterspannung führt zu plötzlichen Neustarts und defekten SD-Karten).
* **Speicherkarte:** Eine zuverlässige Marken-microSD (Class 10 / A1 oder A2, 32 GB bis 128 GB).

---

## 4. Warum bricht das WLAN bei Downloads ab (`No route to host`)?

Auf aktuellen Raspberry-Pi-OS-Systemen schaltet der NetworkManager das WLAN-Modul gerne in einen Energiesparmodus. Sobald `slskd` oder `Syncthing` viele gleichzeitige Verbindungen aufbauen, «schläft» der WLAN-Chip weg – der Pi ist im Netz nicht mehr erreichbar (`No route to host`) und Downloads brechen ab.

**Die dauerhafte Lösung:** WLAN-Powersave über NetworkManager fest abschalten (`wifi.powersave = 2`). Das `setup.sh`-Skript übernimmt dies automatisch.

**Manuelle Einrichtung (WLAN-Powersave dauerhaft deaktivieren):**
```bash
printf '[connection]\nwifi.powersave = 2\n' | sudo tee /etc/NetworkManager/conf.d/99-wifi-powersave-off.conf && sudo systemctl restart NetworkManager
```

---

> **ACHTUNG – DEINSTALLATION / RÜCKBAU:** Der folgende Befehl **entfernt** die WLAN-Powersave-Konfiguration wieder und stellt das Standardverhalten von Raspberry Pi OS her:
```bash
sudo rm -f /etc/NetworkManager/conf.d/99-wifi-powersave-off.conf && sudo systemctl restart NetworkManager
```

---

## 5. Wie funktioniert die Jahres-Zeitkapsel beim Backup?

Viele Backup-Skripte erzeugen täglich Dateien mit vollem Datum und Uhrzeit (`2026-12-21_03-00_playlist.m3u`). Nach wenigen Jahren liegen tausende unübersichtliche Dateien im Ordner. Umgekehrt löschen viele Cloud-Anbieter alte Dateiversionen in ihrer Cloud-Historie bereits nach 30 bis 180 Tagen – für einen Rückblick über 10 oder 20 Jahre reicht die Cloud-Historie allein also nicht aus.

**Unsere Lösung kombiniert Cloud-Historie (kurzfristig) mit einer Jahres-Zeitkapsel (langfristig):**

![Synchronisation und Langzeit-Archiv mit Jahres-Zeitkapsel](images/sync-und-cloud-sicherung.jpg)

* **Saubere Trennung:** Musikdateien und Playlisten liegen in getrennten Ordnern (`/soulseek/namekindX/` und `/soulseek/namekindX-playlist/`).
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

## 6. Wie schütze ich die Musiksammlung vor versehentlichem Löschen?

Über den Parameter `ALLOW_CHILD_DELETE` in der jeweiligen `.env`-Datei lässt sich pro Kinder-Node steuern, wie streng die Sammlung geschützt wird:

* `ALLOW_CHILD_DELETE=false` → **Schutz aktiv (Standard für jüngere Kinder):** Versehentliches Entfernen von Songs oder Ordnern wird verhindert.
* `ALLOW_CHILD_DELETE=true` → **Freigegeben (für ältere Kinder/Jugendliche):** Das Kind darf seine eigene Musiksammlung selbst aufräumen.

Zusätzlich bleiben gelöschte Dateien im Notfall über den Admin-Pi und die Cloud-Historie wiederherstellbar.

---

## 7. Warum sind alle Pfade in der `.env` vollständig ausgeschrieben?

In der Master-Konfiguration (`.env`) verzichten wir bewusst auf verschachtelte Variablen wie `/Pfad/$PARAM1/$PARAM2/`.

**Der Grund:** Verschachtelte Parameter sind zwar kurz, aber extrem fehleranfällig (ein einzelner fehlender Schrägstrich oder ein Tippfehler legt gleich mehrere Dienste lahm) und beim späteren Nachlesen schwer zu durchschauen. Deshalb gilt im gesamten Projekt eine einfache Regel: **Ein Eintrag = ein vollständiger, direkt lesbarer Wert.** So bleibt jede `.env`-Datei auch nach Jahren auf den ersten Blick verständlich.

---

## 8. Wie kommen die Lieder auf die Offline-Kopfhörer?

Offline-Bluetooth-Kopfhörer mit eingebautem **microSD-Kartenslot** machen Musik komplett unabhängig von Smartphone, WLAN und Bildschirm:

1. Kinder-microSD-Karte per USB-Kartenleser an den Pi (oder PC) stecken.
2. Die gewünschten Ordner oder Playlisten als **MP3-Dateien** auf die Karte kopieren.
3. Karte sicher auswerfen, direkt in den Slot am Kopfhörer stecken und einschalten – fertig.

**Tipp zu Dateiformaten:** Viele einfache microSD-Kopfhörer spielen zuverlässig **MP3**, haben aber Mühe mit verlustfreien Formaten wie `FLAC` oder `M4A`. Beim Laden über `slskd` für Kinder-Kopfhörer deshalb bevorzugt direkt nach **MP3** greifen.

---

## 9. Was tun, wenn ein bestimmtes Album gar nicht auffindbar ist?

Falls ein gewünschtes Album trotz Songtitel-Such-Trick und abendlicher Suche nicht über Peers auftaucht, gibt es zwei stressfreie und abofreie Alternativen:

* **DRM-frei kaufen & herunterladen:** Plattformen wie **Bandcamp**, **Qobuz** oder **7digital** bieten Alben und einzelne Songs komplett ohne Kopierschutz als MP3 an – einmal geladen, gehören sie dauerhaft in euren lokalen Musikordner.
* **Gratis-Tipp Bibliothek:** Viele Gemeinde- und Stadtbibliotheken verleihen Musik- und Hörspiel-CDs kostenlos oder gegen eine kleine Jahresgebühr. Einmal sauber als MP3 eingelesen, landen sie direkt auf dem Pi.
