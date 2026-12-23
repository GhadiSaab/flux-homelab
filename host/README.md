# Host jobs

These run on the node itself (systemd timers), not in the cluster, so Flux does
not deploy them. After a change: `sudo host/install.sh` on the homelab.

* `homelab-disk-metrics` (every 30 min): SMART health and the age of the
  media-stack backup, alerted on in `victoria-metrics/vmalert.yaml`.
