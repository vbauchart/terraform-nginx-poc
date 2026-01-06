################################################################################
# Variables du module nginx_site
################################################################################

variable "site_name" {
  description = "Nom unique du site (utilisé pour les fichiers de config)"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9_-]*$", var.site_name))
    error_message = "site_name doit être alphanumérique (lowercase) avec tirets/underscores."
  }
}

variable "listen_port" {
  description = "Port d'écoute du site"
  type        = number

  validation {
    condition     = var.listen_port > 0 && var.listen_port < 65536
    error_message = "listen_port doit être entre 1 et 65535."
  }
}

variable "server_name" {
  description = "Server name (hostname). Défaut: _ (catch-all)"
  type        = string
  default     = "_"
}

variable "document_root" {
  description = "Chemin absolu vers le document root"
  type        = string

  validation {
    condition     = can(regex("^/", var.document_root))
    error_message = "document_root doit être un chemin absolu."
  }
}

variable "index_files" {
  description = "Liste des fichiers index"
  type        = list(string)
  default     = ["index.html", "index.htm"]
}

variable "enabled" {
  description = "Activer le site (créer le lien dans sites-enabled)"
  type        = bool
  default     = true
}

variable "owner" {
  description = "Propriétaire du document root"
  type        = string
  default     = "www-data"
}

variable "group" {
  description = "Groupe du document root"
  type        = string
  default     = "www-data"
}

variable "create_default_index" {
  description = "Créer une page index.html par défaut"
  type        = bool
  default     = true
}

variable "index_content" {
  description = "Contenu personnalisé pour index.html (si null, utilise le template par défaut)"
  type        = string
  default     = null
}

variable "extra_config" {
  description = "Configuration nginx supplémentaire à inclure dans le server block"
  type        = string
  default     = ""
}

variable "access_log" {
  description = "Chemin du fichier access log (null = désactivé)"
  type        = string
  default     = null
}

variable "error_log" {
  description = "Chemin du fichier error log (null = utilise défaut)"
  type        = string
  default     = null
}
