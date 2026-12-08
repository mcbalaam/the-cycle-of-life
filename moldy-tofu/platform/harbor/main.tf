terraform {
  required_providers {
    helm = {
      source  = "hashicorp/helm"
      version = "~> 3.3.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 3.6.0"
    }
  }
}

variable "kubeconfig_path" {
  type    = string
  default = "~/.kube/k3s.yaml"
}

provider "helm" {
  kubernetes = {
    config_path = pathexpand(var.kubeconfig_path)
  }
}

provider "kubernetes" {
  config_path = pathexpand(var.kubeconfig_path)
}

resource "kubernetes_manifest" "harbor_admin" {
  manifest = yamldecode(file("${path.module}/harbor-admin.sealed.yaml"))

  wait {
    condition {
      type   = "Synced"
      status = "True"
    }
  }

  lifecycle {
    prevent_destroy = true
  }
}

resource "helm_release" "harbor" {
  name             = "harbor"
  namespace        = "lab"
  create_namespace = false
  repository       = "https://helm.goharbor.io"
  chart            = "harbor"
  version          = "1.19.4"
  values           = [file("${path.module}/values.yaml")]
  wait             = true

  depends_on = [kubernetes_manifest.harbor_admin]

  lifecycle {
    prevent_destroy = true
  }
}
