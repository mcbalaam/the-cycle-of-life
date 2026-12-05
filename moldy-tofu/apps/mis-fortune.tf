resource "helm_release" "mis-fortune" {
  name             = "mis-fortune"
  chart            = var.chart
  namespace        = var.namespace
  create_namespace = false

  values = [yamlencode({
    image = "cr.mcblm.xyz/pub/mis-fortune:0.9.6"
    port  = 3000

    env = {
      MISFORTUNE_PROXY_URL = "https://7tv.mcblm.xyz"
    }

    strategy = {
      type = "RollingUpdate"
      rollingUpdate = {
        maxSurge       = 1
        maxUnavailable = 0
      }
    }

    nodeSelector = {
      "kubernetes.io/hostname" = "alpha"
    }

    readinessProbe = merge(
      local.mis_fortune_healthcheck,
      { periodSeconds = 10 }
    )

    livenessProbe = merge(
      local.mis_fortune_healthcheck,
      {
        initialDelaySeconds = 5
        periodSeconds       = 20
      }
    )

    ingress = {
      enabled = true
      host    = "mis.mcblm.xyz"
    }
  })]
}

locals {
  mis_fortune_healthcheck = {
    httpGet = {
      path = "/api/hello"
      port = "http"
    }
  }
}
