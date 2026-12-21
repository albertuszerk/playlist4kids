#!/usr/bin/env bash
# ==============================================================================
# X-Playlist for Kids – INSTALLATION & EINRICHTUNG (setup.sh)
# ==============================================================================
# Richtet einen Raspberry Pi Node anhand der flachen .env-Datei ein:
#   - Prueft .env auf flache Parameter (keine verschachtelten Variablen)
#   - Deaktiviert optional den WLAN-Energiesparmodus (wifi.powersave = 2)
#   - Installiert bei Bedarf Docker, Docker Compose und Python-Bibliotheken
#   - Erzeugt docker-compose.yml (Navidrome, Syncthing, optional slskd)
#   - Richtet das naechtliche Zeitkapsel-Backup (navidrome-backup.db + *-JJJJ.m3u) ein
#   - Richtet optional den GPIO-Dienst fuer 6-Bit-Leiste, 3-Pin-Piezo & Status-LED ein
# ==============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ENV_FILE="${SCRIPT_DIR}/.env"

echo "=============================================================================="
echo "  X-Playlist for Kids – INSTALLATION (setup.sh)"
echo "=============================================================================="

# 1. Root-Rechte pruefen
if [[ "${EUID}" -ne 0 ]]; then
  echo "[FEHLER] Bitte dieses Skript mit sudo ausfuehren: sudo bash setup.sh"
  exit 1
fi

# 2. .env pruefen und auf flache Parameter testen
if [[ ! -f "${ENV_FILE}" ]]; then
  echo "[FEHLER] Keine .env gefunden unter: ${ENV_FILE}"
  echo "         Bitte zuerst kopieren und anpassen: cp .env.example .env"
  exit 1
fi

if grep -E '^[[:space:]]*[^#[:space:]][^=]*=.*\$' "${ENV_FILE}" >/dev/null 2>&1; then
  echo "[FEHLER] In ${ENV_FILE} wurden verschachtelte Variablen (\$...) gefunden!"
  echo "         Projektregel: Alle Pfade und Werte muessen vollstaendig ausgeschrieben sein."
  exit 1
fi

set -a
# shellcheck disable=SC1090
source "${ENV_FILE}"
set +a

# Pflichtfelder pruefen
REQUIRED_VARS=(
  NODE_NAME NODE_ROLE TZ PUID PGID ALLOW_CHILD_DELETE
  ENABLE_SLSKD ENABLE_NAVIDROME ENABLE_SYNCTHING ENABLE_HARDWARE_CTRL ENABLE_WIFI_POWERSAVE_FIX
  INSTALL_DIR DOCKER_COMPOSE_FILE BACKUP_SCRIPT_FILE HARDWARE_SCRIPT_FILE
  MUSIC_DIR PLAYLIST_DIR BACKUP_DB_FILE
  NAVIDROME_DATA_DIR NAVIDROME_DB_FILE
  SLSKD_APP_DIR SLSKD_DOWNLOADS_DIR SLSKD_INCOMPLETE_DIR SYNCTHING_CONFIG_DIR
  NAVIDROME_PORT SLSKD_WEB_PORT SLSKD_LISTEN_PORT SYNCTHING_WEB_PORT
  BACKUP_CRON_SCHEDULE
  GPIO_BTN_1_MODE GPIO_BTN_2_PLAY GPIO_BTN_3_PREV GPIO_BTN_4_NEXT GPIO_BTN_5_VOLDOWN GPIO_BTN_6_VOLUP
  GPIO_PIEZO_IO PIEZO_ACTIVE_LOW GPIO_STATUS_LED
)

for var_name in "${REQUIRED_VARS[@]}"; do
  if [[ -z "${!var_name:-}" ]]; then
    echo "[FEHLER] Pflicht-Parameter fehlt oder ist leer in .env: ${var_name}"
    exit 1
  fi
done

echo "[OK] Konfiguration geladen fuer Knoten '${NODE_NAME}' (Rolle: ${NODE_ROLE})."

# 3. Systempakete und Docker sicherstellen
echo "[1/7] Pruefe benoetigte Systempakete..."
apt-get update -qq
apt-get install -y -qq ca-certificates curl python3 cron

