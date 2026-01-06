################################################################################
# Outputs du module nginx_site
################################################################################

output "site_name" {
  description = "Nom du site"
  value       = var.site_name
}

output "listen_port" {
  description = "Port d'écoute"
  value       = var.listen_port
}

output "document_root" {
  description = "Chemin du document root"
  value       = system_folder.document_root.path
}

output "config_file" {
  description = "Chemin du fichier de configuration du site"
  value       = system_file.site_config.path
}

output "enabled" {
  description = "Site activé ou non"
  value       = var.enabled
}

output "url" {
  description = "URL du site (pour référence)"
  value       = "http://${var.server_name == "_" ? "localhost" : var.server_name}:${var.listen_port}/"
}
