variable "name_prefix" {
  description = "Préfixe des noms (projet-environnement)"
  type        = string
}

variable "unique_suffix" {
  description = "Suffixe pour les noms globalement uniques"
  type        = string
}

variable "location" {
  description = "Région Azure du calcul"
  type        = string
}

variable "resource_group_name" {
  description = "Groupe de ressources du calcul"
  type        = string
}

variable "tags" {
  description = "Tags obligatoires"
  type        = map(string)
}

variable "app_subnet_id" {
  description = "Sous-réseau pour l'intégration VNet du site"
  type        = string
}

variable "data_storage_account_name" {
  description = "Nom du compte de stockage des GIFs (valeur non secrète)"
  type        = string
}

variable "gifs_container_name" {
  description = "Nom du conteneur Blob des GIFs"
  type        = string
}

variable "container_port" {
  description = "Port d'écoute du conteneur du site"
  type        = string
  default     = "80"
}

variable "app_insights_connection_string" {
  description = "Chaîne de connexion Application Insights"
  type        = string
  default     = ""
  sensitive   = true
}
