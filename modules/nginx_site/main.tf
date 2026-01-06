################################################################################
# Module: nginx_site
# Description: Déclare un site nginx avec son document root et son port
#              (équivalent d'un Role Ansible paramétré)
################################################################################

terraform {
  required_providers {
    system = {
      source  = "neuspaces/system"
      version = "~> 0.5"
    }
  }
}

locals {
  site_config_name = "${var.site_name}.conf"
}

# ------------------------------------------------------------------------------
# Document root directory
# ------------------------------------------------------------------------------
resource "system_folder" "document_root" {
  path  = var.document_root
  mode  = "755"
  user  = var.owner
  group = var.group
}

# ------------------------------------------------------------------------------
# Page index par défaut (optionnel)
# ------------------------------------------------------------------------------
resource "system_file" "index_html" {
  count = var.create_default_index ? 1 : 0

  path = "${var.document_root}/index.html"

  content = var.index_content != null ? var.index_content : templatefile("${path.module}/templates/index.html.tpl", {
    site_name = var.site_name
    port      = var.listen_port
  })

  mode  = "644"
  user  = var.owner
  group = var.group

  depends_on = [system_folder.document_root]
}

# ------------------------------------------------------------------------------
# Configuration du site (sites-available)
# ------------------------------------------------------------------------------
resource "system_file" "site_config" {
  path = "/etc/nginx/sites-available/${local.site_config_name}"

  content = templatefile("${path.module}/templates/site.conf.tpl", {
    site_name       = var.site_name
    listen_port     = var.listen_port
    server_name     = var.server_name
    document_root   = var.document_root
    index_files     = var.index_files
    extra_config    = var.extra_config
    access_log      = var.access_log
    error_log       = var.error_log
  })

  mode  = "644"
  user  = "root"
  group = "root"
}

# ------------------------------------------------------------------------------
# Activation du site (lien symbolique sites-enabled)
# ------------------------------------------------------------------------------
resource "system_link" "site_enabled" {
  count = var.enabled ? 1 : 0

  path   = "/etc/nginx/sites-enabled/${local.site_config_name}"
  target = "/etc/nginx/sites-available/${local.site_config_name}"

  depends_on = [system_file.site_config]
}
