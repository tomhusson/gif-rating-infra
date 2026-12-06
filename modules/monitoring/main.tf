# --- Journaux et Application Insights ---
resource "azurerm_log_analytics_workspace" "main" {
  name                = "log-${var.name_prefix}"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "PerGB2018"
  retention_in_days   = 30
  tags                = var.tags
}

resource "azurerm_application_insights" "main" {
  name                = "appi-${var.name_prefix}"
  location            = var.location
  resource_group_name = var.resource_group_name
  workspace_id        = azurerm_log_analytics_workspace.main.id
  application_type    = "web"
  tags                = var.tags
}

# --- Notification par e-mail ---
resource "azurerm_monitor_action_group" "main" {
  name                = "ag-${var.name_prefix}"
  resource_group_name = var.resource_group_name
  short_name          = "gifrating"
  tags                = var.tags

  email_receiver {
    name          = "equipe"
    email_address = var.alert_email
  }
}

# --- Alerte 1 : erreurs HTTP 5xx ---
resource "azurerm_monitor_metric_alert" "http5xx" {
  name                = "alert-5xx-${var.name_prefix}"
  resource_group_name = var.resource_group_name
  scopes              = [var.web_app_id]
  description         = "Plus de 5 erreurs HTTP 5xx en 5 minutes"
  severity            = 2
  frequency           = "PT5M"
  window_size         = "PT5M"
  tags                = var.tags

  criteria {
    metric_namespace = "Microsoft.Web/sites"
    metric_name      = "Http5xx"
    aggregation      = "Total"
    operator         = "GreaterThan"
    threshold        = 5
  }

  action {
    action_group_id = azurerm_monitor_action_group.main.id
  }
}

# --- Alerte 2 : latence élevée ---
resource "azurerm_monitor_metric_alert" "latency" {
  name                = "alert-latency-${var.name_prefix}"
  resource_group_name = var.resource_group_name
  scopes              = [var.web_app_id]
  description         = "Temps de réponse moyen supérieur à 2 secondes"
  severity            = 3
  frequency           = "PT5M"
  window_size         = "PT5M"
  tags                = var.tags

  criteria {
    metric_namespace = "Microsoft.Web/sites"
    metric_name      = "HttpResponseTime"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = 2
  }

  action {
    action_group_id = azurerm_monitor_action_group.main.id
  }
}

# --- Alerte 3 : budget ---
resource "azurerm_consumption_budget_resource_group" "main" {
  name              = "budget-${var.name_prefix}"
  resource_group_id = var.resource_group_id
  amount            = var.budget_amount
  time_grain        = "Monthly"

  time_period {
    start_date = "2026-12-01T00:00:00Z"
  }

  notification {
    enabled        = true
    threshold      = 80
    operator       = "GreaterThan"
    threshold_type = "Actual"
    contact_emails = [var.alert_email]
  }
}
