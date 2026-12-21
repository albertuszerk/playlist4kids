#!/usr/bin/env bash
# ==============================================================================
# ACHTUNG – DEINSTALLATION / RUECKBAU: X-Playlist for Kids (uninstall.sh)
# ==============================================================================
# Dieses Skript ENTFERNT die komplette X-Playlist-for-Kids-Installation:
#   - Stoppt und entfernt den Hardware-Systemd-Dienst (playlist4kids-hw.service)
#   - Entfernt den naechtlichen Backup-Cronjob (/etc/cron.d/playlist4kids-backup)
#   - Stoppt und entfernt alle Docker-Container und Netzwerke dieses Projekts
#   - Entfernt den WLAN-Powersave-Fix (/etc/NetworkManager/conf.d/99-wifi-powersave-off.conf)
#   - Loescht den Installationsordner (Standard: /opt/playlist4kids)
#
# DATENSCHUTZ-SICHERHEIT:
#   Deine Musikdateien (MUSIC_DIR) und Jahres-Playlisten (PLAYLIST_DIR)
#   werden von diesem Skript NICHT geloescht und bleiben vollstaendig erhalten!
# ==============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ENV_FILE="${SCRIPT_DIR}/.env"

# Standardwerte, falls .env bereits entfernt wurde
INSTALL_DIR="/opt/playlist4kids"
DOCKER_COMPOSE_FILE="/opt/playlist4kids/docker-compose.yml"
MUSIC_DIR="/soulseek/kind1"
PLAYLIST_DIR="/soulseek/kind1-playlist"

if [[ "${EUID}" -ne 0 ]]; then
  echo "[FEHLER] Bitte dieses DEINSTALLATIONS-Skript mit sudo ausfuehren: sudo bash uninstall.sh"
  exit 1
fi

if [[ -f "${ENV_FILE}" ]]; then
  set -a
  # shellcheck disable=SC1090
  source "${ENV_FILE}"
  set +a
fi

echo "=============================================================================="
echo "  ACHTUNG: DEINSTALLATION VON X-PLAYLIST FOR KIDS"
echo "=============================================================================="
echo "  Folgende Komponenten werden ENTFERNT:"
echo "    - Systemd-Dienst:   playlist4kids-hw.service"
echo "    - Backup-Cronjob:   /etc/cron.d/playlist4kids-backup"
echo "    - Docker-Container: Navidrome, Syncthing, slskd (gemaess Compose-Datei)"
echo "    - WLAN-Konfig:      /etc/NetworkManager/conf.d/99-wifi-powersave-off.conf"
echo "    - Programmordner:   ${INSTALL_DIR}"
echo ""
echo "  NICHT geloescht werden deine Musik- und Playlist-Archive:"
echo "    - Musikordner:      ${MUSIC_DIR}"
echo "    - Playlist-Ordner:  ${PLAYLIST_DIR}"
echo "=============================================================================="

if [[ "${1:-}" != "--yes" ]]; then
  read -r -p "Zum Starten der DEINSTALLATION exakt 'DEINSTALLIEREN' eingeben: " CONFIRM
  if [[ "${CONFIRM}" != "DEINSTALLIEREN" ]]; then
    echo "[ABBRUCH] Es wurden keine Aenderungen vorgenommen."
    exit 0
  fi
fi

# 1. Hardware-Systemd-Dienst entfernen
echo "[1/5] Stoppe und entferne Hardware-Dienst..."
if systemctl list-unit-files | grep -q "^playlist4kids-hw.service"; then
  systemctl disable --now playlist4kids-hw.service || true
fi
rm -f /etc/systemd/system/playlist4kids-hw.service
systemctl daemon-reload

# 2. Backup-Cronjob entfernen
echo "[2/5] Entferne Backup-Cronjob..."
rm -f /etc/cron.d/playlist4kids-backup
rm -f /var/log/playlist4kids-backup.log

# 3. Docker-Container stoppen und entfernen
echo "[3/5] Stoppe und entferne Docker-Container..."
if [[ -f "${DOCKER_COMPOSE_FILE}" ]] && command -v docker >/dev/null 2>&1; then
  docker compose -f "${DOCKER_COMPOSE_FILE}" down --remove-orphans || true
else
  if command -v docker >/dev/null 2>&1; then
    docker rm -f playlist4kids-navidrome playlist4kids-syncthing playlist4kids-slskd >/dev/null 2>&1 || true
  fi
fi

# 4. WLAN-Powersave-Konfiguration entfernen
echo "[4/5] Entferne WLAN-Powersave-Fix..."
if [[ -f /etc/NetworkManager/conf.d/99-wifi-powersave-off.conf ]]; then
  rm -f /etc/NetworkManager/conf.d/99-wifi-powersave-off.conf
  if systemctl is-active --quiet NetworkManager; then
    systemctl restart NetworkManager
  fi
fi

# 5. Installationsordner entfernen (Sicherheitspruefung gegen versehentliches rm -rf /)
echo "[5/5] Entferne Programmordner ${INSTALL_DIR}..."
if [[ -n "${INSTALL_DIR}" && "${INSTALL_DIR}" != "/" && "${INSTALL_DIR}" != "/home" && "${INSTALL_DIR}" != "/opt" ]]; then
  rm -rf "${INSTALL_DIR}"
else
  echo "[WARNUNG] INSTALL_DIR ('${INSTALL_DIR}') wurde aus Sicherheitsgruenden nicht geloescht."
fi

echo ""
echo "=============================================================================="
echo "  DEINSTALLATION ABGESCHLOSSEN"
echo "=============================================================================="
echo "  Deine Musikdateien und Jahres-Playlisten blieben sicher erhalten unter:"
echo "    - ${MUSIC_DIR}"
echo "    - ${PLAYLIST_DIR}"
echo "  (Docker selbst blieb auf dem System installiert.)"
echo "=============================================================================="
