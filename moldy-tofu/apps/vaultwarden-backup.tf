locals {
  vaultwarden_tools_image = "alpine:3.23"
  vaultwarden_backup_name = "vaultwarden-backup"

  vaultwarden_backup_objects = [
    {
      apiVersion = "v1"
      kind       = "ConfigMap"
      metadata   = { name = local.vaultwarden_backup_name, namespace = var.namespace }
      data       = { "backup.sh" = file("${path.module}/vaultwarden-backup.sh") }
    },
    {
      apiVersion = "batch/v1"
      kind       = "CronJob"
      metadata   = { name = local.vaultwarden_backup_name, namespace = var.namespace }
      spec = {
        schedule                   = "0 4 * * 0"
        timeZone                   = "Etc/UTC"
        suspend                    = var.vaultwarden_stage != "live"
        concurrencyPolicy          = "Forbid"
        successfulJobsHistoryLimit = 2
        failedJobsHistoryLimit     = 3
        jobTemplate = {
          spec = {
            backoffLimit          = 2
            activeDeadlineSeconds = 14400
            template = {
              spec = {
                restartPolicy                = "Never"
                automountServiceAccountToken = false
                nodeSelector                 = local.vaultwarden_node
                securityContext              = { seccompProfile = { type = "RuntimeDefault" } }
                containers = [{
                  name            = "backup"
                  image           = local.vaultwarden_tools_image
                  command         = ["sh", "-ec", "apk add --no-cache sqlite rclone tar; exec sh /scripts/backup.sh"]
                  securityContext = { allowPrivilegeEscalation = false }
                  env = [{
                    name      = "POD_UID"
                    valueFrom = { fieldRef = { fieldPath = "metadata.uid" } }
                  }]
                  volumeMounts = [
                    merge(local.vaultwarden_mount, { readOnly = true }),
                    { name = "script", mountPath = "/scripts", readOnly = true },
                    { name = "rclone", mountPath = "/credentials", readOnly = true },
                    { name = "work", mountPath = "/work" },
                  ]
                }]
                volumes = [
                  local.vaultwarden_volume,
                  { name = "script", configMap = { name = local.vaultwarden_backup_name } },
                  { name = "rclone", secret = { secretName = "vaultwarden-rclone", defaultMode = 256 } },
                  { name = "work", emptyDir = {} },
                ]
              }
            }
          }
        }
      }
    },
  ]
}
