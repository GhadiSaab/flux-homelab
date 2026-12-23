# Host jobs

These run on the node itself (systemd timers), not in the cluster, so Flux does
not deploy them. After a change: `sudo host/install.sh` on the homelab.

* `homelab-backup` (02:30 UTC): Postgres dumps, SQLite snapshots, app volumes,
  `/home`, `/etc`, cluster secrets and Paperless documents, into the restic
  repository `/mnt/storage/backups/restic`. Paperless is also copied to the
  NVMe disk (`/var/backups/paperless`). Immich photos are **not** included:
  they are on the same drive as the repository and need an off-site copy.
* `homelab-disk-metrics` (every 30 min): SMART health and backup age, alerted
  on in `victoria-metrics/vmalert.yaml`.

The repository password is `/etc/homelab-backup/restic-password`. Keep a copy
outside the homelab: without it the backups cannot be read.

```bash
sudo restic -r /mnt/storage/backups/restic -p /etc/homelab-backup/restic-password snapshots
sudo restic -r /mnt/storage/backups/restic -p /etc/homelab-backup/restic-password \
  restore latest --target /tmp/restore --include /home/ghadi/ObsidianNotes
```
