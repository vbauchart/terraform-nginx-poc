################################################################################
# Outputs
################################################################################

output "nginx_service" {
  description = "Nom du service nginx"
  value       = module.nginx.service_name
}

output "sites" {
  description = "Informations sur les sites configurés"
  value = {
    main = {
      url           = module.site_main.url
      document_root = module.site_main.document_root
      port          = module.site_main.listen_port
    }
    secondary = {
      url           = module.site_secondary.url
      document_root = module.site_secondary.document_root
      port          = module.site_secondary.listen_port
    }
  }
}

output "test_commands" {
  description = "Commandes pour tester les sites"
  value = <<-EOT
    # Tester le site principal (port 80)
    curl -I http://${var.target_host}/
    
    # Tester le site secondaire (port 8080)
    curl -I http://${var.target_host}:8080/
  EOT
}
