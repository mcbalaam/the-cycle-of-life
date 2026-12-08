variable "registry_state_passphrase" {
  type      = string
  sensitive = true
}

terraform {
  required_version = ">= 1.7.0"

  encryption {
    key_provider "pbkdf2" "registry" {
      passphrase = var.registry_state_passphrase
    }

    method "aes_gcm" "registry" {
      keys = key_provider.pbkdf2.registry
    }

    state {
      method   = method.aes_gcm.registry
      enforced = true
    }

    plan {
      method   = method.aes_gcm.registry
      enforced = true
    }
  }
}
