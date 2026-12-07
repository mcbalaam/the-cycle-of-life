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