if [[ "${ENABLE_HARDWARE_CTRL}" == "true" ]]; then
  apt-get install -y -qq python3-gpiozero python3-lgpio || apt-get install -y -qq python3-gpiozero
fi

if ! command -v docker >/dev/null 2>&1; then
  echo "[INFO] Docker wird installiert..."
  curl -fsSL https://get.docker.com | sh
  systemctl enable --now docker
fi

if ! docker compose version >/dev/null 2>&1; then
  echo "[INFO] Docker Compose Plugin wird installiert..."
  apt-get install -y -qq docker-compose-plugin
fi

# 4. WLAN-Powersave dauerhaft abschalten (wifi.powersave = 2)
if [[ "${ENABLE_WIFI_POWERSAVE_FIX}" == "true" ]]; then
  echo "[2/7] Deaktiviere WLAN-Energiesparmodus (wifi.powersave = 2)..."
  mkdir -p /etc/NetworkManager/conf.d
  cat <<'EOF' > /etc/NetworkManager/conf.d/99-wifi-powersave-off.conf
[connection]
wifi.powersave = 2
EOF
  if systemctl is-active --quiet NetworkManager; then
    systemctl restart NetworkManager
  fi
else
  echo "[2/7] WLAN-Powersave-Fix uebersprungen (ENABLE_WIFI_POWERSAVE_FIX=false)."
fi

# 5. Verzeichnisse anlegen & Rechte setzen
echo "[3/7] Lege Ordnerstruktur an..."
mkdir -p "${INSTALL_DIR}" "${MUSIC_DIR}" "${PLAYLIST_DIR}" "${NAVIDROME_DATA_DIR}" "${SYNCTHING_CONFIG_DIR}"

if [[ "${ENABLE_SLSKD}" == "true" ]]; then
  mkdir -p "${SLSKD_APP_DIR}" "${SLSKD_DOWNLOADS_DIR}" "${SLSKD_INCOMPLETE_DIR}"
  chown -R "${PUID}:${PGID}" "${SLSKD_APP_DIR}" "${SLSKD_DOWNLOADS_DIR}" "${SLSKD_INCOMPLETE_DIR}"
fi

chown -R "${PUID}:${PGID}" "${INSTALL_DIR}" "${MUSIC_DIR}" "${PLAYLIST_DIR}" "${NAVIDROME_DATA_DIR}" "${SYNCTHING_CONFIG_DIR}"

# 6. docker-compose.yml erzeugen
echo "[4/7] Erzeuge ${DOCKER_COMPOSE_FILE}..."
{
  echo "services:"

  if [[ "${ENABLE_NAVIDROME}" == "true" ]]; then
    cat <<EOF
  navidrome:
    image: deluan/navidrome:latest
    container_name: playlist4kids-navidrome
    user: "${PUID}:${PGID}"
    restart: unless-stopped
    ports:
      - "${NAVIDROME_PORT}:4533"
    environment:
      TZ: "${TZ}"
      ND_SCANSCHEDULE: "@every 10m"
      ND_LOGLEVEL: "info"
      ND_SESSIONTIMEOUT: "24h"
      ND_ENABLEDOWNLOADS: "false"
    volumes:
      - "${NAVIDROME_DATA_DIR}:/data"
      - "${MUSIC_DIR}:/music:ro"

EOF
  fi

  if [[ "${ENABLE_SYNCTHING}" == "true" ]]; then
    cat <<EOF
  syncthing:
    image: lscr.io/linuxserver/syncthing:latest
    container_name: playlist4kids-syncthing
    hostname: "${NODE_NAME}"
    restart: unless-stopped
    ports:
      - "${SYNCTHING_WEB_PORT}:8384"
      - "22000:22000/tcp"
      - "22000:22000/udp"
      - "21027:21027/udp"
    environment:
      PUID: "${PUID}"
      PGID: "${PGID}"
      TZ: "${TZ}"
    volumes:
      - "${SYNCTHING_CONFIG_DIR}:/config"
      - "${MUSIC_DIR}:/data/musik"
      - "${PLAYLIST_DIR}:/data/playlist"

EOF
  fi

  if [[ "${ENABLE_SLSKD}" == "true" ]]; then
    cat <<EOF
  slskd:
    image: slskd/slskd:latest
    container_name: playlist4kids-slskd
    user: "${PUID}:${PGID}"
    restart: unless-stopped
    ports:
      - "${SLSKD_WEB_PORT}:5030"
      - "${SLSKD_LISTEN_PORT}:50300"
    environment:
      TZ: "${TZ}"
      SLSKD_REMOTE_CONFIGURATION: "true"
      SLSKD_USERNAME: "${SLSKD_WEB_USER}"
      SLSKD_PASSWORD: "${SLSKD_WEB_PASS}"
      SLSKD_SLSK_USERNAME: "${SLSKD_SLSK_USER}"
      SLSKD_SLSK_PASSWORD: "${SLSKD_SLSK_PASS}"
    volumes:
      - "${SLSKD_APP_DIR}:/app"
      - "${SLSKD_DOWNLOADS_DIR}:/downloads"
      - "${SLSKD_INCOMPLETE_DIR}:/incomplete"
      - "${MUSIC_DIR}:/music:ro"

EOF
  fi
} > "${DOCKER_COMPOSE_FILE}"

