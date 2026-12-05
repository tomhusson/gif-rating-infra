variable "name_prefix" {
  description = "Préfixe des noms (projet-environnement)"
  type        = string
}

variable "location" {
  description = "Région Azure"
  type        = string
}

variable "resource_group_name" {
  description = "Groupe de ressources de la supervision"
  type        = string
}

variable "resource_group_id" {
  description = "Identifiant du groupe de ressources (portée du budget)"
  type        = string
}

variable "tags" {
  description = "Tags obligatoires"
  type        = map(string)
}

variable "web_app_id" {
  description = "Identifiant du site à surveiller"
  type        = string
}

variable "alert_email" {
  description = "Adresse qui reçoit les alertes"
  type        = string
}

variable "budget_amount" {
  description = "Budget mensuel en dollars"
  type        = number
  default     = 30
}
