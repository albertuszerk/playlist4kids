# Entwickler- & Technik-Dokumentation – X-Playlist for Kids

[← Zurück zur Übersicht (README.md)](README.md) · [Hardware & Löten (HARDWARE.md)](HARDWARE.md) · [FAQ & Praxistipps (FAQ.md)](FAQ.md)

Diese Datei dokumentiert die internen Mechanismen, Steuerungslogiken und Architektur-Entscheidungen von **X-Playlist for Kids** – ideal für Weiterentwicklung, Fehlersuche und Anpassungen.

---

## 1. Architektur- & Parameter-Prinzipien

* **Strikt flache `.env`-Parameter:** In der `.env` dürfen keine verschachtelten Variablen (wie `${A}/${B}`) verwendet werden. Jeder Pfad und Wert steht vollständig im Klartext ab `/`. `setup.sh` bricht beim Start automatisch ab, falls ein `$` in einer Wertzuweisung oder ein relativer Pfad erkannt wird.
* **Identische Pfade auf Admin- und Kinder-Pis:** Auf allen Nodes stehen exakt dieselben drei Pfade in der `.env` (`MUSIC_DIR=/home/sysadmin/soulseek`, `PLAYLIST_DIR=/home/sysadmin/playlists`, `BACKUP_DB_FILE=/home/sysadmin/playlists/navidrome-backup.db`). `slskd`, `Navidrome` (Read-Only-Bibliothek), `Syncthing` (Multi-Pi-Abgleich) und `mp3-converter.sh` greifen alle auf denselben absoluten `MUSIC_DIR`-Pfad zu.
* **Admin-Pi 4-Ordner-Struktur (Master-Archiv):** Der Admin-Pi (`pi-admin1`) verfügt über die **4- bis 5-fache microSD-Kapazität** gegenüber den Kinder-Pis. Bei `NODE_ROLE=admin` legt `setup.sh` automatisch `${MUSIC_DIR}/admin` an und verdrahtet `/downloads/admin` als Download-Ziel, während der Upload-Share auf `/downloads` (`/home/sysadmin/soulseek`) bleibt:
  ```text
  /home/sysadmin/soulseek/          <-- MUSIC_DIR (Share & Navidrome-Basis)
  ├── admin/                        <-- automatisch von setup.sh angelegt (slskd-Downloads)
  ├── kind1/                        <-- Syncthing-Sync von pi-kind1 (/data/musik/kind1)
  ├── kind2/                        <-- Syncthing-Sync von pi-kind2 (/data/musik/kind2)
  └── kind3/                        <-- Syncthing-Sync von pi-kind3 (/data/musik/kind3)

  /home/sysadmin/playlists/         <-- PLAYLIST_DIR (Jahres-Playlisten & navidrome-backup.db)
  ```
* **Sichere Trennung bei Deinstallation:** `uninstall.sh` entfernt ausschliesslich Dienste, Container, Timer, Cronjobs, den WLAN-Fix und `/opt/playlist4kids` – `MUSIC_DIR` und `PLAYLIST_DIR` werden niemals gelöscht.

---

## 2. Bedienkonzept & microSD-Kopierlogik (`hardware-ctrl.py`)

Die 6-Bit-Button-Leiste (gemeinsame Masse an **Pin 20**) wird über `hardware-ctrl.py` (`gpiozero`, interne Pull-Up-Widerstände, 50 ms Entprellzeit) ausgewertet. Jede der 6 Tasten unterscheidet **drei Auslösearten**:

* **Einfachklick (`1×`):** Wartezeit `0,45 s` für Doppelklick-Erkennung → kopiert **Playlist `1…` bis `6…`** auf die USB-microSD.
* **Doppelklick (`2×` innerhalb `0,45 s`):** Kopiert **Playlist `7…` bis `12…`** auf die USB-microSD.
* **Langes Drücken (`1 s` halten):** Löst **Automatik- oder Mitlese-Funktionen** sowie das sichere Auswerfen aus.

| Taste (Platinenaufdruck) | Physischer Pin | BCM | Einfachklick (`1×`) | Doppelklick (`2×`) | Halten (`1 s`) |
| :--- | :---: | :---: | :--- | :--- | :--- |
| **K1 · `MODE`** | Pin 18 | `GPIO 24` | Playlist `1…` | Playlist `7…` | **`AUTO MIX`** (50 zufällige MP3s aus `MUSIC_DIR`) |
| **K2 · `PLAY`** | Pin 22 | `GPIO 25` | Playlist `2…` | Playlist `8…` | **`AUTO NEU`** (50 zuletzt hinzugefügte MP3s) |
| **K3 · `PREV`** | Pin 38 | `GPIO 20` | Playlist `3…` | Playlist `9…` | **`AUTO ♥`** (Navidrome-Favoriten / Herz am Song) |
| **K4 · `NEXT`** | Pin 16 | `GPIO 23` | Playlist `4…` | Playlist `10…` | **`"Mitlesen normal"`** (Navidrome-Playlist-Präfix) |
| **K5 · `VOL-`** | Pin 15 | `GPIO 22` | Playlist `5…` | Playlist `11…` | **`"Mitlesen langsam"`** (Navidrome-Playlist-Präfix) |
| **K6 · `VOL+`** | Pin 13 | `GPIO 27` | Playlist `6…` | Playlist `12…` | **`RAUS`** (Kopieren abbrechen & microSD sicher auswerfen) |

