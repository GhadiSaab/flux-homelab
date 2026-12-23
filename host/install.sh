#!/usr/bin/env bash
# Installs the host-side jobs. Run as root on the homelab; safe to re-run.
set -euo pipefail
cd "$(dirname "$0")"
apt-get install -y --no-install-recommends smartmontools restic rsync
install -d -m 755 /var/lib/node_exporter/textfile
install -d -m 700 /etc/homelab-backup /mnt/storage/backups/restic
if [ ! -s /etc/homelab-backup/restic-password ]; then
  (umask 077; openssl rand -base64 32 > /etc/homelab-backup/restic-password)
fi
install -m 755 homelab-backup homelab-sqlite-snapshot homelab-disk-metrics /usr/local/sbin/
install -m 644 homelab-*.service homelab-*.timer /etc/systemd/system/
systemctl daemon-reload
systemctl enable --now homelab-backup.timer homelab-disk-metrics.timer
