# modules/container_registry/variables.tf

# --- Basic Configuration ---
variable "name_prefix" {
  description = "The prefix for naming the container registry."
  type        = string
}

variable "location" {
  description = "The Azure region where the registry will be deployed."
  type        = string
}
variable "resource_group_name" {
  description = "The name of the resource group."
  type        = string
}
variable "sku" {
  description = "The SKU of the container registry. Allowed values are Basic, Standard, and Premium."
  type        = string
  default     = "Standard"
  validation {
    condition     = contains(["Basic", "Standard", "Premium"], var.sku)
    error_message = "SKU must be one of: 'Basic', 'Standard', or 'Premium'."
  }
}
variable "tags" {
  description = "A map of tags to assign to the resource."
  type        = map(string)
  default     = {}
}

# --- Security and Role-Based Access Control (RBAC) Configuration ---
variable "public_network_access_enabled" {
  description = "Enable/disable public network access. Should be 'false' if using a private endpoint."
  type        = bool
  default     = false
}
variable "acr_pull_principal_ids" {
  description = "A list of Object IDs (e.g., an AKS Managed Identity) that should have the AcrPull role."
  type        = list(string)
  default     = []
}
variable "acr_push_principal_ids" {
  description = "A list of Object IDs (e.g., a CI/CD Service Principal) that should have the AcrPush role."
  type        = list(string)
  default     = []
}

# --- Geo-Replication & Private Networking Configuration ---
variable "georeplication_locations" {
  description = "A list of Azure regions for geo-replication. Only available for the 'Premium' SKU."
  type        = list(string)
  default     = []
}

variable "enable_private_endpoint" {
  description = "Enable private endpoint for container registry"
  type        = bool
  default     = true
}

variable "private_endpoint_subnet_id" {
  description = "The ID of the subnet to create the Private Endpoint in."
  type        = string
  default     = null
}

variable "private_dns_zone_id" {
  description = "The resource ID of the 'privatelink.azurecr.io' Private DNS Zone."
  type        = string
  default     = null
}
