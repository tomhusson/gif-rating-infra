variable "name_prefix" {
  description = "Préfixe des noms (projet-environnement)"
  type        = string
}

variable "unique_suffix" {
  description = "Suffixe pour les noms globalement uniques"
  type        = string
}

variable "location" {
  description = "Région Azure"
  type        = string
}

variable "resource_group_name" {
  description = "Groupe de ressources du Key Vault"
  type        = string
}

variable "resource_group_id" {
  description = "Identifiant du groupe de ressources (portée de la Policy)"
  type        = string
}

variable "tags" {
  description = "Tags obligatoires"
  type        = map(string)
}

variable "storage_account_id" {
  description = "Compte de stockage des GIFs"
  type        = string
}

variable "acr_id" {
  description = "Registre de conteneurs"
  type        = string
}

variable "web_app_principal_id" {
  description = "Identité managée du site"
  type        = string
}

variable "function_app_principal_id" {
  description = "Identité managée de la Function"
  type        = string
}
