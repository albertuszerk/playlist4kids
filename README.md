![X-Playlist for Kids Banner](images/banner.jpg)

# X-Playlist for Kids – Die bildschirmfreie Kinder-Musikbox

Bildschirmfreies Multi-Pi-Musiksystem für Familien – mit **slskd**, **Navidrome**, **Syncthing**, Löschschutz, microSD-Kopfhörern und Langzeit-Backup.

---

## Warum dieses Projekt?

Kinder wollen ihre Lieblingslieder und Playlisten hören – doch im Alltag landet dafür fast immer das Eltern-Smartphone in Kinderhänden. Kurz darauf laufen Videos, Werbung und endlose Vorschläge statt einfach nur Musik.

![Bildschirmstress vs. entspanntes Hören per Knopfdruck](images/01-screenzeit-vergleich.jpg)

**X-Playlist for Kids** trennt Musik konsequent vom Bildschirm:

* **Kein Smartphone im Kinderzimmer:** Bedienung per 6-Bit-Tastenleiste (mit Piezo-Rückmeldung und Status-LED) sowie über Offline-Kopfhörer mit microSD-Kartenslot.
* **Kein Abo, keine Cloud, kein Algorithmus:** Alle Dateien liegen lokal im eigenen Heimnetz.
* **Entlastung für Eltern:** Das Eltern-Handy bleibt liegen – die Kinder steuern ihre Playlisten selbstständig.

![Eltern-Handy bleibt liegen, Kinder bedienen ihre Musik selbst](images/02-familienharmonie.jpg)

---

## Systemarchitektur (Multi-Pi-Verbund)

Das System besteht aus einem zentralen **Admin-Pi** und bis zu drei unabhängigen **Kinder-Pis**, die ihre Musikordner lokal über **Syncthing** abgleichen:

| Knoten | Rolle | Aufgaben |
| :--- | :--- | :--- |
| **`pi-admin1`** | Verwaltung & Zentrale | Musiksuche über `slskd` (Soulseek), zentrale Übersicht, Backup-Master |
| **`pi-kind1`** | Kinder-Node 1 | Eigenes Navidrome, eigene Ordner, 6-Tasten-Steuerung, microSD-Export |
| **`pi-kind2`** | Kinder-Node 2 | Eigenes Navidrome, eigene Ordner, 6-Tasten-Steuerung, microSD-Export |
| **`pi-kind3`** | Kinder-Node 3 | Eigenes Navidrome, eigene Ordner, 6-Tasten-Steuerung, microSD-Export |

![Die vier Raspberry Pis im automatischen Syncthing-Verbund](images/03-systemarchitektur.jpg)

---

## So funktioniert der Workflow

### 1. Musik finden mit `slskd` (Soulseek)

Neue Wunschmusik wird zentral über die Weboberfläche von `slskd` im Peer-to-Peer-Netzwerk gesucht und direkt im passenden Kinderordner abgelegt.

![Musikbeschaffung über Soulseek und slskd](images/04-soulseek-workflow.jpg)

### 2. Playlisten verwalten mit Navidrome

**Navidrome** indiziert die lokale Musiksammlung automatisch. Die Playlisten lassen sich sauber pro Kind pflegen, auf die 6 Tasten legen und direkt für Offline-Kopfhörer mit microSD-Slot bereitstellen.

![Navidrome-Bibliothek und 6-Tasten-Playlist-Steuerung](images/05-navidrome-playlists.jpg)

### 3. Hardware & Löten

Jeder Kinder-Node läuft auf einem **Raspberry Pi (mind. 1 GB RAM, empfohlen Pi 3B / 3B+ / 4)** mit stabilem **5 V / 2,5 A Netzteil**, einer **6-Bit-Button-Leiste (7 Kabel)**, einem **aktiven 3-Pin-Piezo-Modul** und einer **grünen Status-LED (mit 330 Ω Vorwiderstand)**.

![Hardware-Aufbau in der Werkstatt](images/06-hardware-aufbau.jpg)

> Alle exakten Lötschemen (SVG), die vollständige GPIO-Pinbelegung und die Stückliste findest du in der **[Hardware- & Lötanleitung (HARDWARE.md)](HARDWARE.md)**.

---

## Kindersicherheit & Langzeit-Archiv

### Löschschutz pro Kind (`ALLOW_CHILD_DELETE`)

Über einen klaren Schalter in der jeweiligen `.env`-Datei lässt sich pro Pi festlegen, ob Dateien gelöscht werden dürfen (`true`) oder die Musiksammlung vor versehentlichem Wegklicken geschützt bleibt (`false`).

![Löschschutz verhindert versehentliches Entfernen von Liedern](images/07-loeschschutz.jpg)

### 20-Jahre-Backup-Strategie

Damit liebevoll zusammengestellte Kinder-Playlisten auch in 20 Jahren noch ohne spezielle Software lesbar sind, kombiniert das System zwei Sicherungswege in getrennten Ordnern (`/soulseek/namekindX/` und `/soulseek/namekindX-playlist/`):

1. **Nächtlicher Datenbank-Snapshot:** Automatische Sicherung der Navidrome-SQLite-Datenbank (`.db`).
2. **Klartext-Export als `.m3u`:** Jede Playlist wird zusätzlich als zeitlose, menschenlesbare Textdatei gesichert.

![Sichere Aufbewahrung von Musikdateien und .m3u-Playlisten](images/08-backup-konzept.jpg)

---

## Projektstruktur & Konfiguration

Das Deployment erfolgt pro Raspberry Pi über eine einzige, flache Master-Konfiguration (`.env`) ohne verschachtelte Parameter sowie klar getrennte Skripte für Einrichtung und Rückbau:

```text
playlist4kids/
├── README.md          # Projektübersicht (diese Seite)
├── HARDWARE.md        # Stückliste, GPIO-Belegung & SVG-Lötschemen
├── FAQ.md             # Praxistipps (Soulseek-Filter, WLAN-Fix, Peers)
├── .env.example       # Vorlage für die flache Master-Konfiguration
├── setup.sh           # Automatische Einrichtung eines Pi-Nodes
├── uninstall.sh       # Saubere Deinstallation / Rückbau
└── images/            # Projektgrafiken & technische SVG-Schemen
