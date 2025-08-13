# modules/api_management/variables.tf

# Basic Configuration
variable "name_prefix" {
  description = "Prefix for naming resources"
  type        = string
}


variable "location" {
  description = "Azure region where the API Management service will be created"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "publisher_name" {
  description = "The name of publisher/company"
  type        = string
}

variable "publisher_email" {
  description = "The email of publisher/company"
  type        = string
}

variable "sku_name" {
  description = "String consisting of two parts separated by an underscore. First part is tier (Developer, Basic, Standard, Premium, Consumption), second part is capacity"
  type        = string
  default     = "Developer_1"
  validation {
    condition     = can(regex("^(Developer|Basic|Standard|Premium|Consumption)_[0-9]+$", var.sku_name))
    error_message = "SKU name must be in format {tier}_{capacity}, e.g., Developer_1, Standard_1, Premium_1."
  }
}

# Network Configuration
variable "virtual_network_type" {
  description = "The type of virtual network you want to use (None, External, Internal)"
  type        = string
  default     = "None"
  validation {
    condition     = contains(["None", "External", "Internal"], var.virtual_network_type)
    error_message = "virtual_network_type must be one of: None, External, Internal."
  }
}

variable "subnet_id" {
  description = "The ID of the subnet that will be used for the API Management"
  type        = string
  default     = null
}

variable "public_ip_address_id" {
  description = "ID of a standard SKU IPv4 Public IP"
  type        = string
  default     = null
}

# Identity Configuration
variable "identity_type" {
  description = "The type of Managed Service Identity that should be configured on this API Management Service"
  type        = string
  default     = "SystemAssigned"
  validation {
    condition     = contains(["None", "SystemAssigned", "UserAssigned", "SystemAssigned, UserAssigned"], var.identity_type)
    error_message = "identity_type must be one of: None, SystemAssigned, UserAssigned, SystemAssigned, UserAssigned."
  }
}

variable "identity_ids" {
  description = "Specifies a list of User Assigned Managed Identity IDs to be assigned to this API Management service"
  type        = list(string)
  default     = []
}

# Security Configuration
variable "client_certificate_enabled" {
  description = "Enforce a client certificate to be presented on each request to the gateway?"
  type        = bool
  default     = false
}

variable "gateway_disabled" {
  description = "Disable the gateway in main region?"
  type        = bool
  default     = false
}

variable "min_api_version" {
  description = "The version which the control plane API calls to API Management service are limited with version equal to or newer than"
  type        = string
  default     = null
}

variable "notification_sender_email" {
  description = "Email address from which the notification will be sent"
  type        = string
  default     = null
}

variable "zones" {
  description = "Specifies a list of Availability Zones in which this API Management service should be located"
  type        = list(string)
  default     = null
}

# Additional Locations
variable "additional_locations" {
  description = "List of additional locations for the API Management service"
  type = list(object({
    location             = string
    capacity             = optional(number, 1)
    zones                = optional(list(string))
    public_ip_address_id = optional(string)
    subnet_id            = optional(string)
  }))
  default = []
}

# Protocol Configuration
variable "protocols" {
  description = "Protocol configuration"
  type = object({
    enable_http2 = optional(bool, false)
  })
  default = null
}

# Security Settings
variable "security" {
  description = "Security configuration"
  type = object({
    enable_backend_ssl30                                = optional(bool, false)
    enable_backend_tls10                                = optional(bool, false)
    enable_backend_tls11                                = optional(bool, false)
    enable_frontend_ssl30                               = optional(bool, false)
    enable_frontend_tls10                               = optional(bool, false)
    enable_frontend_tls11                               = optional(bool, false)
    tls_ecdhe_ecdsa_with_aes128_cbc_sha_ciphers_enabled = optional(bool, false)
    tls_ecdhe_ecdsa_with_aes256_cbc_sha_ciphers_enabled = optional(bool, false)
    tls_ecdhe_rsa_with_aes128_cbc_sha_ciphers_enabled   = optional(bool, false)
    tls_ecdhe_rsa_with_aes256_cbc_sha_ciphers_enabled   = optional(bool, false)
    tls_rsa_with_aes128_cbc_sha256_ciphers_enabled      = optional(bool, false)
    tls_rsa_with_aes128_cbc_sha_ciphers_enabled         = optional(bool, false)
    tls_rsa_with_aes128_gcm_sha256_ciphers_enabled      = optional(bool, true)
    tls_rsa_with_aes256_cbc_sha256_ciphers_enabled      = optional(bool, false)
    tls_rsa_with_aes256_cbc_sha_ciphers_enabled         = optional(bool, false)
    tls_rsa_with_aes256_gcm_sha384_ciphers_enabled      = optional(bool, true)
    triple_des_ciphers_enabled                          = optional(bool, false)
  })
  default = null
}

# Hostname Configuration
variable "hostname_configuration" {
  description = "Hostname configuration"
  type = object({
    management = optional(list(object({
      host_name                    = string
      key_vault_id                 = optional(string)
      certificate                  = optional(string)
      certificate_password         = optional(string)
      negotiate_client_certificate = optional(bool, false)
    })), [])
    portal = optional(list(object({
      host_name                    = string
      key_vault_id                 = optional(string)
      certificate                  = optional(string)
      certificate_password         = optional(string)
      negotiate_client_certificate = optional(bool, false)
    })), [])
    developer_portal = optional(list(object({
      host_name                    = string
      key_vault_id                 = optional(string)
      certificate                  = optional(string)
      certificate_password         = optional(string)
      negotiate_client_certificate = optional(bool, false)
    })), [])
    proxy = optional(list(object({
      default_ssl_binding          = optional(bool, false)
      host_name                    = string
      key_vault_id                 = optional(string)
      certificate                  = optional(string)
      certificate_password         = optional(string)
      negotiate_client_certificate = optional(bool, false)
    })), [])
    scm = optional(list(object({
      host_name                    = string
      key_vault_id                 = optional(string)
      certificate                  = optional(string)
      certificate_password         = optional(string)
      negotiate_client_certificate = optional(bool, false)
    })), [])
  })
  default = null
}

# Sign-in Configuration
variable "sign_in_enabled" {
  description = "Should anonymous users be redirected to the sign in page?"
  type        = bool
  default     = null
}

# Sign-up Configuration
variable "sign_up" {
  description = "Sign-up configuration"
  type = object({
    enabled = bool
    terms_of_service = optional(object({
      enabled          = bool
      consent_required = bool
      text             = optional(string)
    }))
  })
  default = null
}

# Policy Configuration
variable "policy" {
  description = "Policy configuration"
  type = object({
    xml_content = optional(string)
    xml_link    = optional(string)
  })
  default = null
}

# Named Values
variable "named_values" {
  description = "Map of named values to create"
  type = map(object({
    display_name = string
    value        = string
    secret       = optional(bool, false)
    tags         = optional(list(string), [])
  }))
  default = {}
}

# APIs Configuration
variable "apis" {
  description = "Map of APIs to create"
  type = map(object({
    display_name          = string
    path                  = string
    protocols             = list(string)
    revision              = optional(string, "1")
    description           = optional(string)
    service_url           = optional(string)
    soap_pass_through     = optional(bool, false)
    subscription_required = optional(bool, true)
    version               = optional(string)
    version_set_id        = optional(string)
    import = optional(object({
      content_format = string
      content_value  = string
      wsdl_selector = optional(object({
        service_name  = string
        endpoint_name = string
      }))
    }))
  }))
  default = {}
}

# Products Configuration
variable "products" {
  description = "Map of products to create"
  type = map(object({
    display_name          = string
    description           = optional(string)
    published             = optional(bool, true)
    subscription_required = optional(bool, true)
    approval_required     = optional(bool, false)
    subscriptions_limit   = optional(number)
    terms                 = optional(string)
  }))
  default = {}
}

# Private Endpoint Configuration
variable "enable_private_endpoint" {
  description = "Enable private endpoint for API Management"
  type        = bool
  default     = false
}

variable "private_endpoint_subnet_id" {
  description = "The ID of the subnet from which private IP addresses will be allocated for this Private Endpoint"
  type        = string
  default     = null
}

variable "private_dns_zone_ids" {
  description = "Specifies the list of Private DNS Zones to include within the private_dns_zone_group"
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "A map of tags to assign to the resources"
  type        = map(string)
  default     = {}
}
