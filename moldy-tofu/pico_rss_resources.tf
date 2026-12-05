locals {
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
