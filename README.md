# POC: Terraform comme gestionnaire de configuration

Ce POC démontre l'utilisation de Terraform avec le provider `neuspaces/system` pour remplacer Ansible/Puppet dans la configuration de serveurs Linux.

## Concept

L'idée est d'utiliser les **modules Terraform** comme équivalent aux **Roles Ansible** :

| Ansible | Terraform |
|---------|-----------|
| Role | Module |
| `vars:` | Variables du module |
| `templates/` | `templatefile()` |
| `handlers` | `system_command` avec `triggers` |
| `notify: reload nginx` | `depends_on` + commande de reload |

## Structure

```
terraform-nginx-poc/
├── modules/
│   ├── nginx/                    # Role "nginx" - installation de base
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   ├── outputs.tf
│   │   └── templates/
│   │       └── nginx.conf.tpl
│   │
│   └── nginx_site/               # Role "nginx_site" - configuration d'un vhost
│       ├── main.tf
│       ├── variables.tf
│       ├── outputs.tf
│       └── templates/
│           ├── site.conf.tpl
│           └── index.html.tpl
│
└── environments/
    └── dev/                      # Playbook équivalent
        ├── main.tf               # Utilise les modules
        ├── variables.tf
        ├── outputs.tf
        └── terraform.tfvars.example
```

## Utilisation

### 1. Préparer la configuration

```bash
cd environments/dev
cp terraform.tfvars.example terraform.tfvars
# Éditer terraform.tfvars avec votre configuration
```

### 2. Initialiser Terraform

```bash
terraform init
```

### 3. Voir le plan d'exécution

```bash
terraform plan
```

### 4. Appliquer la configuration

```bash
terraform apply
```

### 5. Vérifier le drift (comme `puppet agent --test --noop`)

```bash
terraform plan
# Si "No changes" → le serveur est conforme
# Sinon → affiche les différences
```

## Équivalence avec Ansible

### Playbook Ansible équivalent

```yaml
# playbook.yml
- hosts: webservers
  roles:
    - role: nginx
      vars:
        worker_processes: auto
        worker_connections: 1024

    - role: nginx_site
      vars:
        site_name: main
        listen_port: 80
        document_root: /var/www/main

    - role: nginx_site
      vars:
        site_name: secondary
        listen_port: 8080
        document_root: /var/www/secondary
```

### Code Terraform équivalent

```hcl
module "nginx" {
  source             = "../../modules/nginx"
  worker_processes   = "auto"
  worker_connections = 1024
}

module "site_main" {
  source        = "../../modules/nginx_site"
  site_name     = "main"
  listen_port   = 80
  document_root = "/var/www/main"
  depends_on    = [module.nginx]
}

module "site_secondary" {
  source        = "../../modules/nginx_site"
  site_name     = "secondary"
  listen_port   = 8080
  document_root = "/var/www/secondary"
  depends_on    = [module.nginx]
}
```

## Avantages par rapport à Ansible/Puppet

1. **Idempotence garantie** : Le state Terraform track l'état exact
2. **Drift detection** : `terraform plan` montre les écarts
3. **Graphe de dépendances** : Ordre d'exécution automatique
4. **Syntaxe unifiée** : Même HCL pour l'infra (AWS, GCP) et la config
5. **Modules réutilisables** : Registry Terraform, versioning sémantique
6. **Templating puissant** : `templatefile()`, `for_each`, conditions

## Limitations

1. **Maturité** : Le provider `neuspaces/system` est jeune (40 stars)
2. **Multi-host** : Un provider par serveur (alias nécessaires)
3. **Pas de rolling updates** : Pas d'orchestration native multi-serveurs
4. **State distant** : Nécessite un backend (S3, etc.) pour le state

## Ressources

- [Provider neuspaces/system](https://registry.terraform.io/providers/neuspaces/system/latest)
- [GitHub du provider](https://github.com/neuspaces/terraform-provider-system)
