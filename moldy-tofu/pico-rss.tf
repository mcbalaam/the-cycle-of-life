resource "helm_release" "pico-rss" {
  name             = "pico-rss"
  chart            = "${path.module}/chart-tiny"
  namespace        = "lab"
  create_namespace = false

  values = [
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

      securityContext = {
        fsGroup = 65533
      }

      resources = local.pico_rss_resources

      readinessProbe = merge(
        local.pico_rss_healthcheck,
        { periodSeconds = 10 }
      )

      livenessProbe = merge(
        local.pico_rss_healthcheck,
        {
          initialDelaySeconds = 5
          periodSeconds       = 20
        }
      )

      initContainers = [
        merge(local.git_sync, {
          name = "git-sync-init"
          args = concat(local.git_sync.args, [
            "--one-time"
          ])
        })
      ]

      extraContainers = [
        merge(local.git_sync, {
          name = "git-sync"
          args = concat(local.git_sync.args, [
            "--period=60s",
            "--max-failures=1000000000"
          ])
          resources = local.pico_rss_resources
        })
      ]

      volumeMounts = [
        {
          name      = "content"
          mountPath = "/data"
          readOnly  = true
        }
      ]

      volumes = [
        {
          name     = "content"
          emptyDir = {}
        },
        {
          name = "git-ssh"
          secret = {
            secretName  = "git-ssh"
            defaultMode = 256 # 0400 в восьмеричной системе
          }
        }
      ]
    })]
}
