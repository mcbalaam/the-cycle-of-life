resource "helm_release" "mcbalaam-web" {
  name             = "mcbalaam-web"
  chart            = var.chart
  namespace        = var.namespace
  create_namespace = false
  take_ownership   = true

  values = [yamlencode({
    image = "cr.mcblm.xyz/priv/mcbalaam-web:latest"
    port  = 3001

    imagePullSecrets = [{ name = "mcbalaam-web-harbor-pull" }]

    env = {
      GATUS_URL = "http://100.74.228.162:8088/"
      PORT      = "3001"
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
      local.mcbalaam_web_healthcheck,
      { periodSeconds = 10 }
    )

    livenessProbe = merge(
      local.mcbalaam_web_healthcheck,
      {
        initialDelaySeconds = 5
        periodSeconds       = 20
      }
    )

    ingress = {
      enabled = true
      host    = "mcblm.xyz"
    }
  })]
}

locals {
  mcbalaam_web_healthcheck = {
    httpGet = {
      path = "/"
      port = "http"
    }
  }
}
