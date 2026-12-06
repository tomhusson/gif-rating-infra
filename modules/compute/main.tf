locals {
  compact_prefix = replace(var.name_prefix, "-", "")
}

# --- Registre de conteneurs ---
resource "azurerm_container_registry" "main" {
  name                = "acr${local.compact_prefix}${var.unique_suffix}it"
  resource_group_name = var.resource_group_name
  location            = var.location
  sku                 = "Basic"
  admin_enabled       = false
  tags                = var.tags
}

# --- Site web : App Service en conteneur ---
resource "azurerm_service_plan" "web" {
  name                = "plan-web-${var.name_prefix}"
  resource_group_name = var.resource_group_name
  location            = var.location
  os_type             = "Linux"
  sku_name            = "B1"
  tags                = var.tags
}

resource "azurerm_linux_web_app" "main" {
  name                      = "app-${var.name_prefix}-${var.unique_suffix}"
  resource_group_name       = var.resource_group_name
  location                  = var.location
  service_plan_id           = azurerm_service_plan.web.id
  https_only                = true
  virtual_network_subnet_id = var.app_subnet_id
  tags                      = var.tags

  identity {
    type = "SystemAssigned"
  }

  site_config {
    always_on                               = true
    container_registry_use_managed_identity = true
    ftps_state                              = "Disabled"
    minimum_tls_version                     = "1.2"

    application_stack {
      docker_image_name   = "azuredocs/aci-helloworld:latest"
      docker_registry_url = "https://mcr.microsoft.com"
    }
  }

  app_settings = {
    WEBSITES_PORT                         = var.container_port
    WEBSITES_ENABLE_APP_SERVICE_STORAGE   = "false"
    STORAGE_ACCOUNT_NAME                  = var.data_storage_account_name
    GIFS_CONTAINER_NAME                   = var.gifs_container_name
    APPLICATIONINSIGHTS_CONNECTION_STRING = var.app_insights_connection_string
  }

  lifecycle {
    ignore_changes = [site_config[0].application_stack]
  }
}

# --- Function : traitement planifié (Flex Consumption) ---
resource "azurerm_storage_account" "func" {
  name                            = "stfn${local.compact_prefix}${var.unique_suffix}"
  resource_group_name             = var.resource_group_name
  location                        = var.location
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false
  tags                            = var.tags
}

resource "azurerm_storage_container" "func_deploy" {
  name                  = "func-deploy"
  storage_account_id    = azurerm_storage_account.func.id
  container_access_type = "private"
}

resource "azurerm_service_plan" "func" {
  name                = "plan-func-${var.name_prefix}"
  resource_group_name = var.resource_group_name
  location            = var.location
  os_type             = "Linux"
  sku_name            = "FC1"
  tags                = var.tags
}

resource "azurerm_function_app_flex_consumption" "main" {
  name                = "func-${var.name_prefix}-${var.unique_suffix}"
  resource_group_name = var.resource_group_name
  location            = var.location
  service_plan_id     = azurerm_service_plan.func.id
  tags                = var.tags

  storage_container_type      = "blobContainer"
  storage_container_endpoint  = "${azurerm_storage_account.func.primary_blob_endpoint}${azurerm_storage_container.func_deploy.name}"
  storage_authentication_type = "StorageAccountConnectionString"
  storage_access_key          = azurerm_storage_account.func.primary_access_key

  runtime_name           = "python"
  runtime_version        = "3.11"
  maximum_instance_count = 40
  instance_memory_in_mb  = 2048

  identity {
    type = "SystemAssigned"
  }

  site_config {}

  app_settings = {
    STORAGE_ACCOUNT_NAME = var.data_storage_account_name
  }
}
