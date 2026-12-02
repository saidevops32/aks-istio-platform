variable "subscription_id" {
  type        = string
  description = "Azure subscription ID."
}

variable "environment" {
  type        = string
  description = "dev | stage | prod"
}

variable "location" {
  type    = string
  default = "centralindia"
}

variable "project" {
  type    = string
  default = "mesh"
}

variable "kubernetes_version" {
  type        = string
  default     = null
  description = "null = AKS default. In prod pin a version supported by your Istio revision (az aks mesh get-revisions)."
}

variable "istio_revision" {
  type        = string
  description = "Istio add-on revision, e.g. asm-1-30. Find valid ones: az aks mesh get-revisions --location <loc> -o table"
}

variable "enable_internal_ingress" {
  type    = bool
  default = false
}

variable "sku_tier" {
  type    = string
  default = "Standard"
}

variable "system_node_vm_size" {
  type    = string
  default = "Standard_D4ds_v5"
}

variable "user_node_vm_size" {
  type    = string
  default = "Standard_D4ds_v5"
}

variable "user_node_min" {
  type    = number
  default = 2
}

variable "user_node_max" {
  type    = number
  default = 6
}

variable "zones" {
  type    = list(string)
  default = ["1", "2", "3"]
}

variable "admin_group_object_ids" {
  type        = list(string)
  description = "Entra ID group object IDs that get cluster-admin via Azure RBAC."
}

variable "api_authorized_ip_ranges" {
  type        = list(string)
  default     = []
  description = "CIDRs allowed to reach the API server. Empty = open (dev only!)."
}

variable "tags" {
  type    = map(string)
  default = {}
}
