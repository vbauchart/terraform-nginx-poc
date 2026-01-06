################################################################################
# Module: nginx
# Description: Installe et configure Nginx avec une configuration de base
#              (équivalent d'un Role Ansible)
################################################################################

terraform {
  required_providers {
    system = {
      source  = "neuspaces/system"
      version = "~> 0.5"
    }
  }
}

# ------------------------------------------------------------------------------
# Installation du package nginx
# ------------------------------------------------------------------------------
resource "system_packages_apt" "nginx" {
  package {
    name = "nginx"
  }
}

# ------------------------------------------------------------------------------
# Répertoires de configuration
# ------------------------------------------------------------------------------
resource "system_folder" "sites_available" {
  path  = "/etc/nginx/sites-available"
  mode  = "755"
  user  = "root"
  group = "root"

  depends_on = [system_packages_apt.nginx]
}

resource "system_folder" "sites_enabled" {
  path  = "/etc/nginx/sites-enabled"
  mode  = "755"
  user  = "root"
  group = "root"

  depends_on = [system_packages_apt.nginx]
}

# ------------------------------------------------------------------------------
# Configuration principale nginx.conf
# Sans server block - les sites sont gérés par le module nginx_site
# ------------------------------------------------------------------------------
resource "system_file" "nginx_conf" {
  path = "/etc/nginx/nginx.conf"

  content = templatefile("${path.module}/templates/nginx.conf.tpl", {
    worker_processes   = var.worker_processes
    worker_connections = var.worker_connections
    user               = var.nginx_user
  })

  mode  = "644"
  user  = "root"
  group = "root"

  depends_on = [system_packages_apt.nginx]
}

# ------------------------------------------------------------------------------
# Supprimer la configuration par défaut
# ------------------------------------------------------------------------------
resource "system_link" "remove_default_site" {
  path   = "/etc/nginx/sites-enabled/default"
  target = "/etc/nginx/sites-available/default"

  # On veut supprimer ce lien, donc on utilise un lifecycle
  # En fait, on va plutôt gérer ça différemment - ne pas créer ce lien
  count = 0
}

# ------------------------------------------------------------------------------
# Service nginx
# ------------------------------------------------------------------------------
resource "system_service_systemd" "nginx" {
  name    = "nginx"
  enabled = var.service_enabled
  status  = var.service_status

  depends_on = [
    system_file.nginx_conf,
    system_folder.sites_available,
    system_folder.sites_enabled
  ]
}
