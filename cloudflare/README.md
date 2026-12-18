# Cloudflare Declarative Config (OpenTofu)

Manages all Cloudflare DNS records for `gsaab.dev` declaratively (zero RAM on the k3s cluster).
Tunnel ingress routes live in `../cloudflared/configmap.yaml`.

## Usage (Local)

```bash
export CLOUDFLARE_API_TOKEN=$(kubectl get secret -n cert-manager cloudflare-api-token -o jsonpath='{.data.api-token}' | base64 -d)
cd cloudflare
tofu init
tofu plan
tofu apply
```

## GitHub Actions & Remote State

* `.github/workflows/cloudflare.yaml` runs `tofu fmt`, `tofu validate`, and `tofu plan` on PRs / pushes touching `cloudflare/`.
* To enable automatic `tofu apply` from GitHub Actions, create a Cloudflare R2 bucket, uncomment the `s3` backend in `versions.tf`, and add `AWS_ENDPOINT_URL_S3`, `AWS_ACCESS_KEY_ID`, and `AWS_SECRET_ACCESS_KEY` to GitHub repository secrets.
* To expand beyond DNS (Zone SSL/TLS settings, Zero Trust Access policies, Tunnels), expand the Cloudflare API token scopes and add resources here.
