# Native OpenTofu import blocks for all 33 existing DNS records on gsaab.dev.
# Keeps `tofu plan` idempotent even before remote state is enabled.

import {
  to = cloudflare_dns_record.tunnel["root"]
  id = "79680151b3dec998b9e20621ec30fce7/f3fcebe9a01ed5514c077e00247bf47b"
}
import {
  to = cloudflare_dns_record.tunnel["freellmapi"]
  id = "79680151b3dec998b9e20621ec30fce7/8fdcbb056144a7b97f7a49ff2e5c5d00"
}
import {
  to = cloudflare_dns_record.tunnel["grafana"]
  id = "79680151b3dec998b9e20621ec30fce7/f87d71072b7eaa34a9eb89c9bab98098"
}
import {
  to = cloudflare_dns_record.tunnel["ha"]
  id = "79680151b3dec998b9e20621ec30fce7/351173cb99d7894745888a14c0b268c0"
}
import {
  to = cloudflare_dns_record.tunnel["healthlog"]
  id = "79680151b3dec998b9e20621ec30fce7/28069766537d5a04e4820af130fe1141"
}
import {
  to = cloudflare_dns_record.tunnel["immich"]
  id = "79680151b3dec998b9e20621ec30fce7/f0493287908dc18db29e53bbbdddccfa"
}
import {
  to = cloudflare_dns_record.tunnel["jellyfin"]
  id = "79680151b3dec998b9e20621ec30fce7/1fb6b8bf88a7a18b1b56f21ae48d1f7f"
}
import {
  to = cloudflare_dns_record.tunnel["mcp"]
  id = "79680151b3dec998b9e20621ec30fce7/ae975aec3923802ad8799ab89ab5ad45"
}
import {
  to = cloudflare_dns_record.tunnel["omni_agent"]
  id = "79680151b3dec998b9e20621ec30fce7/68c3d7bf60b306e0097c55e88dd30f5b"
}
import {
  to = cloudflare_dns_record.tunnel["opencode"]
  id = "79680151b3dec998b9e20621ec30fce7/17811f406858b4eeb5299dc6adf6e6f8"
}
import {
  to = cloudflare_dns_record.tunnel["openwebui"]
  id = "79680151b3dec998b9e20621ec30fce7/f4dd193b8368b5b42c25f87f6e2ef0c3"
}
import {
  to = cloudflare_dns_record.tunnel["paperclip"]
  id = "79680151b3dec998b9e20621ec30fce7/657c8f313895980da75dd43f7fc3f8c2"
}
import {
  to = cloudflare_dns_record.tunnel["searxng"]
  id = "79680151b3dec998b9e20621ec30fce7/0d1b8214ccd1da56541db9aa005c9678"
}
import {
  to = cloudflare_dns_record.tunnel["swarm"]
  id = "79680151b3dec998b9e20621ec30fce7/b27de31b32dae2e7e24afb461c8955b4"
}
import {
  to = cloudflare_dns_record.tunnel["traces"]
  id = "79680151b3dec998b9e20621ec30fce7/c7d9b8e102fe680e21b80b936666c27b"
}

import {
  to = cloudflare_dns_record.a["finance"]
  id = "79680151b3dec998b9e20621ec30fce7/465017d9f91865189943cc7294bc2b9a"
}
import {
  to = cloudflare_dns_record.a["freebox"]
  id = "79680151b3dec998b9e20621ec30fce7/691370eafcaa377489239783c15f40c8"
}
import {
  to = cloudflare_dns_record.a["learnharness"]
  id = "79680151b3dec998b9e20621ec30fce7/180d618123e1e54bb1c6bee24a6c4a9c"
}
import {
  to = cloudflare_dns_record.a["meetily"]
  id = "79680151b3dec998b9e20621ec30fce7/65ad788e5e3fe0a51f939dec19d07bd6"
}
import {
  to = cloudflare_dns_record.a["meetily_ui"]
  id = "79680151b3dec998b9e20621ec30fce7/9771f9d8d580ed97ade9ab9f036bc719"
}
import {
  to = cloudflare_dns_record.a["minecraft"]
  id = "79680151b3dec998b9e20621ec30fce7/b20edd8f11c7671b821bd357423812a0"
}
import {
  to = cloudflare_dns_record.a["sso"]
  id = "79680151b3dec998b9e20621ec30fce7/3a215418830ffd34b4b578148208865e"
}
import {
  to = cloudflare_dns_record.a["tun"]
  id = "79680151b3dec998b9e20621ec30fce7/6061f75b4e33d07eda88f28dc873f8c8"
}

import {
  to = cloudflare_dns_record.zoho_verify_cname
  id = "79680151b3dec998b9e20621ec30fce7/60a6afeed0d4244afe1f6b8a90d4c008"
}

import {
  to = cloudflare_dns_record.mx["route1"]
  id = "79680151b3dec998b9e20621ec30fce7/1c7c1d5b350fce004b9ab983c3943ca7"
}
import {
  to = cloudflare_dns_record.mx["route2"]
  id = "79680151b3dec998b9e20621ec30fce7/a198cfdd06764e01b4265d3ee8baa9ef"
}
import {
  to = cloudflare_dns_record.mx["route3"]
  id = "79680151b3dec998b9e20621ec30fce7/69aa12690316c20017ab63f2aab73375"
}

import {
  to = cloudflare_dns_record.minecraft_srv
  id = "79680151b3dec998b9e20621ec30fce7/0eca212acb62b7051c88b771ac55e082"
}

import {
  to = cloudflare_dns_record.txt_spf
  id = "79680151b3dec998b9e20621ec30fce7/e369d051c24e3e35ea31f2b656bb91e1"
}
import {
  to = cloudflare_dns_record.txt_zoho_verify
  id = "79680151b3dec998b9e20621ec30fce7/fa64211667a74f4a525292db5adc192a"
}
import {
  to = cloudflare_dns_record.txt_dmarc
  id = "79680151b3dec998b9e20621ec30fce7/47fd71c7c2f67700d093c2245f29782f"
}
import {
  to = cloudflare_dns_record.txt_dkim_cf
  id = "79680151b3dec998b9e20621ec30fce7/638a8b8fc6307c9e53a34efeec465908"
}
import {
  to = cloudflare_dns_record.txt_dkim_zoho
  id = "79680151b3dec998b9e20621ec30fce7/56be684005a8c359aa0b37051b0ffc88"
}
