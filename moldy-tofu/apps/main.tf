terraform {
  required_providers {
    helm = {
      source = "hashicorp/helm"
    }
  }
}

variable "chart" {
  type = string
}

variable "namespace" {
  type = string
}

variable "pico_rss_resource_values" {
  type = string
}
