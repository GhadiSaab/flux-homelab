# PEA sync (BoursoBank → Sure)
Daily 07:30 Europe/Paris: woob reads the PEA positions (qty, PRU, price, cash) and `reconcile.rb`
adds any new buys/sells to the Sure account "PEA BoursoBank" (cost basis = BoursoBank PRU) and reconciles cash.
- Credentials: in-cluster Secret `sure-boursorama`, created by setup.sh only (deliberately NOT in git: the repo is public). Browser state (90-day trusted login): PVC `sure-woob-state`.
- First setup / new password: `ssh -t homelab ~/gitops-homelab/sure/pea-sync/setup.sh`
- Every ~90 days BoursoBank asks for 2FA again; the job fails with `need_2fa`. Then: `ssh -t homelab ~/gitops-homelab/sure/pea-sync/setup.sh --2fa-only`
- Image: `woob-bourso:1` built from Dockerfile here, saved with `docker save` to `/var/lib/rancher/k3s/agent/images/woob-bourso-1.tar` on the homelab. k3s imports that folder at startup, and the image is labelled `io.cri-containerd.pinned=pinned` so the kubelet does not garbage-collect it (it did in December 2026).