echo "[5/7] Starte Docker-Container..."
docker compose -f "${DOCKER_COMPOSE_FILE}" up -d

# 7. Naechtliches Zeitkapsel-Backup-Skript + Cronjob anlegen
echo "[6/7] Richte Jahres-Zeitkapsel-Backup ein (${BACKUP_SCRIPT_FILE})..."
cat <<'PYEOF' > "${BACKUP_SCRIPT_FILE}"
#!/usr/bin/env python3
"""
X-Playlist for Kids – Naechtliches Backup & Jahres-Zeitkapsel-Export
1. Sichert die Navidrome-SQLite-Datenbank konsistent als feste Datei (navidrome-backup.db).
2. Exportiert jede Navidrome-Playlist als lesbare Klartext-Datei (<Name>-<JJJJ>.m3u).
   Innerhalb eines Jahres wird dieselbe Datei aktualisiert (Cloud-Historie sichert taegliche Staende).
   Am Jahreswechsel entsteht automatisch eine neue Jahresdatei; Vorjahre bleiben unveraendert erhalten.
"""

import datetime
import os
import re
import sqlite3
import sys

NAVIDROME_DB_FILE = os.environ.get("NAVIDROME_DB_FILE", "")
BACKUP_DB_FILE = os.environ.get("BACKUP_DB_FILE", "")
PLAYLIST_DIR = os.environ.get("PLAYLIST_DIR", "")
PUID = int(os.environ.get("PUID", "1000"))
PGID = int(os.environ.get("PGID", "1000"))


def sanitize_filename(name: str) -> str:
    cleaned = name.strip().replace(" ", "-")
    cleaned = re.sub(r"[^A-Za-z0-9ÄÖÜäöü\-]", "", cleaned)
    cleaned = re.sub(r"-{2,}", "-", cleaned).strip("-")
    return cleaned or "Playlist"


def safe_chown(path: str) -> None:
    try:
        os.chown(path, PUID, PGID)
    except PermissionError:
        pass


def backup_sqlite_db() -> bool:
    if not os.path.isfile(NAVIDROME_DB_FILE):
        print(f"[HINWEIS] Navidrome-Datenbank noch nicht vorhanden: {NAVIDROME_DB_FILE}")
        return False

    os.makedirs(os.path.dirname(BACKUP_DB_FILE), exist_ok=True)
    tmp_db = BACKUP_DB_FILE + ".tmp"

    src = sqlite3.connect(f"file:{NAVIDROME_DB_FILE}?mode=ro", uri=True)
    dst = sqlite3.connect(tmp_db)
    try:
        src.backup(dst)
    finally:
        dst.close()
        src.close()

    os.replace(tmp_db, BACKUP_DB_FILE)
    safe_chown(BACKUP_DB_FILE)
    print(f"[OK] Datenbank gesichert: {BACKUP_DB_FILE}")
    return True


