data "azurerm_client_config" "current" {}

# --- Key Vault (autorisation par RBAC) ---
resource "azurerm_key_vault" "main" {
  name                       = "kv${replace(var.name_prefix, "-", "")}${var.unique_suffix}"
  location                   = var.location
  resource_group_name        = var.resource_group_name
  tenant_id                  = data.azurerm_client_config.current.tenant_id
  sku_name                   = "standard"
  rbac_authorization_enabled = true
  soft_delete_retention_days = 7
  purge_protection_enabled   = false
  tags                       = var.tags
}

# Le compte qui lance Terraform peut écrire des secrets
resource "azurerm_role_assignment" "deployer_secrets" {
  scope                = azurerm_key_vault.main.id
  role_definition_name = "Key Vault Secrets Officer"
  principal_id         = data.azurerm_client_config.current.object_id
}

# Secret généré aléatoirement : il n'apparaît jamais dans le code
resource "random_password" "flask_secret" {
  length  = 32
  special = false
}

resource "azurerm_key_vault_secret" "flask_secret" {
  name         = "flask-secret-key"
  value        = random_password.flask_secret.result
  key_vault_id = azurerm_key_vault.main.id
  tags         = var.tags

  depends_on = [azurerm_role_assignment.deployer_secrets]
}

# --- Droits RBAC des identités managées (moindre privilège) ---
locals {
  assignments = {
    web-blob   = { scope = var.storage_account_id, role = "Storage Blob Data Contributor", principal = var.web_app_principal_id }
    web-table  = { scope = var.storage_account_id, role = "Storage Table Data Contributor", principal = var.web_app_principal_id }
    web-kv     = { scope = azurerm_key_vault.main.id, role = "Key Vault Secrets User", principal = var.web_app_principal_id }
    web-acr    = { scope = var.acr_id, role = "AcrPull", principal = var.web_app_principal_id }
    func-table = { scope = var.storage_account_id, role = "Storage Table Data Contributor", principal = var.function_app_principal_id }
  }
}

resource "azurerm_role_assignment" "identities" {
  for_each = local.assignments

  scope                = each.value.scope
  role_definition_name = each.value.role
  principal_id         = each.value.principal
  principal_type       = "ServicePrincipal"
}

# --- Policy : tags obligatoires ---
data "azurerm_policy_definition" "require_tag" {
  display_name = "Require a tag on resources"
}

resource "azurerm_resource_group_policy_assignment" "require_tags" {
  for_each = toset(["owner", "project", "environment"])

  name                 = "require-tag-${each.key}"
  resource_group_id    = var.resource_group_id
  policy_definition_id = data.azurerm_policy_definition.require_tag.id
  parameters = jsonencode({
    tagName = { value = each.key }
  })
}
