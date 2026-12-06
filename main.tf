locals {
  tags = {
    owner       = var.owner
    project     = var.project
    environment = var.environment
  }
}

resource "azurerm_resource_group" "main" {
  name     = "rg-${var.project}-${var.environment}"
  location = var.location
  tags     = local.tags
}

module "network" {
  source = "./modules/network"

  name_prefix         = "${var.project}-${var.environment}"
  location            = var.compute_location
  resource_group_name = azurerm_resource_group.main.name
  tags                = local.tags
}

module "storage" {
  source = "./modules/storage"

  name_prefix         = "${var.project}-${var.environment}"
  unique_suffix       = var.unique_suffix
  location            = var.location
  resource_group_name = azurerm_resource_group.main.name
  tags                = local.tags
}

module "compute" {
  source = "./modules/compute"

  name_prefix                    = "${var.project}-${var.environment}"
  unique_suffix                  = var.unique_suffix
  location                       = var.compute_location
  resource_group_name            = azurerm_resource_group.main.name
  tags                           = local.tags
  app_subnet_id                  = module.network.app_subnet_id
  data_storage_account_name      = module.storage.storage_account_name
  gifs_container_name            = module.storage.gifs_container_name
  app_insights_connection_string = module.monitoring.app_insights_connection_string
}

module "security" {
  source = "./modules/security"

  name_prefix               = "${var.project}-${var.environment}"
  unique_suffix             = var.unique_suffix
  location                  = var.location
  resource_group_name       = azurerm_resource_group.main.name
  resource_group_id         = azurerm_resource_group.main.id
  tags                      = local.tags
  storage_account_id        = module.storage.storage_account_id
  acr_id                    = module.compute.acr_id
  web_app_principal_id      = module.compute.web_app_principal_id
  function_app_principal_id = module.compute.function_app_principal_id
}

module "monitoring" {
  source = "./modules/monitoring"

  name_prefix         = "${var.project}-${var.environment}"
  location            = var.location
  resource_group_name = azurerm_resource_group.main.name
  resource_group_id   = azurerm_resource_group.main.id
  tags                = local.tags
  web_app_id          = module.compute.web_app_id
  alert_email         = var.alert_email
  budget_amount       = var.budget_amount
}