def export_yearly_playlists() -> None:
    if not os.path.isfile(BACKUP_DB_FILE):
        return

    os.makedirs(PLAYLIST_DIR, exist_ok=True)
    year = datetime.date.today().year

    conn = sqlite3.connect(f"file:{BACKUP_DB_FILE}?mode=ro", uri=True)
    try:
        cur = conn.cursor()
        playlists = cur.execute("SELECT id, name FROM playlist ORDER BY name ASC").fetchall()

        if not playlists:
            print("[INFO] Noch keine Playlisten in Navidrome angelegt.")
            return

        for pl_id, pl_name in playlists:
            tracks = cur.execute(
                """
                SELECT mf.path, mf.artist, mf.title, mf.duration
                FROM playlist_tracks pt
                JOIN media_file mf ON mf.id = pt.media_file_id
                WHERE pt.playlist_id = ?
                ORDER BY pt.id ASC
                """,
                (pl_id,),
            ).fetchall()

            safe_name = sanitize_filename(pl_name)
            target_file = os.path.join(PLAYLIST_DIR, f"{safe_name}-{year}.m3u")
            tmp_file = target_file + ".tmp"

            with open(tmp_file, "w", encoding="utf-8", newline="\n") as fh:
                fh.write("#EXTM3U\n")
                for path, artist, title, duration in tracks:
                    dur_int = int(round(duration)) if duration else -1
                    artist_txt = artist or "Unbekannt"
                    title_txt = title or os.path.basename(path or "")
                    fh.write(f"#EXTINF:{dur_int},{artist_txt} - {title_txt}\n")
                    fh.write(f"{path}\n")

            os.replace(tmp_file, target_file)
            safe_chown(target_file)
            print(f"[OK] Zeitkapsel-Playlist aktualisiert: {target_file} ({len(tracks)} Titel)")
    finally:
        conn.close()


if __name__ == "__main__":
    if not NAVIDROME_DB_FILE or not BACKUP_DB_FILE or not PLAYLIST_DIR:
        print("[FEHLER] Umgebungsvariablen NAVIDROME_DB_FILE, BACKUP_DB_FILE oder PLAYLIST_DIR fehlen.")
        sys.exit(1)

    if backup_sqlite_db():
        export_yearly_playlists()
PYEOF

chmod 755 "${BACKUP_SCRIPT_FILE}"
chown "${PUID}:${PGID}" "${BACKUP_SCRIPT_FILE}"

cat <<EOF > /etc/cron.d/playlist4kids-backup
SHELL=/bin/bash
PATH=/usr/local/sbin:/usr/local/bin:/sbin:/bin:/usr/sbin:/usr/bin
NAVIDROME_DB_FILE=${NAVIDROME_DB_FILE}
BACKUP_DB_FILE=${BACKUP_DB_FILE}
PLAYLIST_DIR=${PLAYLIST_DIR}
PUID=${PUID}
PGID=${PGID}
${BACKUP_CRON_SCHEDULE} root /usr/bin/python3 ${BACKUP_SCRIPT_FILE} >> /var/log/playlist4kids-backup.log 2>&1
EOF
chmod 644 /etc/cron.d/playlist4kids-backup

# 8. Optional: GPIO-Hardware-Steuerung (6-Bit-Leiste, 3-Pin-Piezo, Status-LED)
if [[ "${ENABLE_HARDWARE_CTRL}" == "true" ]]; then
  echo "[7/7] Richte Hardware-Dienst fuer 6-Bit-Leiste, 3-Pin-Piezo & Status-LED ein..."
  cat <<'PYEOF' > "${HARDWARE_SCRIPT_FILE}"
#!/usr/bin/env python3
"""
X-Playlist for Kids – Hardware-Steuerung (6-Bit-Button-Leiste, 3-Pin-Piezo, Status-LED)
Pinbelegung gemaess HARDWARE.md (BCM-Nummern werden aus .env uebergeben):
  - 6-Bit-Leiste (gegen GND Pin 20, interner Pull-Up):
      K1 (MODE) = GPIO 24 (Pin 18)
      K2 (PLAY) = GPIO 25 (Pin 22)
      K3 (PREV) = GPIO 20 (Pin 38)
      K4 (NEXT) = GPIO 23 (Pin 16)
      K5 (VOL-) = GPIO 22 (Pin 15)
      K6 (VOL+) = GPIO 27 (Pin 13)
  - Aktives 3-Pin-Piezo-Modul:
      VCC = Pin 17 (3,3 V), I/O = GPIO 5 (Pin 29), GND = Pin 30
  - Gruene Status-LED (mit 330 Ohm Vorwiderstand):
      + Anode = GPIO 17 (Pin 11), - Kathode = Pin 9 (GND)
"""

