terraform {
  required_version = ">= 1.8"

  required_providers {
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 5.0"
    }
  }

  # Optional: enable remote state on Cloudflare R2 (free tier) so GitHub Actions
  # can run `tofu apply` automatically on pushes to main.
  # backend "s3" {
  #   bucket                      = "homelab-tofu-state"
  #   key                         = "cloudflare/terraform.tfstate"
  #   region                      = "auto"
  #   skip_credentials_validation = true
  #   skip_metadata_api_check     = true
  #   skip_region_validation      = true
  #   skip_requesting_account_id  = true
  #   skip_s3_checksum            = true
  #   use_path_style              = true
  #   # Set AWS_ENDPOINT_URL_S3, AWS_ACCESS_KEY_ID, AWS_SECRET_ACCESS_KEY via env/secrets
  # }
}

# Reads CLOUDFLARE_API_TOKEN from the environment.
provider "cloudflare" {}
