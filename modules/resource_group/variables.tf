# modules/resource_group/variables.tf
variable "project_name" {
  description = "The name of the project (e.g., 'my-app')."
  type        = string
}

variable "environment" {
  description = "The name of the deployment environment (e.g., 'sit', 'prod')."
  type        = string
}

variable "name_prefix" {
  description = "Optional prefix for all resource names, e.g., a business unit or company code like 'bu1'."
  type        = string
  default     = ""
}

variable "location" {
  description = "The Azure region where the Resource Group will be created."
  type        = string
}

variable "tags" {
  description = "A map of tags to assign to the Resource Group."
  type        = map(string)
  default     = {}
}

variable "lock_level" {
  description = "The level of the management lock. Valid values are 'CanNotDelete' or 'ReadOnly'. Leave empty to not create a lock."
  type        = string
  default     = ""

  validation {
    condition     = var.lock_level == "" || contains(["CanNotDelete", "ReadOnly"], var.lock_level)
    error_message = "The lock_level must be one of 'CanNotDelete', 'ReadOnly', or an empty string."
  }
}

variable "lock_notes" {
  description = "Optional notes to describe the management lock."
  type        = string
  default     = ""
}
