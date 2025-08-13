variable "name" {
  type        = string
  description = "The name of the Network Security Group."
}

variable "location" {
  type        = string
  description = "The Azure region where the Network Security Group will be created."
}

variable "resource_group_name" {
  type        = string
  description = "The name of the resource group in which to create the Network Security Group."
}

variable "tags" {
  type        = map(string)
  description = "A map of tags to assign to the resource."
  default     = {}
}

variable "rules" {
  type = list(object({
    name                       = string
    priority                   = number
    direction                  = string
    access                     = string
    protocol                   = string
    source_port_range          = optional(string, "*")
    destination_port_ranges    = optional(list(string))
    source_address_prefix      = optional(string, "*")
    destination_address_prefix = optional(string, "*")
  }))
  description = "A list of security rules to apply to the NSG. `destination_port_ranges` expects a list of strings (e.g., [\"80\", \"443\", \"8080-8090\"])"
  default     = []

  validation {
    condition = alltrue([
      for rule in var.rules : contains(["Inbound", "Outbound"], rule.direction) && contains(["Allow", "Deny"], rule.access)
    ])
    error_message = "Invalid rule definition. 'direction' must be 'Inbound' or 'Outbound', and 'access' must be 'Allow' or 'Deny'."
  }

  validation {
    condition = alltrue([
      for rule in var.rules : rule.priority >= 100 && rule.priority <= 4096
    ])
    error_message = "Rule priority must be between 100 and 4096."
  }
}
