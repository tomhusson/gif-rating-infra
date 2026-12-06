output "acr_id" {
  description = "Identifiant du registre"
  value       = azurerm_container_registry.main.id
}

output "acr_name" {
  description = "Nom du registre"
  value       = azurerm_container_registry.main.name
}

output "acr_login_server" {
  description = "Adresse du registre"
  value       = azurerm_container_registry.main.login_server
}

output "web_app_name" {
  description = "Nom du site"
  value       = azurerm_linux_web_app.main.name
}

output "web_app_hostname" {
  description = "Nom d'hôte public du site"
  value       = azurerm_linux_web_app.main.default_hostname
}

output "web_app_principal_id" {
  description = "Identité managée du site"
  value       = azurerm_linux_web_app.main.identity[0].principal_id
}

output "function_app_name" {
  description = "Nom de la Function"
  value       = azurerm_function_app_flex_consumption.main.name
}

output "function_app_principal_id" {
  description = "Identité managée de la Function"
  value       = azurerm_function_app_flex_consumption.main.identity[0].principal_id
}

output "web_app_id" {
  description = "Identifiant du site"
  value       = azurerm_linux_web_app.main.id
}
