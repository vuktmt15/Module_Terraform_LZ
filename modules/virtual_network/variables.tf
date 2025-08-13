# modules/virtual_network/variables.tf

variable "name" {
  description = "Name of the virtual network."
  type        = string
}
variable "location" {
  description = "Azure region where the resources will be deployed."
  type        = string
}
variable "resource_group_name" {
  description = "Name of the resource group."
  type        = string
}
variable "address_space" {
  description = "The address space for the virtual network (e.g., [\"10.0.0.0/16\"])."
  type        = list(string)
}
variable "dns_servers" {
  description = "List of custom DNS servers for the VNet."
  type        = list(string)
  default     = []
}
variable "ddos_protection_plan_id" {
  description = "The ID of the DDoS Protection Plan to associate with the VNet."
  type        = string
  default     = null
}

variable "subnets" {
  description = "A map of subnet configurations. Each subnet can have its own NSG rules."
  type = map(object({
    address_prefixes                              = list(string)
    service_endpoints                             = optional(list(string))
    private_endpoint_network_policies_enabled     = optional(string, "Disabled")
    private_link_service_network_policies_enabled = optional(bool, false)
    nsg_rules = optional(list(object({
      name                       = string
      priority                   = number
      direction                  = string
      access                     = string
      protocol                   = string
      source_port_range          = optional(string, "*")
      destination_port_ranges    = optional(list(string))
      source_address_prefix      = optional(string, "*")
      destination_address_prefix = optional(string, "*")
    })))
  }))
}

variable "tags" {
  description = "A map of tags to assign to the resources."
  type        = map(string)
  default     = {}
}
