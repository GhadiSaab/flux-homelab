locals {
  zone_id       = "79680151b3dec998b9e20621ec30fce7"
  domain        = "gsaab.dev"
  tunnel_target = "cc59958f-c05b-4d19-aa70-490693e2e8e6.cfargotunnel.com"

  tailscale_ip = "100.102.99.13"
  freebox_ip   = "88.174.64.2"
  secondary_ip = "88.162.235.90"

  # Public services routed through the cloudflared tunnel (proxied CNAMEs).
  # Active hostnames match cloudflared/configmap.yaml.
  tunnel_cnames = {
    root       = { name = "gsaab.dev" }
    freellmapi = { name = "freellmapi.gsaab.dev" }
    grafana    = { name = "grafana.gsaab.dev", comment = "Grafana via homelab tunnel" }
    ha         = { name = "ha.gsaab.dev" }
    immich     = { name = "immich.gsaab.dev" }
    jellyfin   = { name = "jellyfin.gsaab.dev" }
    mcp        = { name = "mcp.gsaab.dev" }
    opencode   = { name = "opencode.gsaab.dev" }
    swarm      = { name = "swarm.gsaab.dev", comment = "Swarm E2EE project sharing relay" }
  }

  # Direct A records (Tailnet-only and WAN endpoints).
  a_records = {
    finance      = { name = "finance.gsaab.dev", content = local.tailscale_ip, ttl = 1, comment = "Sure finance (tailnet only)" }
    learnharness = { name = "learnharness.gsaab.dev", content = local.tailscale_ip, ttl = 300, comment = "LearnHarness - tailnet only" }
    paperless    = { name = "paperless.gsaab.dev", content = local.tailscale_ip, ttl = 1, comment = "Paperless documents (tailnet only)" }
    seerr        = { name = "seerr.gsaab.dev", content = local.tailscale_ip, ttl = 1, comment = "Seerr media requests (tailnet only)" }
    radarr       = { name = "radarr.gsaab.dev", content = local.tailscale_ip, ttl = 1, comment = "Radarr (tailnet only)" }
    sonarr       = { name = "sonarr.gsaab.dev", content = local.tailscale_ip, ttl = 1, comment = "Sonarr (tailnet only)" }
    prowlarr     = { name = "prowlarr.gsaab.dev", content = local.tailscale_ip, ttl = 1, comment = "Prowlarr (tailnet only)" }
    cleanuparr   = { name = "cleanuparr.gsaab.dev", content = local.tailscale_ip, ttl = 1, comment = "Cleanuparr (tailnet only)" }
    tv           = { name = "tv.gsaab.dev", content = local.tailscale_ip, ttl = 1, comment = "Dispatcharr Live TV UI (tailnet only)" }
    tunarr       = { name = "tunarr.gsaab.dev", content = local.tailscale_ip, ttl = 1, comment = "Tunarr virtual channels (tailnet only)" }
    freebox      = { name = "freebox.gsaab.dev", content = local.freebox_ip, ttl = 1 }
    minecraft    = { name = "minecraft.gsaab.dev", content = local.freebox_ip, ttl = 1 }
    tun          = { name = "tun.gsaab.dev", content = local.freebox_ip, ttl = 1 }
    meetily      = { name = "meetily.gsaab.dev", content = local.secondary_ip, ttl = 1 }
    meetily_ui   = { name = "meetily-ui.gsaab.dev", content = local.secondary_ip, ttl = 1 }
    sso          = { name = "sso.gsaab.dev", content = local.secondary_ip, ttl = 1 }
  }

  # Cloudflare Email Routing MX records.
  mx_records = {
    route1 = { content = "route1.mx.cloudflare.net", priority = 75 }
    route2 = { content = "route2.mx.cloudflare.net", priority = 82 }
    route3 = { content = "route3.mx.cloudflare.net", priority = 86 }
  }
}

resource "cloudflare_dns_record" "tunnel" {
  for_each = local.tunnel_cnames

  zone_id = local.zone_id
  name    = each.value.name
  type    = "CNAME"
  content = local.tunnel_target
  proxied = true
  ttl     = 1
  comment = try(each.value.comment, null)
}

