variable "vaultwarden_stage" {
  type = string
}

locals {
  vaultwarden_host       = "vault.mcblm.xyz"
  vaultwarden_claim      = "vaultwarden-data"
  vaultwarden_data_path  = "/data"
  vaultwarden_node       = { "kubernetes.io/hostname" = "alpha" }
  vaultwarden_volume     = { name = "data", persistentVolumeClaim = { claimName = local.vaultwarden_claim } }
  vaultwarden_mount      = { name = "data", mountPath = local.vaultwarden_data_path }
  vaultwarden_http_probe = { httpGet = { path = "/alive", port = "http" } }
}

resource "helm_release" "vaultwarden" {
  name             = "vaultwarden"
  chart            = var.chart
  namespace        = var.namespace
  create_namespace = false
  wait             = var.vaultwarden_stage != "restore"

  values = [yamlencode({
    replicas = var.vaultwarden_stage == "restore" ? 0 : 1
    image    = "ghcr.io/dani-garcia/vaultwarden:1.35.4"
    port     = 8080

    env = {
      DOMAIN          = "https://${local.vaultwarden_host}"
      ROCKET_PORT     = "8080"
      SIGNUPS_ALLOWED = "false"
    }

    nodeSelector = local.vaultwarden_node
    strategy     = { type = "Recreate" }
    securityContext = {
      runAsNonRoot   = true
      runAsUser      = 1000
      runAsGroup     = 1000
      seccompProfile = { type = "RuntimeDefault" }
    }
    readinessProbe = local.vaultwarden_http_probe
    livenessProbe  = merge(local.vaultwarden_http_probe, { initialDelaySeconds = 30 })

    initContainers = [{
      name         = "require-restored-data"
      image        = local.vaultwarden_tools_image
      command      = ["sh", "-ec", "test -s /data/db.sqlite3 && test -s /data/rsa_key.pem && test -r /data/rsa_key.pem && test -w /data/db.sqlite3 && test -w /data"]
      volumeMounts = [local.vaultwarden_mount]
    }]

    ingress      = { enabled = var.vaultwarden_stage != "restore", host = local.vaultwarden_host }
    volumes      = [local.vaultwarden_volume]
    volumeMounts = [local.vaultwarden_mount]
    extraObjects = concat([{
      apiVersion = "v1"
      kind       = "PersistentVolumeClaim"
      metadata = {
        name        = local.vaultwarden_claim
        namespace   = var.namespace
        annotations = { "helm.sh/resource-policy" = "keep" }
      }
      spec = {
        accessModes      = ["ReadWriteOnce"]
        storageClassName = "local-path"
        resources        = { requests = { storage = "10Gi" } }
      }
    }], local.vaultwarden_backup_objects)
  })]
}
