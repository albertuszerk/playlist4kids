#!/usr/bin/env bash
# ==============================================================================
# X-Playlist for Kids – INSTALLATION & EINRICHTUNG (setup.sh)
# ==============================================================================
# Richtet einen Raspberry Pi Node anhand der flachen .env-Datei ein:
#   - Prueft .env auf Vollstaendigkeit und flache Parameter
#   - Installiert Docker, Docker Compose, Python, Cron & optional ffmpeg / gpiozero
#   - Deaktiviert optional den WLAN-Energiesparmodus (wifi.powersave = 2)
#   - Erzeugt die optimierte slskd.yml (Limits, Upload-Share & Regex-Filter)
#     * NODE_ROLE=kind:  Downloads -> /downloads,        Share -> /downloads
#     * NODE_ROLE=admin: Downloads -> /downloads/admin,  Share -> /downloads (alle 4 Ordner)
#   - Erzeugt docker-compose.yml (Navidrome, Syncthing, slskd) und startet sie
#   - Richtet das naechtliche Zeitkapsel-Backup (navidrome-backup.db + *-JJJJ.m3u) ein
#   - Richtet den automatischen MP3-Konverter (Systemd-Timer alle 5 Min.) ein
#   - Richtet den GPIO-Dienst inkl. microSD-Kopierlogik (6-Bit-Leiste, Piezo, LED) ein
#     * Status-LED im Standby AUS; 3s Dauerleuchten bei Erfolg, danach AUS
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
  echo "         Bitte alle Pfade und Werte vollstaendig im Klartext ausschreiben."
  exit 1
fi

set -a
# shellcheck disable=SC1090
source "${ENV_FILE}"
set +a

# Pflichtfelder pruefen
REQUIRED_VARS=(
  NODE_NAME NODE_ROLE ALLOW_CHILD_DELETE
  ENABLE_SLSKD ENABLE_NAVIDROME ENABLE_SYNCTHING ENABLE_MP3_CONVERTER
  ENABLE_HARDWARE_CTRL ENABLE_WIFI_POWERSAVE_FIX
  SLSKD_WEB_USER SLSKD_WEB_PASS SLSKD_SLSK_USER SLSKD_SLSK_PASS SLSKD_LISTEN_PORT
  MUSIC_DIR PLAYLIST_DIR BACKUP_DB_FILE
  SLSKD_UPLOAD_SLOTS SLSKD_UPLOAD_SPEED_LIMIT_KIB SLSKD_DAILY_UPLOAD_LIMIT_MB SLSKD_DOWNLOAD_SLOTS
  TZ PUID PGID BACKUP_CRON_SCHEDULE
  INSTALL_DIR DOCKER_COMPOSE_FILE SLSKD_CONFIG_FILE BACKUP_SCRIPT_FILE
  MP3_CONVERTER_SCRIPT_FILE HARDWARE_SCRIPT_FILE
  NAVIDROME_DATA_DIR NAVIDROME_DB_FILE
  SLSKD_APP_DIR SLSKD_INCOMPLETE_DIR SYNCTHING_CONFIG_DIR
  NAVIDROME_PORT SLSKD_WEB_PORT SYNCTHING_WEB_PORT
  GPIO_BTN_1_MODE GPIO_BTN_2_PLAY GPIO_BTN_3_PREV GPIO_BTN_4_NEXT GPIO_BTN_5_VOLDOWN GPIO_BTN_6_VOLUP
  GPIO_PIEZO_IO PIEZO_ACTIVE_LOW GPIO_STATUS_LED
)

for var_name in "${REQUIRED_VARS[@]}"; do
  if [[ -z "${!var_name:-}" ]]; then
    echo "[FEHLER] Pflicht-Parameter fehlt oder ist leer in .env: ${var_name}"
    exit 1
  fi
done

if [[ "${NODE_ROLE}" != "admin" && "${NODE_ROLE}" != "kind" ]]; then
  echo "[FEHLER] Ungueltiger Wert fuer NODE_ROLE: '${NODE_ROLE}' (erlaubt: admin | kind)"
  exit 1
fi

