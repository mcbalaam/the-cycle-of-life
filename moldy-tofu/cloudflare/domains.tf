terraform {
  required_providers {
    cloudflare = {
      source = "cloudflare/cloudflare"
    }
  }
}

locals {
  dns = yamldecode(file("${path.module}/values.yaml"))
}

resource "cloudflare_dns_record" "a" {
  for_each = local.dns.records

  zone_id = local.dns["zone-id"]
  name    = each.key
  type    = "A"
  content = local.dns["master-ip"]
  ttl     = 1 # auto
  proxied = each.value.proxied
}
