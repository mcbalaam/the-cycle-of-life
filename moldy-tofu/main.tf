locals {
  namespace = "lab"
}

module "resources" {
  source = "./resources"

  namespace = local.namespace
}

module "apps" {
  source = "./apps"

  chart                    = "${path.module}/chart-tiny"
  namespace                = local.namespace
  pico_rss_resource_values = module.resources.pico_rss_values
  vaultwarden_stage        = var.vaultwarden_stage
}

variable "vaultwarden_stage" {
  type = string

  validation {
    condition     = contains(["restore", "verify", "live"], var.vaultwarden_stage)
    error_message = "Vaultwarden stage must be restore, verify, or live."
  }
}

module "cloudflare" {
  source = "./cloudflare"
}

moved {
  from = helm_release.mis-fortune
  to   = module.apps.helm_release.mis-fortune
}

moved {
  from = helm_release.pico-rss
  to   = module.apps.helm_release.pico-rss
}
