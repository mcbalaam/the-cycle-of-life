resource "helm_release" "mis-fortune" {
  name             = "mis-fortune"
  chart            = "${path.module}/chart-tiny"
  namespace        = "lab"
  create_namespace = false

  values = [yamlencode({
    image    = "cr.mcblm.xyz/pub/mis-fortune:0.9.6"
    service  = { name = "mis-fortune", port = 80 }
    replicas = 1
    port     = 8080

    env = {
    	MISFORTUNE_PROXY_URL = "https://7tv.mcblm.xyz"
    }

    service = {
      port = 80
    }

    nodeSelector = {
      "kubernetes.io/hostname" = "alpha"
    }

    ingress = {
      enabled = true
      name    = "lab"
      host    = "mis.mcblm.xyz"
    }
  })]
}