### Sicherheitsmechanismen beim microSD-Export

* **System-microSD-Schutz:** `find_usb_partitions()` schliesst interne `mmcblk`-Geräte sowie System-Mounts (`/`, `/boot`, `/boot/firmware`, `/home`, `/opt`, `/mnt`) kategorisch aus.
* **Strikte 1-Karten-Regel:** Stecken versehentlich **zwei oder mehr** USB-Kartenleser bzw. USB-Speicher gleichzeitig am Pi, bricht `copy_tracks_to_sd()` vor jedem Mount- oder Löschvorgang sofort mit dem Standard-Warnton ab.
* **Speicherprüfung vor dem Löschen:** Erst wenn die gewählte Playlist Titel enthält und inklusive `32 MB` Sicherheitsreserve auf die microSD passt, wird der alte Inhalt gelöscht.
* **Reihenfolge & sicheres Aushängen:** Alle Dateien erhalten das Präfix `001_`, `002_`, ... für einfache FAT32-Offline-Kopfhörer; abschliessend laufen immer `sync` und `umount`.

---

## 3. Piezo-Signaltöne & Status-LED-Zustände (Standby = AUS)

Da die Musikbox komplett ohne Bildschirm arbeitet, übernehmen das **aktive 3-Pin-Piezo-Modul** (`Pin 29` / `GPIO 5`) und die **grüne Status-LED** (`Pin 11` / `GPIO 17` über 330 Ω gegen `Pin 9` / `GND`) die komplette Benutzerführung. Für den kinderzimmertauglichen Betrieb bleibt die LED im Ruhezustand (Standby) konsequent **aus** – kein störendes Dauerlicht in der Nacht.

| Ereignis / Zustand | Status-LED (`GPIO 17`) | Piezo-Tonmuster (`GPIO 5`) | Funktion in `hardware-ctrl.py` |
| :--- | :--- | :--- | :--- |
| **Bootvorgang** | Aus *(Hardware-Pull-Down)* | Stumm | — |
| **System bereit (Standby)** | Kurzes Aufblitzen (`250 ms`), danach **Aus** | 1× kurzer Bestätigungston (`120 ms`) | `signal_ready()` |
| **Tastendruck erkannt** | Kurzes Aufblitzen (`70 ms`), danach **Aus** | 1× kurzer Quittungston (`70 ms`) | `signal_ack()` |
| **Kopiervorgang aktiv** | Langsames Blinken (`400 ms`) | Stumm | `start_busy_blink()` |
| **Export fertig / Karte bereit** | **3 s Dauerleuchten**, danach **Aus** | 2× kurzer heller Bestätigungston (`90 ms`) | `signal_success()` |
| **Abbruch / Ausgeworfen (`RAUS`)** | Kurzes Aufblitzen (`250 ms`), danach **Aus** | 1× längerer Ton (`250 ms`) | `signal_eject()` |
| **Fehler / Warnung** | 2× schnelles Blinken, danach **Aus** | 2× deutlicher Warnton (`180 ms`) | `signal_warning()` |
| **Dienst beendet** | Aus | Aus | `shutdown_handler()` |

*Hinweis zu `PIEZO_ACTIVE_LOW`:* Manche 3-Pin-Piezo-Module sind Low-aktiv (sie piepen, sobald `I/O` auf `LOW` gezogen wird). Falls der Summer nach dem Start dauerhaft piept, in `.env` einfach `PIEZO_ACTIVE_LOW=true` setzen und `sudo systemctl restart playlist4kids-hw.service` ausführen.

---

## 4. Automatischer MP3-Konverter (`mp3-converter.sh`)

Damit Offline-Kopfhörer mit microSD-Slot jeden Song abspielen können, läuft auf jedem Node der Systemd-Timer **`playlist4kids-mp3-converter.timer`** (alle **5 Minuten**, 2 Minuten nach Bootstart):

1. **Parallelschutz (`flock`):** Verhindert über `/tmp/playlist4kids-mp3-converter.lock`, dass zwei Durchläufe gleichzeitig starten.
2. **Schutz vor unvollständigen Dateien:** `find` sucht ausschliesslich Dateien mit `-mmin +2` (mindestens 2 Minuten unverändert) und ignoriert `.syncthing.*`, `*.tmp`, `*.part` und `.converting-*`.
3. **Unterstützte Quellformate:** `.flac`, `.m4a`, `.ogg`, `.wav`, `.opus`, `.wma`, `.aac` (Gross-/Kleinschreibung egal).
4. **Konvertierung (`ffmpeg`):** Wandelt mit niedriger CPU- und I/O-Priorität (`Nice=15`, `IOSchedulingClass=idle`) nach **320 kbps MP3** (`libmp3lame`, ID3v2.3 inkl. Metadaten) in eine versteckte Zieldatei `.converting-<name>.mp3`.
5. **Atomarer Tausch:** Erst bei Rückgabecode `0` wird `.converting-<name>.mp3` auf `<name>.mp3` verschoben, mit `PUID:PGID` versehen und erst dann die Originaldatei gelöscht. Bei einem Fehler bleibt das Original vollständig erhalten.