import logging
import os
import signal
import sys
import threading
import time
from gpiozero import Button, DigitalOutputDevice, LED

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s [%(levelname)s] %(message)s",
)

GPIO_BTN_1_MODE = int(os.environ.get("GPIO_BTN_1_MODE", "24"))
GPIO_BTN_2_PLAY = int(os.environ.get("GPIO_BTN_2_PLAY", "25"))
GPIO_BTN_3_PREV = int(os.environ.get("GPIO_BTN_3_PREV", "20"))
GPIO_BTN_4_NEXT = int(os.environ.get("GPIO_BTN_4_NEXT", "23"))
GPIO_BTN_5_VOLDOWN = int(os.environ.get("GPIO_BTN_5_VOLDOWN", "22"))
GPIO_BTN_6_VOLUP = int(os.environ.get("GPIO_BTN_6_VOLUP", "27"))
GPIO_PIEZO_IO = int(os.environ.get("GPIO_PIEZO_IO", "5"))
PIEZO_ACTIVE_LOW = os.environ.get("PIEZO_ACTIVE_LOW", "false").lower() == "true"
GPIO_STATUS_LED = int(os.environ.get("GPIO_STATUS_LED", "17"))

DOUBLE_CLICK_WINDOW = 0.45
HOLD_SECONDS = 1.0

status_led = LED(GPIO_STATUS_LED)
piezo = DigitalOutputDevice(GPIO_PIEZO_IO, active_high=not PIEZO_ACTIVE_LOW, initial_value=False)
feedback_lock = threading.Lock()


def signal_ready() -> None:
    """System bereit: LED dauerhaft EIN + kurzer Bestaetigungston."""
    with feedback_lock:
        status_led.on()
        piezo.on()
        time.sleep(0.12)
        piezo.off()


def signal_ack() -> None:
    """Tastendruck erkannt: kurzes Aufblinken + kurzer Quittungston."""
    with feedback_lock:
        status_led.off()
        piezo.on()
        time.sleep(0.08)
        piezo.off()
        time.sleep(0.06)
        status_led.on()


def signal_warning() -> None:
    """Fehler/Warnung: schnelles Blinken + doppelter Warnton."""
    with feedback_lock:
        for _ in range(2):
            status_led.off()
            piezo.on()
            time.sleep(0.14)
            piezo.off()
            status_led.on()
            time.sleep(0.10)


def handle_action(slot: int, label: str, trigger_type: str) -> None:
    """
    Zentraler Ausloeser fuer 3-fach-Belegung:
      - single -> Playlist 1..6
      - double -> Playlist 7..12
      - hold   -> Sonderfunktion (Zufallsmix / Systemcheck)
    """
    signal_ack()
    if trigger_type == "single":
        logging.info("Taste %d (%s) Einfachklick -> Playlist %d", slot, label, slot)
    elif trigger_type == "double":
        logging.info("Taste %d (%s) Doppelklick  -> Playlist %d", slot, label, slot + 6)
    elif trigger_type == "hold":
        logging.info("Taste %d (%s) Halten (1s)  -> Sonderfunktion %d", slot, label, slot)


class MultiClickButton:
    def __init__(self, slot: int, label: str, gpio_pin: int) -> None:
        self.slot = slot
        self.label = label
        self.hold_fired = False
        self.click_count = 0
        self.timer = None
        self.lock = threading.Lock()

        self.btn = Button(gpio_pin, pull_up=True, bounce_time=0.05, hold_time=HOLD_SECONDS)
        self.btn.when_held = self._on_hold
        self.btn.when_released = self._on_release

    def _on_hold(self) -> None:
        with self.lock:
            self.hold_fired = True
            self.click_count = 0
            if self.timer:
                self.timer.cancel()
                self.timer = None
        handle_action(self.slot, self.label, "hold")

    def _on_release(self) -> None:
        with self.lock:
            if self.hold_fired:
                self.hold_fired = False
                return
            self.click_count += 1
            if self.click_count == 1:
                self.timer = threading.Timer(DOUBLE_CLICK_WINDOW, self._flush_clicks)
                self.timer.start()
            elif self.click_count >= 2:
                if self.timer:
                    self.timer.cancel()
                    self.timer = None
                self.click_count = 0
                threading.Thread(
                    target=handle_action,
                    args=(self.slot, self.label, "double"),
                    daemon=True,
                ).start()

    def _flush_clicks(self) -> None:
        with self.lock:
            count = self.click_count
            self.click_count = 0
            self.timer = None
        if count == 1:
            handle_action(self.slot, self.label, "single")