# Sicherstellen, dass Musik- und Playlist-Pfade absolut sind (beginnen mit "/")
for path_var in MUSIC_DIR PLAYLIST_DIR BACKUP_DB_FILE INSTALL_DIR; do
  if [[ "${!path_var}" != /* ]]; then
    echo "[FEHLER] ${path_var} muss ein vollstaendiger absoluter Pfad ab '/' sein: ${!path_var}"
    exit 1
  fi
done

echo "[OK] Konfiguration geladen fuer Knoten '${NODE_NAME}' (Rolle: ${NODE_ROLE})."

# 3. Systempakete und Docker sicherstellen
echo "[1/8] Pruefe benoetigte Systempakete..."
apt-get update -qq
apt-get install -y -qq ca-certificates curl python3 cron util-linux

if [[ "${ENABLE_MP3_CONVERTER}" == "true" ]]; then
  apt-get install -y -qq ffmpeg
fi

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
  echo "[2/8] Deaktiviere WLAN-Energiesparmodus (wifi.powersave = 2)..."
  mkdir -p /etc/NetworkManager/conf.d
  cat <<'EOF' > /etc/NetworkManager/conf.d/99-wifi-powersave-off.conf
[connection]
wifi.powersave = 2
EOF
  if systemctl is-active --quiet NetworkManager; then
    systemctl restart NetworkManager
  fi
else
  echo "[2/8] WLAN-Powersave-Fix uebersprungen (ENABLE_WIFI_POWERSAVE_FIX=false)."
fi

# 5. Verzeichnisse anlegen & Rechte setzen
echo "[3/8] Lege Ordnerstruktur an..."
mkdir -p "${INSTALL_DIR}" "${MUSIC_DIR}" "${PLAYLIST_DIR}" "${NAVIDROME_DATA_DIR}" "${SYNCTHING_CONFIG_DIR}"

if [[ "${NODE_ROLE}" == "admin" ]]; then
  mkdir -p "${MUSIC_DIR}/admin"
fi

if [[ "${ENABLE_SLSKD}" == "true" ]]; then
  mkdir -p "${SLSKD_APP_DIR}" "${SLSKD_INCOMPLETE_DIR}"
  chown -R "${PUID}:${PGID}" "${SLSKD_APP_DIR}" "${SLSKD_INCOMPLETE_DIR}"
fi

chown -R "${PUID}:${PGID}" "${INSTALL_DIR}" "${MUSIC_DIR}" "${PLAYLIST_DIR}" "${NAVIDROME_DATA_DIR}" "${SYNCTHING_CONFIG_DIR}"

# 6. slskd.yml-MOD erzeugen (Traffic-/Slot-Limits, Upload-Share & Regex-Filter)
if [[ "${ENABLE_SLSKD}" == "true" ]]; then
  echo "[4/8] Erzeuge optimierte slskd.yml (${SLSKD_CONFIG_FILE})..."
  mkdir -p "$(dirname "${SLSKD_CONFIG_FILE}")"

  if [[ "${NODE_ROLE}" == "admin" ]]; then
    SLSKD_INTERNAL_DOWNLOADS="/downloads/admin"
  else
    SLSKD_INTERNAL_DOWNLOADS="/downloads"
  fi

  cat <<EOF > "${SLSKD_CONFIG_FILE}"
# X-Playlist for Kids – Optimierte slskd-Konfiguration (automatisch erzeugt)
directories:
  incomplete: /incomplete
  downloads: ${SLSKD_INTERNAL_DOWNLOADS}

shares:
  directories:
    - '[Musik]/downloads'
  filters:
    - '\\.tmp\$'
    - '\\.part\$'
    - '\\.stfolder'
    - '\\.stignore'
    - '\\.syncthing\\.'
    - '\\.m3u\$'
    - '\\.db\$'
    - '\\.converting-'

global:
  upload:
    slots: ${SLSKD_UPLOAD_SLOTS}
    speed_limit: ${SLSKD_UPLOAD_SPEED_LIMIT_KIB}
  download:
    slots: ${SLSKD_DOWNLOAD_SLOTS}

limits:
  daily:
    megabytes: ${SLSKD_DAILY_UPLOAD_LIMIT_MB}

soulseek:
  listen_port: ${SLSKD_LISTEN_PORT}
EOF
  chown "${PUID}:${PGID}" "${SLSKD_CONFIG_FILE}"
else
  echo "[4/8] slskd.yml uebersprungen (ENABLE_SLSKD=false)."
fi

# 7. docker-compose.yml erzeugen & starten
echo "[5/8] Erzeuge ${DOCKER_COMPOSE_FILE} und starte Container..."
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
      - "${SLSKD_LISTEN_PORT}:${SLSKD_LISTEN_PORT}/tcp"
      - "${SLSKD_LISTEN_PORT}:${SLSKD_LISTEN_PORT}/udp"
    environment:
      TZ: "${TZ}"
      SLSKD_REMOTE_CONFIGURATION: "true"
      SLSKD_USERNAME: "${SLSKD_WEB_USER}"
      SLSKD_PASSWORD: "${SLSKD_WEB_PASS}"
      SLSKD_SLSK_USERNAME: "${SLSKD_SLSK_USER}"
      SLSKD_SLSK_PASSWORD: "${SLSKD_SLSK_PASS}"
    volumes:
      - "${SLSKD_APP_DIR}:/app"
      - "${MUSIC_DIR}:/downloads"
      - "${SLSKD_INCOMPLETE_DIR}:/incomplete"

EOF
  fi
} > "${DOCKER_COMPOSE_FILE}"

docker compose -f "${DOCKER_COMPOSE_FILE}" up -d

# 8. Naechtliches Zeitkapsel-Backup-Skript + Cronjob anlegen
echo "[6/8] Richte Jahres-Zeitkapsel-Backup ein (${BACKUP_SCRIPT_FILE})..."
cat <<'PYEOF' > "${BACKUP_SCRIPT_FILE}"
#!/usr/bin/env python3
"""
X-Playlist for Kids – Naechtliches Backup & Jahres-Zeitkapsel-Export
1. Sichert die Navidrome-SQLite-Datenbank konsistent als feste Datei (navidrome-backup.db).
2. Exportiert jede Navidrome-Playlist als lesbare Klartext-Datei (<Name>-<JJJJ>.m3u).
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

# 9. Automatischer MP3-Konverter (alle 5 Minuten via Systemd-Timer)
if [[ "${ENABLE_MP3_CONVERTER}" == "true" ]]; then
  echo "[7/8] Richte automatischen MP3-Konverter ein (${MP3_CONVERTER_SCRIPT_FILE})..."
  cat <<'SHEOF' > "${MP3_CONVERTER_SCRIPT_FILE}"
#!/usr/bin/env bash
# ==============================================================================
# X-Playlist for Kids – Automatischer MP3-Konverter (320 kbps)
# Wandelt Nicht-MP3-Dateien (FLAC, M4A, OGG, WAV, OPUS, WMA, AAC) in MP3 um
# und loescht das Original erst nach erfolgreicher Konvertierung.
# ==============================================================================

set -euo pipefail

MUSIC_DIR="${MUSIC_DIR:?MUSIC_DIR nicht gesetzt}"
PUID="${PUID:-1000}"
PGID="${PGID:-1000}"
LOCK_FILE="/tmp/playlist4kids-mp3-converter.lock"

exec 9>"${LOCK_FILE}"
if ! flock -n 9; then
  exit 0
fi

if [[ ! -d "${MUSIC_DIR}" ]]; then
  exit 0
fi

# Nur Dateien aelter als 2 Minuten verarbeiten (schuetzt aktive Downloads & Syncthing)
find "${MUSIC_DIR}" -type f -mmin +2 \
  ! -name '.syncthing.*' \
  ! -name '*.tmp' \
  ! -name '*.part' \
  ! -name '.converting-*' \
  \( -iname '*.flac' -o -iname '*.m4a' -o -iname '*.ogg' -o -iname '*.wav' -o -iname '*.opus' -o -iname '*.wma' -o -iname '*.aac' \) \
  -print0 | while IFS= read -r -d '' src_file; do

  dir_name="$(dirname "${src_file}")"
  base_name="$(basename "${src_file}")"
  stem="${base_name%.*}"
  target_mp3="${dir_name}/${stem}.mp3"
  tmp_mp3="${dir_name}/.converting-${stem}.mp3"

  echo "[MP3-CONVERTER] Konvertiere: ${src_file}"
  if ffmpeg -nostdin -loglevel error -y -i "${src_file}" -vn -c:a libmp3lame -b:a 320k -map_metadata 0 -id3v2_version 3 "${tmp_mp3}"; then
    mv -f "${tmp_mp3}" "${target_mp3}"
    chown "${PUID}:${PGID}" "${target_mp3}" || true
    rm -f "${src_file}"
    echo "[MP3-CONVERTER] OK -> ${target_mp3} (Original entfernt)"
  else
    rm -f "${tmp_mp3}"
    echo "[MP3-CONVERTER] FEHLER bei ${src_file} – Original bleibt erhalten." >&2
  fi
done
SHEOF

  chmod 755 "${MP3_CONVERTER_SCRIPT_FILE}"
  chown "${PUID}:${PGID}" "${MP3_CONVERTER_SCRIPT_FILE}"

  cat <<EOF > /etc/systemd/system/playlist4kids-mp3-converter.service
[Unit]
Description=X-Playlist for Kids Automatischer MP3-Konverter (ffmpeg 320 kbps)
After=local-fs.target

[Service]
Type=oneshot
EnvironmentFile=${ENV_FILE}
ExecStart=${MP3_CONVERTER_SCRIPT_FILE}
Nice=15
IOSchedulingClass=idle
EOF

  cat <<'EOF' > /etc/systemd/system/playlist4kids-mp3-converter.timer
[Unit]
Description=X-Playlist for Kids MP3-Konverter Timer (alle 5 Minuten)

[Timer]
OnBootSec=2min
OnUnitActiveSec=5min
Unit=playlist4kids-mp3-converter.service

[Install]
WantedBy=timers.target
EOF

  systemctl daemon-reload
  systemctl enable --now playlist4kids-mp3-converter.timer
else
  echo "[7/8] MP3-Konverter uebersprungen (ENABLE_MP3_CONVERTER=false)."
fi

# 10. Optional: GPIO-Hardware-Steuerung inkl. microSD-Kopierlogik
if [[ "${ENABLE_HARDWARE_CTRL}" == "true" ]]; then
  echo "[8/8] Richte Hardware-Dienst inkl. microSD-Kopierlogik ein..."
  cat <<'PYEOF' > "${HARDWARE_SCRIPT_FILE}"
#!/usr/bin/env python3
"""
X-Playlist for Kids – Hardware-Steuerung & microSD-Kopierlogik
Bedienung ueber 6-Bit-Button-Leiste (Einfachklick, Doppelklick, 1s Halten),
aktives 3-Pin-Piezo-Modul und gruene Status-LED (Standby = AUS).
"""

import json
import logging
import os
import random
import re
import shutil
import signal
import sqlite3
import subprocess
import sys
import threading
import time
from gpiozero import Button, DigitalOutputDevice, LED

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s [%(levelname)s] %(message)s",
)

MUSIC_DIR = os.environ.get("MUSIC_DIR", "/home/sysadmin/soulseek")
NAVIDROME_DB_FILE = os.environ.get("NAVIDROME_DB_FILE", "/opt/playlist4kids/navidrome-data/navidrome.db")

GPIO_BTN_1_MODE = int(os.environ.get("GPIO_BTN_1_MODE", "24"))
GPIO_BTN_2_PLAY = int(os.environ.get("GPIO_BTN_2_PLAY", "25"))
GPIO_BTN_3_PREV = int(os.environ.get("GPIO_BTN_3_PREV", "20"))
GPIO_BTN_4_NEXT = int(os.environ.get("GPIO_BTN_4_NEXT", "23"))
GPIO_BTN_5_VOLDOWN = int(os.environ.get("GPIO_BTN_5_VOLDOWN", "22"))
GPIO_BTN_6_VOLUP = int(os.environ.get("GPIO_BTN_6_VOLUP", "27"))
GPIO_PIEZO_IO = int(os.environ.get("GPIO_PIEZO_IO", "5"))
PIEZO_ACTIVE_LOW = os.environ.get("PIEZO_ACTIVE_LOW", "false").lower() == "true"
GPIO_STATUS_LED = int(os.environ.get("GPIO_STATUS_LED", "17"))

MOUNT_POINT = "/mnt/playlist4kids-sd"
PROTECTED_MOUNTS = {"/", "/boot", "/boot/firmware", "/home", "/opt", "/mnt"}
DOUBLE_CLICK_WINDOW = 0.45
HOLD_SECONDS = 1.0
MAX_RANDOM_TRACKS = 50
SPACE_RESERVE_BYTES = 32 * 1024 * 1024  # 32 MB Sicherheitsreserve auf microSD

status_led = LED(GPIO_STATUS_LED)
piezo = DigitalOutputDevice(GPIO_PIEZO_IO, active_high=not PIEZO_ACTIVE_LOW, initial_value=False)

feedback_lock = threading.Lock()
copy_lock = threading.Lock()
copy_in_progress = False
abort_event = threading.Event()
blink_stop_event = threading.Event()
blink_thread = None


# ------------------------------------------------------------------------------
# Akustisches & optisches Feedback (Piezo + gruene Status-LED, Standby = AUS)
# ------------------------------------------------------------------------------
def start_busy_blink() -> None:
    global blink_thread
    blink_stop_event.clear()

    def _blink_loop() -> None:
        while not blink_stop_event.is_set():
            status_led.toggle()
            blink_stop_event.wait(0.4)

    blink_thread = threading.Thread(target=_blink_loop, daemon=True)
    blink_thread.start()


def stop_busy_blink() -> None:
    global blink_thread
    blink_stop_event.set()
    if blink_thread and blink_thread.is_alive():
        blink_thread.join(timeout=1.0)
    blink_thread = None
    status_led.off()


def signal_ready() -> None:
    with feedback_lock:
        status_led.on()
        piezo.on()
        time.sleep(0.12)
        piezo.off()
        time.sleep(0.13)
        status_led.off()


def signal_ack() -> None:
    with feedback_lock:
        status_led.on()
        piezo.on()
        time.sleep(0.07)
        piezo.off()
        status_led.off()


def signal_success() -> None:
    with feedback_lock:
        status_led.on()
        for _ in range(2):
            piezo.on()
            time.sleep(0.09)
            piezo.off()
            time.sleep(0.08)
        time.sleep(2.84)  # zusammen ca. 3 s Dauerleuchten nach Fertigstellung
        status_led.off()


def signal_eject() -> None:
    with feedback_lock:
        status_led.on()
        piezo.on()
        time.sleep(0.25)
        piezo.off()
        status_led.off()


def signal_warning() -> None:
    with feedback_lock:
        for _ in range(2):
            status_led.on()
            piezo.on()
            time.sleep(0.18)
            piezo.off()
            status_led.off()
            time.sleep(0.12)


# ------------------------------------------------------------------------------
# Hilfsfunktionen: Pfade, Navidrome-SQLite & USB-microSD-Erkennung
# ------------------------------------------------------------------------------
def resolve_host_path(db_path: str) -> str:
    p = (db_path or "").strip()
    if p.startswith("/music/"):
        p = p[len("/music/"):]
    elif p.startswith("/"):
        if os.path.isfile(p):
            return p
        p = p.lstrip("/")
    return os.path.join(MUSIC_DIR, p)


def sanitize_track_name(name: str) -> str:
    cleaned = re.sub(r'[<>:"/\\|?*\x00-\x1f]', "_", name)
    cleaned = re.sub(r"\s+", " ", cleaned).strip(" .")
    return cleaned[:100] or "track"


def load_tracks_for_playlist_id(cur, pl_id: str):
    rows = cur.execute(
        """
        SELECT mf.path
        FROM playlist_tracks pt
        JOIN media_file mf ON mf.id = pt.media_file_id
        WHERE pt.playlist_id = ?
        ORDER BY pt.id ASC
        """,
        (pl_id,),
    ).fetchall()

    files = []
    for (rel_path,) in rows:
        full_path = resolve_host_path(rel_path)
        if os.path.isfile(full_path):
            files.append(full_path)
    return files


def get_playlist_tracks_by_slot(slot_num: int):
    """Laedt Titel fuer Playlist-Slot 1..12 aus Navidrome (Nummernpraefix oder alphabetisch)."""
    if not os.path.isfile(NAVIDROME_DB_FILE):
        logging.warning("Navidrome-DB nicht gefunden: %s", NAVIDROME_DB_FILE)
        return None, []

    conn = sqlite3.connect(f"file:{NAVIDROME_DB_FILE}?mode=ro", uri=True)
    try:
        cur = conn.cursor()
        playlists = cur.execute("SELECT id, name FROM playlist ORDER BY name ASC").fetchall()
        if not playlists:
            return None, []

        chosen = None
        prefix_pattern = re.compile(rf"^0*{slot_num}(?:\b|[\s._\-])")
        for pl_id, pl_name in playlists:
            if prefix_pattern.match(pl_name.strip()):
                chosen = (pl_id, pl_name)
                break

        if chosen is None:
            if 1 <= slot_num <= len(playlists):
                chosen = playlists[slot_num - 1]
            else:
                return None, []

        pl_id, pl_name = chosen
        return pl_name, load_tracks_for_playlist_id(cur, pl_id)
    finally:
        conn.close()


def get_playlist_tracks_by_prefix(prefix: str):
    """Laedt Titel einer Navidrome-Playlist anhand ihres Namenspraefixes (z. B. 'Mitlesen normal')."""
    if not os.path.isfile(NAVIDROME_DB_FILE):
        logging.warning("Navidrome-DB nicht gefunden: %s", NAVIDROME_DB_FILE)
        return None, []

    target_norm = re.sub(r"\s+", " ", prefix.strip()).lower()
    conn = sqlite3.connect(f"file:{NAVIDROME_DB_FILE}?mode=ro", uri=True)
    try:
        cur = conn.cursor()
        playlists = cur.execute("SELECT id, name FROM playlist ORDER BY name ASC").fetchall()
        for pl_id, pl_name in playlists:
            name_norm = re.sub(r"\s+", " ", (pl_name or "").strip()).lower()
            if name_norm.startswith(target_norm):
                return pl_name, load_tracks_for_playlist_id(cur, pl_id)
        return None, []
    finally:
        conn.close()


def get_starred_tracks():
    """Laedt in Navidrome mit Herz/Stern markierte Titel."""
    if not os.path.isfile(NAVIDROME_DB_FILE):
        return []
    conn = sqlite3.connect(f"file:{NAVIDROME_DB_FILE}?mode=ro", uri=True)
    try:
        cur = conn.cursor()
        rows = cur.execute(
            """
            SELECT mf.path
            FROM annotation a
            JOIN media_file mf ON mf.id = a.item_id
            WHERE a.item_type = 'media_file' AND a.starred = 1
            ORDER BY a.starred_at DESC
            """
        ).fetchall()
        return [resolve_host_path(r[0]) for r in rows if os.path.isfile(resolve_host_path(r[0]))]
    except Exception as exc:
        logging.warning("Favoriten konnten nicht gelesen werden: %s", exc)
        return []
    finally:
        conn.close()


def collect_all_mp3s():
    """Sammelt alle vorhandenen MP3-Dateien in MUSIC_DIR."""
    mp3s = []
    for root, _dirs, filenames in os.walk(MUSIC_DIR):
        for fn in filenames:
            if fn.lower().endswith(".mp3") and not fn.startswith("."):
                mp3s.append(os.path.join(root, fn))
    return mp3s


def find_usb_partitions():
    """Findet alle angeschlossenen USB-microSD-Partitionen (ignoriert mmcblk & System-Mounts)."""
    found = []
    try:
        res = subprocess.run(
            ["lsblk", "-J", "-o", "NAME,PATH,TYPE,RM,TRAN,MOUNTPOINT,FSTYPE"],
            capture_output=True,
            text=True,
            check=True,
        )
        data = json.loads(res.stdout)
    except Exception as exc:
        logging.error("lsblk-Abfrage fehlgeschlagen: %s", exc)
        return found

    for dev in data.get("blockdevices", []):
        name = dev.get("name", "")
        if name.startswith("mmcblk"):
            continue
        is_usb = (dev.get("tran") == "usb") or (bool(dev.get("rm")) and name.startswith("sd"))
        if not is_usb:
            continue

        children = dev.get("children") or []
        if children:
            # Systemlaufwerk ueber USB schuetzen (falls ein Kind-Mount / oder /boot ist)
            if any((c.get("mountpoint") in PROTECTED_MOUNTS) for c in children):
                continue
            for child in children:
                if child.get("type") == "part" and child.get("path"):
                    found.append((child.get("path"), child.get("mountpoint")))
        elif dev.get("fstype") and dev.get("path") and dev.get("mountpoint") not in PROTECTED_MOUNTS:
            found.append((dev.get("path"), dev.get("mountpoint")))

    return found


def unmount_sd(mount_path: str) -> None:
    try:
        os.sync()
        subprocess.run(["sync"], check=False)
        if mount_path and os.path.ismount(mount_path):
            subprocess.run(["umount", mount_path], check=False)
            logging.info("microSD sicher ausgehaengt: %s", mount_path)
    except Exception as exc:
        logging.warning("Hinweis beim Aushaengen (%s): %s", mount_path, exc)


def copy_tracks_to_sd(label: str, track_files) -> None:
    global copy_in_progress

    if not track_files:
        logging.warning("Keine Dateien fuer '%s' gefunden.", label)
        signal_warning()
        return

    usb_parts = find_usb_partitions()
    if len(usb_parts) == 0:
        logging.warning("Keine USB-microSD-Karte erkannt!")
        signal_warning()
        return
    if len(usb_parts) > 1:
        detected = ", ".join(p[0] for p in usb_parts)
        logging.error(
            "Mehrere USB-Speichermedien gleichzeitig erkannt (%s) – aus Sicherheitsgruenden abgebrochen!",
            detected,
        )
        signal_warning()
        return

    dev_path, existing_mount = usb_parts[0]

    with copy_lock:
        if copy_in_progress:
            logging.info("Kopiervorgang laeuft bereits – neuer Auftrag ignoriert.")
            signal_warning()
            return
        copy_in_progress = True
        abort_event.clear()

    mount_path = existing_mount or MOUNT_POINT
    mounted_by_us = False

    try:
        if not existing_mount:
            os.makedirs(MOUNT_POINT, exist_ok=True)
            subprocess.run(["mount", dev_path, MOUNT_POINT], check=True)
            mounted_by_us = True
            logging.info("USB-microSD %s gemountet unter %s", dev_path, MOUNT_POINT)

        if not os.path.ismount(mount_path) or mount_path in PROTECTED_MOUNTS:
            raise RuntimeError(f"Ungueltiger Mountpoint: {mount_path}")

        total_bytes = sum(os.path.getsize(f) for f in track_files)
        card_total = shutil.disk_usage(mount_path).total
        if total_bytes + SPACE_RESERVE_BYTES > card_total:
            logging.error(
                "Nicht genug Speicher auf microSD: benoetigt %.1f MB, Karte hat %.1f MB.",
                total_bytes / (1024 * 1024),
                card_total / (1024 * 1024),
            )
            signal_warning()
            return

        start_busy_blink()
        logging.info("Starte Export '%s' (%d Titel, %.1f MB)...", label, len(track_files), total_bytes / (1024 * 1024))

        # Karte leeren (System Volume Information ueberspringen)
        for entry in os.listdir(mount_path):
            if entry == "System Volume Information":
                continue
            entry_path = os.path.join(mount_path, entry)
            if os.path.isdir(entry_path) and not os.path.islink(entry_path):
                shutil.rmtree(entry_path, ignore_errors=True)
            else:
                try:
                    os.remove(entry_path)
                except OSError:
                    pass

        copied = 0
        for idx, src in enumerate(track_files, start=1):
            if abort_event.is_set():
                logging.info("Kopiervorgang durch Benutzer abgebrochen (%d/%d kopiert).", copied, len(track_files))
                break

            base = os.path.basename(src)
            stem, ext = os.path.splitext(base)
            safe_stem = sanitize_track_name(stem)
            dst_name = f"{idx:03d}_{safe_stem}{ext.lower()}"
            dst_path = os.path.join(mount_path, dst_name)

            shutil.copyfile(src, dst_path)
            copied += 1

        unmount_sd(mount_path)
        stop_busy_blink()

        if abort_event.is_set():
            signal_eject()
        else:
            logging.info("Export '%s' erfolgreich abgeschlossen (%d Titel).", label, copied)
            signal_success()

    except Exception as exc:
        logging.exception("Fehler beim Kopieren auf microSD: %s", exc)
        if mounted_by_us or os.path.ismount(mount_path):
            unmount_sd(mount_path)
        stop_busy_blink()
        signal_warning()
    finally:
        with copy_lock:
            copy_in_progress = False


def abort_and_eject() -> None:
    logging.info("Sonderfunktion: Abbrechen & microSD sicher auswerfen.")
    abort_event.set()
    time.sleep(0.3)
    for _dev_path, existing_mount in find_usb_partitions():
        if existing_mount:
            unmount_sd(existing_mount)
    if os.path.ismount(MOUNT_POINT):
        unmount_sd(MOUNT_POINT)
    stop_busy_blink()
    signal_eject()


# ------------------------------------------------------------------------------
# Zentrale Tasten-Zuordnung (Einfachklick / Doppelklick / 1s Halten)
# ------------------------------------------------------------------------------
def handle_action(slot: int, label: str, trigger_type: str) -> None:
    # K6 Halten hat immer Vorrang (Abbrechen & Auswerfen)
    if trigger_type == "hold" and slot == 6:
        threading.Thread(target=abort_and_eject, daemon=True).start()
        return

    signal_ack()

    if trigger_type == "single":
        pl_slot = slot
        logging.info("Taste %d (%s) Einfachklick -> Playlist %d", slot, label, pl_slot)
        pl_name, tracks = get_playlist_tracks_by_slot(pl_slot)
        if not pl_name:
            logging.warning("Keine Playlist fuer Slot %d gefunden.", pl_slot)
            signal_warning()
            return
        threading.Thread(target=copy_tracks_to_sd, args=(pl_name, tracks), daemon=True).start()

    elif trigger_type == "double":
        pl_slot = slot + 6
        logging.info("Taste %d (%s) Doppelklick -> Playlist %d", slot, label, pl_slot)
        pl_name, tracks = get_playlist_tracks_by_slot(pl_slot)
        if not pl_name:
            logging.warning("Keine Playlist fuer Slot %d gefunden.", pl_slot)
            signal_warning()
            return
        threading.Thread(target=copy_tracks_to_sd, args=(pl_name, tracks), daemon=True).start()

    elif trigger_type == "hold":
        if slot == 1:
            logging.info("Taste 1 Halten -> AUTO MIX (%d zufaellige Titel)", MAX_RANDOM_TRACKS)
            all_mp3 = collect_all_mp3s()
            random.shuffle(all_mp3)
            threading.Thread(
                target=copy_tracks_to_sd,
                args=("AUTO MIX", all_mp3[:MAX_RANDOM_TRACKS]),
                daemon=True,
            ).start()
        elif slot == 2:
            logging.info("Taste 2 Halten -> AUTO NEU (neueste %d Titel)", MAX_RANDOM_TRACKS)
            all_mp3 = collect_all_mp3s()
            all_mp3.sort(key=lambda p: os.path.getmtime(p), reverse=True)
            threading.Thread(
                target=copy_tracks_to_sd,
                args=("AUTO NEU", all_mp3[:MAX_RANDOM_TRACKS]),
                daemon=True,
            ).start()
        elif slot == 3:
            logging.info("Taste 3 Halten -> AUTO HERZ (Navidrome-Favoriten)")
            favs = get_starred_tracks()
            threading.Thread(target=copy_tracks_to_sd, args=("AUTO HERZ", favs), daemon=True).start()
        elif slot == 4:
            logging.info("Taste 4 Halten -> Playlist 'Mitlesen normal'")
            pl_name, tracks = get_playlist_tracks_by_prefix("Mitlesen normal")
            if not pl_name:
                logging.warning("Keine Playlist mit Praefix 'Mitlesen normal' gefunden.")
                signal_warning()
                return
            threading.Thread(target=copy_tracks_to_sd, args=(pl_name, tracks), daemon=True).start()
        elif slot == 5:
            logging.info("Taste 5 Halten -> Playlist 'Mitlesen langsam'")
            pl_name, tracks = get_playlist_tracks_by_prefix("Mitlesen langsam")
            if not pl_name:
                logging.warning("Keine Playlist mit Praefix 'Mitlesen langsam' gefunden.")
                signal_warning()
                return
            threading.Thread(target=copy_tracks_to_sd, args=(pl_name, tracks), daemon=True).start()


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
    abort_event.set()
    stop_busy_blink()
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
  echo "[8/8] Hardware-Dienst uebersprungen (ENABLE_HARDWARE_CTRL=false)."
fi

IP_ADDR="$(hostname -I | awk '{print $1}')"
echo ""
echo "=============================================================================="
echo "  INSTALLATION ABGESCHLOSSEN (${NODE_NAME})"
echo "=============================================================================="
if [[ "${ENABLE_NAVIDROME}" == "true" ]]; then
  echo "  Navidrome:       http://${IP_ADDR}:${NAVIDROME_PORT}"
fi
if [[ "${ENABLE_SYNCTHING}" == "true" ]]; then
  echo "  Syncthing:       http://${IP_ADDR}:${SYNCTHING_WEB_PORT}"
fi
if [[ "${ENABLE_SLSKD}" == "true" ]]; then
  echo "  slskd:           http://${IP_ADDR}:${SLSKD_WEB_PORT}  (P2P-Port: ${SLSKD_LISTEN_PORT})"
fi
echo "  Musikordner:     ${MUSIC_DIR}"
if [[ "${NODE_ROLE}" == "admin" ]]; then
  echo "  Admin-Downloads: ${MUSIC_DIR}/admin  (Share umfasst alle 4 Ordner unter ${MUSIC_DIR})"
  echo "  Syncthing-Tipp:  Kinder-Ordner als /data/musik/kind1, kind2, kind3 annehmen"
fi
echo "  Playlist-Ordner: ${PLAYLIST_DIR}"
echo "  DB-Backup:       ${BACKUP_DB_FILE}"
if [[ "${ALLOW_CHILD_DELETE}" == "false" && "${NODE_ROLE}" == "kind" ]]; then
  echo ""
  echo "  [LOESCHSCHUTZ AKTIV] Stelle in Syncthing fuer den Musikordner den Typ"
  echo "                       auf 'Nur empfangen' (Receive Only), damit Kinder"
  echo "                       keine Songs vom Admin-Pi loeschen koennen."
fi
echo "=============================================================================="
