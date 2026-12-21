![X-Playlist for Kids Banner](images/playlist4kids-banner.jpg)

# X-Playlist for Kids – Die bildschirmfreie Kinder-Musikbox

Bildschirmfreies Multi-Pi-Musiksystem für Familien – mit **slskd**, **Navidrome**, **Syncthing**, Löschschutz, microSD-Kopfhörern und Langzeit-Backup.

---

## Warum dieses Projekt?

Kinder wollen ihre Lieblingslieder und Playlisten hören – doch im Alltag landet dafür fast immer das Eltern-Smartphone in Kinderhänden. Kurz darauf laufen Videos, Werbung und endlose Vorschläge statt einfach nur Musik.

![Bildschirmstress vs. entspanntes Hören per Knopfdruck](images/die-bildschirmfreie-kinder-musikbox.jpg)

**X-Playlist for Kids** trennt Musik konsequent vom Bildschirm:

* **Kein Smartphone im Kinderzimmer:** Bedienung per 6-Bit-Tastenleiste (mit aktivem 3-Pin-Piezo und Status-LED) sowie über Offline-Kopfhörer mit microSD-Kartenslot.
* **Kein Abo, keine Cloud, kein Algorithmus:** Alle Dateien liegen lokal im eigenen Heimnetz.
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

* **Flache Master-Konfiguration (`.env`):** Jeder Pi wird über eine einzige `.env`-Datei mit ausgeschriebenen Pfaden (ohne verschachtelte Variablen) sowie klar getrennten Skripten (`setup.sh` und `uninstall.sh`) eingerichtet und bei Bedarf sauber zurückgebaut.
* **Löschschutz pro Kind (`ALLOW_CHILD_DELETE`):** Über `true`/`false` lässt sich pro Node festlegen, ob Dateien gelöscht werden dürfen oder die Sammlung geschützt bleibt.
* **20-Jahre-Backup-Strategie:** Nächtliche Navidrome-SQLite-Snapshots (`.db`) kombiniert mit menschenlesbaren Klartext-Playlisten (`.m3u`) in getrennten Ordnern (`/soulseek/namekindX/` und `/soulseek/namekindX-playlist/`).

![Zentrale Konfiguration über .env sowie setup.sh und uninstall.sh](images/zentrale-konfiguration.jpg)

---

## Projektstruktur

```text
playlist4kids/
├── README.md          # Projektübersicht (diese Seite)
├── HARDWARE.md        # Stückliste, GPIO-Belegung & SVG-Lötschemen
├── FAQ.md             # Praxistipps (Soulseek-Filter, WLAN-Fix, Peers)
├── .env.example       # Vorlage für die flache Master-Konfiguration
├── setup.sh           # Automatische Einrichtung eines Pi-Nodes
├── uninstall.sh       # Saubere Deinstallation / Rückbau
└── images/            # Projektgrafiken & technische SVG-Schemen
