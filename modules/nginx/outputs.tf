################################################################################
# Outputs du module nginx
################################################################################

output "sites_available_path" {
  description = "Chemin vers le répertoire sites-available"
  value       = system_folder.sites_available.path
}

output "sites_enabled_path" {
  description = "Chemin vers le répertoire sites-enabled"
  value       = system_folder.sites_enabled.path
}

output "service_name" {
  description = "Nom du service nginx"
  value       = system_service_systemd.nginx.name
}

output "nginx_user" {
  description = "Utilisateur nginx"
  value       = var.nginx_user
}
