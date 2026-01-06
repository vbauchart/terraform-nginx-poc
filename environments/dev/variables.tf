################################################################################
# Variables pour l'environnement de développement
################################################################################

# ------------------------------------------------------------------------------
# SSH Connection
# ------------------------------------------------------------------------------

variable "target_host" {
  description = "Adresse IP ou hostname du serveur cible"
  type        = string
}

variable "ssh_port" {
  description = "Port SSH"
  type        = number
  default     = 22
}

variable "ssh_user" {
  description = "Utilisateur SSH"
  type        = string
  default     = "root"
}

variable "ssh_private_key_path" {
  description = "Chemin vers la clé privée SSH"
  type        = string
  default     = "~/.ssh/id_rsa"
}

# ------------------------------------------------------------------------------
# Nginx Configuration
# ------------------------------------------------------------------------------

variable "nginx_worker_processes" {
  description = "Nombre de worker processes nginx"
  type        = string
  default     = "auto"
}

variable "nginx_worker_connections" {
  description = "Nombre de connexions par worker"
  type        = number
  default     = 1024
}

variable "server_name" {
  description = "Server name pour les vhosts nginx"
  type        = string
  default     = "_"
}
