################################################################################
# POC: Configuration Nginx avec Terraform
# 
# Ce fichier démontre l'utilisation de modules Terraform comme équivalent
# aux Roles Ansible pour la configuration système.
#
# Architecture:
#   - Module "nginx"      → Installe nginx, configure le daemon (= Role de base)
#   - Module "nginx_site" → Configure un vhost avec port et document root (= Role paramétré)
################################################################################

terraform {
  required_version = ">= 1.0"

  required_providers {
    system = {
      source  = "neuspaces/system"
      version = "~> 0.5"
    }
  }
}

# ==============================================================================
# Provider Configuration
# ==============================================================================

provider "system" {
  ssh {
    host        = var.target_host
    port        = var.ssh_port
    user        = var.ssh_user
    private_key = file(var.ssh_private_key_path)
  }
}

# ==============================================================================
# Module: nginx (installation de base)
# Équivalent Ansible: - role: nginx
# ==============================================================================

module "nginx" {
  source = "../../modules/nginx"

  worker_processes   = var.nginx_worker_processes
  worker_connections = var.nginx_worker_connections
  service_enabled    = true
  service_status     = "started"
}

# ==============================================================================
# Module: nginx_site - Site principal sur port 80
# Équivalent Ansible: - role: nginx_site
#                       vars:
#                         site_name: main
#                         listen_port: 80
# ==============================================================================

module "site_main" {
  source = "../../modules/nginx_site"

  site_name     = "main"
  listen_port   = 80
  server_name   = var.server_name
  document_root = "/var/www/main"

  index_content = <<-HTML
    <!DOCTYPE html>
    <html>
    <head><title>Main Site</title></head>
    <body>
        <h1>🏠 Site Principal</h1>
        <p>Port 80 - Géré par Terraform</p>
        <p><a href="http://${var.server_name}:8080">Voir le site secondaire (port 8080)</a></p>
    </body>
    </html>
  HTML

  # Dépendance explicite sur le module nginx
  depends_on = [module.nginx]
}

# ==============================================================================
# Module: nginx_site - Site secondaire sur port 8080
# Équivalent Ansible: - role: nginx_site
#                       vars:
#                         site_name: secondary
#                         listen_port: 8080
# ==============================================================================

module "site_secondary" {
  source = "../../modules/nginx_site"

  site_name     = "secondary"
  listen_port   = 8080
  server_name   = var.server_name
  document_root = "/var/www/secondary"

  # Utilise le template par défaut pour l'index
  create_default_index = true

  # Configuration nginx supplémentaire (exemple)
  extra_config = <<-NGINX
    # Custom headers for secondary site
    add_header X-Site-Name "secondary";
    add_header X-Managed-By "Terraform";
  NGINX

  depends_on = [module.nginx]
}

# ==============================================================================
# Reload nginx après modification des sites
# C'est l'équivalent du handler Ansible "notify: reload nginx"
# ==============================================================================

resource "system_command" "nginx_reload" {
  # Cette commande s'exécute à chaque changement des sites
  triggers = {
    site_main_config      = module.site_main.config_file
    site_secondary_config = module.site_secondary.config_file
  }

  command = "nginx -t && systemctl reload nginx"

  depends_on = [
    module.site_main,
    module.site_secondary
  ]
}
