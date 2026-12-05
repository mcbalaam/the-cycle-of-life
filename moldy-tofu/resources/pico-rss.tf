variable "namespace" {
  type = string
}

locals {
  pico_rss_cors = yamldecode(file("${path.module}/pico-rss-cors.yaml"))

  git_sync = {
    image = "registry.k8s.io/git-sync/git-sync:v4.2.3"

    args = [
      "--repo=git@github.com:mcbalaam/rss-notes.git",
      "--ref=master",
      "--root=/git",
      "--link=head",
      "--depth=1",
      "--ssh-key-file=/etc/git-secret/ssh",
      "--ssh-known-hosts-file=/etc/git-secret/known_hosts",
      "-v=2"
    ]

    volumeMounts = [
      {
        name      = "content"
        mountPath = "/git"
      },
      {
        name      = "git-ssh"
        mountPath = "/etc/git-secret"
        readOnly  = true
      }
    ]
  }

  pico_rss_resources = {
    requests = {
      cpu    = "10m"
      memory = "32Mi"
    }
    limits = {
      memory = "128Mi"
    }
  }

  pico_rss_healthcheck = {
    httpGet = {
      path = "/healthz"
      port = "http"
    }
  }
}

output "pico_rss_values" {
  value = yamlencode({
    ingress = {
      annotations = {
        "traefik.ingress.kubernetes.io/router.middlewares" = "${var.namespace}-${local.pico_rss_cors.metadata.name}@kubernetescrd"
      }
    }

    extraObjects = [local.pico_rss_cors]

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
        args = concat(local.git_sync.args, ["--one-time"])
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
          defaultMode = 256 # 0400
        }
      }
    ]
  })
}
