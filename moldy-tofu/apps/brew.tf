resource "helm_release" "brew" {
  name             = "brew"
  chart            = var.chart
  namespace        = var.namespace
  create_namespace = false

  values = [yamlencode({
    replicas = 1
    image    = "cr.mcblm.xyz/priv/brew:1.1.0"
    port     = 8080

    imagePullSecrets = [{ name = "mcbalaam-web-harbor-pull" }]

    env = {
      BREW_ORIGIN = "https://${local.brew_host}"
    }
    envFrom = [{ secretRef = { name = "brewsell-secrets" } }]

    strategy = { type = "Recreate" }
    securityContext = {
      runAsNonRoot        = true
      runAsUser           = 65532
      runAsGroup          = 65532
      fsGroup             = 65532
      fsGroupChangePolicy = "OnRootMismatch"
    }

    resources = {
      requests = { cpu = "50m", memory = "64Mi" }
      limits   = { memory = "256Mi" }
    }
    readinessProbe = merge(local.brew_healthcheck, { periodSeconds = 5 })
    livenessProbe  = merge(local.brew_healthcheck, { initialDelaySeconds = 10, periodSeconds = 20 })

    ingress = {
      enabled = true
      host    = local.brew_host
    }

    volumeMounts = [{ name = "data", mountPath = "/data" }]
    volumes      = [{ name = "data", persistentVolumeClaim = { claimName = "brew-data" } }]
    extraObjects = [{
      apiVersion = "v1"
      kind       = "PersistentVolumeClaim"
      metadata = {
        name        = "brew-data"
        namespace   = var.namespace
        annotations = { "helm.sh/resource-policy" = "keep" }
      }
      spec = {
        accessModes = ["ReadWriteOnce"]
        resources   = { requests = { storage = "1Gi" } }
      }
    }]
  })]
}

locals {
  brew_host = "brewmvp.mcblm.xyz"

  brew_healthcheck = {
    httpGet = {
      path = "/healthz"
      port = "http"
    }
  }
}

moved {
  from = helm_release.brew[0]
  to   = helm_release.brew
}
