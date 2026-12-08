terraform {
  required_providers {
    harbor = {
      source  = "bestseller/harbor"
      version = "~> 3.12.5"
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

locals {
  registry_host = "cr.mcblm.xyz"
}

provider "harbor" {
  url      = "https://${local.registry_host}"
  insecure = false
}

provider "kubernetes" {
  config_path = pathexpand(var.kubeconfig_path)
}

resource "harbor_project" "projects" {
  for_each = {
    pub  = true
    priv = false
  }

  name                   = each.key
  public                 = each.value
  vulnerability_scanning = true

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [storage_quota]
  }
}

resource "harbor_robot_account" "mcbalaam_web" {
  name  = "mcbalaam-web-pull"
  level = "project"

  permissions {
    kind      = "project"
    namespace = harbor_project.projects["priv"].name

    access {
      action   = "pull"
      resource = "repository"
    }
  }
}

resource "kubernetes_secret_v1" "mcbalaam_web_pull" {
  metadata {
    name      = "mcbalaam-web-harbor-pull"
    namespace = "lab"
  }

  type = "kubernetes.io/dockerconfigjson"
  data = {
    ".dockerconfigjson" = jsonencode({
      auths = {
        (local.registry_host) = {
          auth = base64encode("${harbor_robot_account.mcbalaam_web.full_name}:${harbor_robot_account.mcbalaam_web.secret}")
        }
      }
    })
  }
}
