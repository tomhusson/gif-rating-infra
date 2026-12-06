locals {
  charts = [
    { title = "Requêtes", metric = "Requests", agg = 1 },
    { title = "Erreurs HTTP 5xx", metric = "Http5xx", agg = 1 },
    { title = "Temps de réponse moyen (s)", metric = "HttpResponseTime", agg = 4 },
  ]

  dashboard_parts = {
    for i, c in local.charts : tostring(i) => {
      position = {
        x       = (i % 2) * 6
        y       = floor(i / 2) * 4
        colSpan = 6
        rowSpan = 4
      }
      metadata = {
        type = "Extension/HubsExtension/PartType/MonitorChartPart"
        inputs = [{
          name = "options"
          value = {
            chart = {
              metrics = [{
                resourceMetadata    = { id = var.web_app_id }
                name                = c.metric
                aggregationType     = c.agg
                namespace           = "microsoft.web/sites"
                metricVisualization = { displayName = c.title }
              }]
              title            = c.title
              titleKind        = 2
              visualization    = { chartType = 2 }
              openBladeOnClick = { openBlade = true }
            }
          }
        }]
        settings = { content = {} }
      }
    }
  }
}

resource "azurerm_portal_dashboard" "main" {
  name                = "dash-${var.name_prefix}"
  resource_group_name = var.resource_group_name
  location            = var.location
  tags                = merge(var.tags, { hidden-title = "GIF Rating - Supervision" })

  dashboard_properties = jsonencode({
    lenses = {
      "0" = {
        order = 0
        parts = local.dashboard_parts
      }
    }
    metadata = {
      model = {
        timeRange = {
          type  = "MsPortalFx.Composition.Configuration.ValueTypes.TimeRange"
          value = { relative = { duration = 24, timeUnit = 1 } }
        }
      }
    }
  })
}
