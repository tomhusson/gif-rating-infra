variable "project" {
  description = "Nom court du projet, utilisé dans les noms et les tags"
  type        = string
}

variable "environment" {
  description = "Environnement (prod)"
  type        = string
}

variable "owner" {
  description = "Responsable des ressources (tag owner)"
  type        = string
}

variable "location" {
  description = "Région Azure"
  type        = string
}

variable "unique_suffix" {
  description = "Suffixe numérique pour les noms globalement uniques (stockage, registre, Key Vault)"
  type        = string
}

variable "compute_location" {
  description = "Région du calcul (App Service et Function), distincte de la région principale à cause des quotas Azure for Students"
  type        = string
}
