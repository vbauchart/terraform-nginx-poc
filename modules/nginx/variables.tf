################################################################################
# Variables du module nginx
################################################################################

variable "worker_processes" {
  description = "Nombre de worker processes (auto = nombre de CPUs)"
  type        = string
  default     = "auto"
}

variable "worker_connections" {
  description = "Nombre maximum de connexions par worker"
  type        = number
  default     = 1024
}

variable "nginx_user" {
  description = "Utilisateur sous lequel nginx s'exécute"
  type        = string
  default     = "www-data"
}

variable "service_enabled" {
  description = "Activer le service nginx au démarrage"
  type        = bool
  default     = true
}

variable "service_status" {
  description = "État du service (started, stopped)"
  type        = string
  default     = "started"

  validation {
    condition     = contains(["started", "stopped"], var.service_status)
    error_message = "service_status doit être 'started' ou 'stopped'."
  }
}
