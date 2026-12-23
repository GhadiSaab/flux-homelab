#!/usr/bin/env bash
# Installs the host-side jobs. Run as root on the homelab; safe to re-run.
set -euo pipefail
cd "$(dirname "$0")"
apt-get install -y --no-install-recommends smartmontools
install -d -m 755 /var/lib/node_exporter/textfile
install -m 755 homelab-disk-metrics /usr/local/sbin/
install -m 644 homelab-disk-metrics.service homelab-disk-metrics.timer /etc/systemd/system/
systemctl daemon-reload
systemctl enable --now homelab-disk-metrics.timer
