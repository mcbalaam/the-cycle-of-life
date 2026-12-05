resource "helm_release" "pico-rss" {
  name             = "pico-rss"
  chart            = var.chart
  namespace        = var.namespace
  create_namespace = false

  values = [
    var.pico_rss_resource_values,
    yamlencode({
      image = "mcbalaam/pico-rss:latest"
      port  = 8066

      env = {
        RSS_TARGET_DIR  = "/data/head"
        RSS_ORIGIN_URL  = "https://rss.mcblm.xyz"
        RSS_FEED_TITLE  = "Shitposting 26 Pro Max"
        RSS_AUTHOR_NAME = "mcbalaam"
        RSS_TIMEOUT     = "10"
      }

      nodeSelector = {
        "kubernetes.io/hostname" = "alpha"
      }

      strategy = {
        type = "RollingUpdate"
        rollingUpdate = {
          maxSurge       = 1
          maxUnavailable = 0
        }
      }

      ingress = {
        enabled = true
        name    = "lab"
        host    = "rss.mcblm.xyz"
      }
    })
  ]
}
