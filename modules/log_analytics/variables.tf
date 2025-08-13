# modules/log_analytics/variables.tf
variable "name" {
  description = "Name of the Log Analytics workspace"
  type        = string
}

variable "location" {
  description = "Azure region where the workspace will be created"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "sku" {
  description = "Pricing tier for the Log Analytics workspace"
  type        = string
  default     = "PerGB2018"

  validation {
    condition = contains([
      "Free", "PerNode", "Premium", "Standard",
      "Standalone", "Unlimited", "CapacityReservation", "PerGB2018"
    ], var.sku)
    error_message = "SKU must be one of: Free, PerNode, Premium, Standard, Standalone, Unlimited, CapacityReservation, PerGB2018."
  }
}

variable "daily_quota_gb" {
  description = "Daily ingestion limit in GB. Set to -1 for no limit"
  type        = number
  default     = -1

  validation {
    condition     = var.daily_quota_gb == -1 || var.daily_quota_gb >= 0.023
    error_message = "Daily quota must be -1 (unlimited) or at least 0.023 GB."
  }
}

variable "retention_in_days" {
  description = "Log retention period in days"
  type        = number
  default     = 30

  validation {
    condition     = var.retention_in_days >= 30 && var.retention_in_days <= 730
    error_message = "Retention in days must be between 30 and 730 days."
  }
}

variable "solutions_to_install" {
  description = "A map of solutions to install on the workspace"
  type = map(object({
    publisher = string
    product   = string
  }))
  default = {}
}

variable "reservation_capacity_in_gb_per_day" {
  description = "Reservation capacity for CapacityReservation SKU"
  type        = number
  default     = null
}

variable "internet_ingestion_enabled" {
  description = "Should the Log Analytics Workspace support ingestion over the Public Internet"
  type        = bool
  default     = true
}

variable "internet_query_enabled" {
  description = "Should the Log Analytics Workspace support querying over the Public Internet"
  type        = bool
  default     = true
}

variable "local_authentication_disabled" {
  description = "Specifies if the log Analytics workspace should enforce authentication using Azure AD"
  type        = bool
  default     = false
}

variable "data_export_rules" {
  description = "A map of data export rules"
  type = map(object({
    destination_resource_id = string
    table_names             = list(string)
    enabled                 = optional(bool, true)
  }))
  default = {}
}

variable "linked_storage_accounts" {
  description = "A map of linked storage accounts"
  type = map(object({
    data_source_type   = string
    storage_account_id = string
  }))
  default = {}
}

variable "tags" {
  description = "Tags to apply to the Log Analytics workspace"
  type        = map(string)
  default     = {}
}