---

## 5. Jahres-Zeitkapsel & Datenbank-Backup (`backup-zeitkapsel.py`)

Der Cronjob `/etc/cron.d/playlist4kids-backup` (Standard: täglich `03:15 Uhr`) führt zwei Schritte aus:

1. **Konsistenter SQLite-Snapshot:** Kopiert `NAVIDROME_DB_FILE` im laufenden Betrieb über die offizielle Python-`sqlite3.Connection.backup()`-API (kein Korruptionsrisiko bei offenen Schreibzugriffen) atomar nach `BACKUP_DB_FILE` (`navidrome-backup.db`).
2. **Jahres-Zeitkapsel-Export (`<Playlistname>-<JJJJ>.m3u`):** Liest alle Playlisten direkt aus dem frischen Snapshot aus und schreibt für jede Playlist eine normierte `#EXTM3U`-Datei mit der vierstelligen Jahreszahl (`My-Fav-List-2026.m3u`).
   * Innerhalb des laufenden Jahres wird dieselbe Jahresdatei atomar aktualisiert (tägliche Änderungen sichert die Cloud-Historie).
   * Ab dem 1. Januar des Folgejahres entsteht automatisch `My-Fav-List-2027.m3u`; das Vorjahr bleibt dauerhaft unangetastet.

---

## 6. Interner Aufbau des `slskd.yml`-MODs

`setup.sh` generiert `/opt/playlist4kids/slskd-app/slskd.yml` direkt aus den Werten der `.env`:

* **Rollenabhängiges Download-Ziel:**
  * `NODE_ROLE=kind` → `downloads: /downloads` (direkt in `MUSIC_DIR`).
  * `NODE_ROLE=admin` → `downloads: /downloads/admin` (direkt in `${MUSIC_DIR}/admin`, sauber getrennt neben `kind1`–`kind3`).
* **Upload-Share (`[Musik]/downloads`):** Zeigt auf beiden Rollen auf das gemountete Hauptverzeichnis `/downloads` (`MUSIC_DIR`). Auf dem Admin-Pi werden damit automatisch alle vier Ordner (`admin`, `kind1`, `kind2`, `kind3`) indexiert – selbst bei Ausfall aller Kinder-Pis bleiben sämtliche MP3s im Soulseek-Netzwerk verfügbar.
* **Regex-Filter:** Schliesst `\.tmp$`, `\.part$`, `\.stfolder`, `\.stignore`, `\.syncthing\.`, `\.m3u$`, `\.db$` und `\.converting-` zuverlässig vom Upload-Index aus.
* **Ressourcen-Schutz:** Begrenzt Upload-Slots (`3`), Upload-Bandbreite (`200 KiB/s`), tägliches Upload-Volumen (`2.000 MB`) und Download-Slots (`5`).
* **P2P-Port:** Bindet exakt `SLSKD_LISTEN_PORT` (TCP & UDP 1:1 durchgereicht), damit mehrere Pis im selben Haushalt über merksichere, eindeutige Ports (`Kind 1–3: 50301–50303`; `Admin: 50309` bzw. im eigenen Haushalt `50301`) sauber erreichbar bleiben.

---

## 7. Nützliche Diagnose- & Log-Befehle auf dem Raspberry Pi

| Bereich | Befehl zum Prüfen |
| :--- | :--- |
| **Laufende Docker-Container** | `docker ps` |
| **Logs eines Containers** | `docker logs --tail 50 playlist4kids-slskd` *(oder `-navidrome` / `-syncthing`)* |
| **Hardware-Dienst (Tasten/LED/Piezo)** | `sudo systemctl status playlist4kids-hw.service` |
| **Live-Log der Tastendrücke** | `sudo journalctl -u playlist4kids-hw.service -f` |
| **MP3-Konverter Timer & Log** | `sudo systemctl status playlist4kids-mp3-converter.timer && sudo journalctl -u playlist4kids-mp3-converter.service -n 30` |
| **Backup-Log (Zeitkapsel)** | `cat /var/log/playlist4kids-backup.log` |
| **Backup manuell testen** | `set -a; source ~/playlist4kids/.env; set +a; sudo -E python3 /opt/playlist4kids/backup-zeitkapsel.py` |
| **WLAN-Powersave-Status** | `cat /etc/NetworkManager/conf.d/99-wifi-powersave-off.conf` |
