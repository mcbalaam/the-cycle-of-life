terraform {
  required_providers {
    helm = {
      source  = "hashicorp/helm"
      version = "~> 3.0"
    }
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 5"
    }
  }
}

provider "helm" {
  kubernetes = {
    config_path = pathexpand("~/.kube/k3s.yaml")
  }
}

provider "cloudflare" {
  api_token = var.cloudflare_api_token
}
