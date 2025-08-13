# modules/private_dns_zone/variables.tf

variable "resource_group_name" {
  description = "The name of the resource group where the Private DNS Zones will be created."
  type        = string
}

variable "zone_names" {
  description = "A list of Private DNS Zone names to create (e.g., 'privatelink.blob.core.windows.net')."
  type        = list(string)
  default     = []
}

variable "virtual_networks_map" {
  description = "A map of virtual network logical names to their resource IDs."
  type        = map(string)
  default     = {}
}

variable "tags" {
  description = "A map of tags to assign to the resources."
  type        = map(string)
  default     = {}
}
