output "app_insights_connection_string" {
  description = "Chaîne de connexion Application Insights"
  value       = azurerm_application_insights.main.connection_string
  sensitive   = true
}

output "dashboard_id" {
  description = "Tableau de bord de supervision"
  value       = azurerm_portal_dashboard.main.id
}