def shutdown_handler(signum, _frame) -> None:
    logging.info("Beende Hardware-Steuerung (Signal %s)...", signum)
    piezo.off()
    status_led.off()
    sys.exit(0)


def main() -> None:
    signal.signal(signal.SIGTERM, shutdown_handler)
    signal.signal(signal.SIGINT, shutdown_handler)

    buttons = [
        MultiClickButton(1, "MODE", GPIO_BTN_1_MODE),
        MultiClickButton(2, "PLAY", GPIO_BTN_2_PLAY),
        MultiClickButton(3, "PREV", GPIO_BTN_3_PREV),
        MultiClickButton(4, "NEXT", GPIO_BTN_4_NEXT),
        MultiClickButton(5, "VOL-", GPIO_BTN_5_VOLDOWN),
        MultiClickButton(6, "VOL+", GPIO_BTN_6_VOLUP),
    ]

    logging.info("X-Playlist for Kids Hardware-Dienst gestartet (%d Tasten aktiv).", len(buttons))
    signal_ready()
    signal.pause()


if __name__ == "__main__":
    try:
        main()
    except Exception as exc:
        logging.exception("Unerwarteter Fehler im Hardware-Dienst: %s", exc)
        signal_warning()
        sys.exit(1)
PYEOF

  chmod 755 "${HARDWARE_SCRIPT_FILE}"
  chown "${PUID}:${PGID}" "${HARDWARE_SCRIPT_FILE}"

  cat <<EOF > /etc/systemd/system/playlist4kids-hw.service
[Unit]
Description=X-Playlist for Kids Hardware-Steuerung (6-Bit-Leiste, Piezo, Status-LED)
After=network-online.target

[Service]
Type=simple
EnvironmentFile=${ENV_FILE}
ExecStart=/usr/bin/python3 ${HARDWARE_SCRIPT_FILE}
Restart=on-failure
RestartSec=3

[Install]
WantedBy=multi-user.target
EOF

  systemctl daemon-reload
  systemctl enable --now playlist4kids-hw.service
else
  echo "[7/7] Hardware-Dienst uebersprungen (ENABLE_HARDWARE_CTRL=false)."
fi

IP_ADDR="$(hostname -I | awk '{print $1}')"
echo ""
echo "=============================================================================="
echo "  INSTALLATION ABGESCHLOSSEN (${NODE_NAME})"
echo "=============================================================================="
if [[ "${ENABLE_NAVIDROME}" == "true" ]]; then
  echo "  Navidrome:  http://${IP_ADDR}:${NAVIDROME_PORT}"
fi
if [[ "${ENABLE_SYNCTHING}" == "true" ]]; then
  echo "  Syncthing:  http://${IP_ADDR}:${SYNCTHING_WEB_PORT}"
fi
if [[ "${ENABLE_SLSKD}" == "true" ]]; then
  echo "  slskd:      http://${IP_ADDR}:${SLSKD_WEB_PORT}"
fi
echo "  Musikordner:    ${MUSIC_DIR}"
echo "  Playlist-Ordner:${PLAYLIST_DIR}"
echo "  DB-Backup:      ${BACKUP_DB_FILE}"
if [[ "${ALLOW_CHILD_DELETE}" == "false" && "${NODE_ROLE}" == "kind" ]]; then
  echo ""
  echo "  [LOESCHSCHUTZ AKTIV] Stelle in Syncthing fuer den Musikordner den Typ"
  echo "                       auf 'Nur empfangen' (Receive Only), damit Kinder"
  echo "                       keine Songs vom Admin-Pi loeschen koennen."
fi
echo "=============================================================================="
