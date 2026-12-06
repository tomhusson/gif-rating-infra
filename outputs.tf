output "resource_group_name" {
  description = "Nom du groupe de ressources principal"
  value       = azurerm_resource_group.main.name
}

output "storage_account_name" {
  description = "Nom du compte de stockage des GIFs"
  value       = module.storage.storage_account_name
}

output "blob_endpoint" {
  description = "URL du service Blob"
  value       = module.storage.blob_endpoint
}

output "app_url" {
  description = "URL publique de l'application"
  value       = "https://${module.compute.web_app_hostname}"
}

output "acr_name" {
  description = "Nom du registre de conteneurs"
  value       = module.compute.acr_name
}

output "acr_login_server" {
  description = "Adresse du registre de conteneurs"
  value       = module.compute.acr_login_server
}

output "function_app_name" {
  description = "Nom de la Function"
  value       = module.compute.function_app_name
}

output "key_vault_name" {
  description = "Nom du Key Vault"
  value       = module.security.key_vault_name
}

output "dashboard_id" {
  description = "Tableau de bord de supervision"
  value       = module.monitoring.dashboard_id
}