resource "cloudflare_dns_record" "a" {
  for_each = local.a_records

  zone_id = local.zone_id
  name    = each.value.name
  type    = "A"
  content = each.value.content
  proxied = false
  ttl     = each.value.ttl
  comment = try(each.value.comment, null)
}

resource "cloudflare_dns_record" "zoho_verify_cname" {
  zone_id = local.zone_id
  name    = "zb84192903.gsaab.dev"
  type    = "CNAME"
  content = "zmverify.zoho.eu"
  proxied = false
  ttl     = 300
}

resource "cloudflare_dns_record" "mx" {
  for_each = local.mx_records

  zone_id  = local.zone_id
  name     = local.domain
  type     = "MX"
  content  = each.value.content
  priority = each.value.priority
  proxied  = false
  ttl      = 1
}

resource "cloudflare_dns_record" "minecraft_srv" {
  zone_id  = local.zone_id
  name     = "_minecraft._tcp.minecraft.gsaab.dev"
  type     = "SRV"
  proxied  = false
  priority = 0
  ttl      = 300
  data = {
    priority = 0
    weight   = 5
    port     = 35565
    target   = "minecraft.gsaab.dev"
  }
}

resource "cloudflare_dns_record" "txt_spf" {
  zone_id = local.zone_id
  name    = local.domain
  type    = "TXT"
  content = "v=spf1 include:_spf.mx.cloudflare.net include:zohomail.eu -all"
  ttl     = 300
}

resource "cloudflare_dns_record" "txt_zoho_verify" {
  zone_id = local.zone_id
  name    = local.domain
  type    = "TXT"
  content = "\"zoho-verification=zb79055898.zmverify.zoho.eu\""
  ttl     = 600
}

resource "cloudflare_dns_record" "txt_dmarc" {
  zone_id = local.zone_id
  name    = "_dmarc.gsaab.dev"
  type    = "TXT"
  content = "\"v=DMARC1; p=quarantine; adkim=r; aspf=r; rua=mailto:ghadi@gsaab.dev\""
  ttl     = 1
}

resource "cloudflare_dns_record" "txt_dkim_cf" {
  zone_id = local.zone_id
  name    = "cf2024-1._domainkey.gsaab.dev"
  type    = "TXT"
  content = "\"v=DKIM1; h=sha256; k=rsa; p=MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAiweykoi+o48IOGuP7GR3X0MOExCUDY/BCRHoWBnh3rChl7WhdyCxW3jgq1daEjPPqoi7sJvdg5hEQVsgVRQP4DcnQDVjGMbASQtrY4WmB1VebF+RPJB2ECPsEDTpeiI5ZyUAwJaVX7r6bznU67g7LvFq35yIo4sdlmtZGV+i0H4cpYH9+3JJ78k\" \"m4KXwaf9xUJCWF6nxeD+qG6Fyruw1Qlbds2r85U9dkNDVAS3gioCvELryh1TxKGiVTkg4wqHTyHfWsp7KD3WQHYJn0RyfJJu6YEmL77zonn7p2SRMvTMP3ZEXibnC9gz3nnhR6wcYL8Q7zXypKTMD58bTixDSJwIDAQAB\""
  ttl     = 1
}

resource "cloudflare_dns_record" "txt_dkim_zoho" {
  zone_id = local.zone_id
  name    = "zmail._domainkey.gsaab.dev"
  type    = "TXT"
  content = "\"v=DKIM1; k=rsa; p=MIGfMA0GCSqGSIb3DQEBAQUAA4GNADCBiQKBgQC4fvhS1Txlvd+CGFiSOdGCjGeWvkR79Uc491k9g6rCA18ZD0pbzUTN8SYQskgORYGXIIWFDQkrUV1NZ4w/3zK0Z/g9sPhYeR7RguwM4YId5YJ3tiEH596VX+wo0TKy8j2iqmbrQyTDInFgirapFltJ7zPQDLxZQh0b0VnZif40oQIDAQAB\""
  ttl     = 600
}
