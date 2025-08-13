# variables.tf
# ===================================================================
# 1. General Settings
# ===================================================================

variable "project_name" {
  description = "The short name of the project, used for naming resources (e.g., 'myapp')."
  type        = string
}

variable "environment" {
  description = "The name of the deployment environment (e.g., 'sit', 'uat', 'prod')."
  type        = string
}

variable "location" {
  description = "The primary Azure region for the deployment."
  type        = string
}

variable "tags" {
  description = "A map of common tags to apply to all resources."
  type        = map(string)
  default     = {}
}

# ===================================================================
# 2. Foundational Infrastructure
# ===================================================================

variable "resource_groups" {
  description = "A map of Resource Groups to create for the project. The map key is the logical name (e.g., 'networking')."
  type = map(object({
    location   = optional(string)
    lock_level = optional(string, "")
  }))
  default = {}
}

variable "vnets_config" {
  description = "Configuration for all virtual networks, subnets, and their NSG rules."
  type = map(object({
    resource_group_key      = string
    address_space           = list(string)
    dns_servers             = optional(list(string), [])
    ddos_protection_plan_id = optional(string, null)
    peer_with               = optional(list(string), [])
    tags                    = optional(map(string), {})

    subnets = map(object({
      address_prefixes                              = list(string)
      service_endpoints                             = optional(list(string), [])
      private_endpoint_network_policies_enabled     = optional(string, "Disabled")
      private_link_service_network_policies_enabled = optional(bool, false)

      # Enhanced NSG rules configuration matching module expectations
      nsg_rules = optional(list(object({
        name                         = string
        priority                     = number
        direction                    = string
        access                       = string
        protocol                     = string
        source_port_range            = optional(string, "*")
        destination_port_range       = optional(string)
        source_address_prefix        = optional(string, "*")
        destination_address_prefix   = optional(string, "*")
        source_port_ranges           = optional(list(string))
        destination_port_ranges      = optional(list(string))
        source_address_prefixes      = optional(list(string))
        destination_address_prefixes = optional(list(string))

        # Additional NSG rule properties for comprehensive configuration
        source_application_security_group_ids      = optional(list(string))
        destination_application_security_group_ids = optional(list(string))
        description                                = optional(string)
      })), [])

      # Subnet delegation configuration
      delegations = optional(list(object({
        name = string
        service_delegation = object({
          name    = string
          actions = optional(list(string))
        })
      })), [])

      # Route table association
      route_table_id = optional(string)

      # Network security group association (if external NSG is used)
      network_security_group_id = optional(string)

      # NAT Gateway association
      nat_gateway_id = optional(string)
    }))
  }))

  # Validation for VNet address spaces
  validation {
    condition = alltrue([
      for vnet_key, vnet_config in var.vnets_config :
      length(vnet_config.address_space) > 0
    ])
    error_message = "Each VNet must have at least one address space defined."
  }

  # Validation for subnet address prefixes
  validation {
    condition = alltrue(flatten([
      for vnet_key, vnet_config in var.vnets_config : [
        for subnet_key, subnet_config in vnet_config.subnets :
        length(subnet_config.address_prefixes) > 0
      ]
    ]))
    error_message = "Each subnet must have at least one address prefix defined."
  }

  #   # Validation for NSG rule priorities (must be unique within subnet)
  #   validation {
  #     condition = alltrue(flatten([
  #       for vnet_key, vnet_config in var.vnets_config : [
  #         for subnet_key, subnet_config in vnet_config.subnets : [
  #           length(subnet_config.nsg_rules) == length(distinct([
  #             for rule in subnet_config.nsg_rules : rule.priority
  #           ]))
  #         ]
  #       ]
  #     ]))
  #     error_message = "NSG rule priorities must be unique within each subnet."
  #   }

  # Validation for NSG rule priorities range (100-4096)
  validation {
    condition = alltrue(flatten([
      for vnet_key, vnet_config in var.vnets_config : [
        for subnet_key, subnet_config in vnet_config.subnets : [
          for rule in subnet_config.nsg_rules :
          rule.priority >= 100 && rule.priority <= 4096
        ]
      ]
    ]))
    error_message = "NSG rule priorities must be between 100 and 4096."
  }

  # Validation for NSG rule direction
  validation {
    condition = alltrue(flatten([
      for vnet_key, vnet_config in var.vnets_config : [
        for subnet_key, subnet_config in vnet_config.subnets : [
          for rule in subnet_config.nsg_rules :
          contains(["Inbound", "Outbound"], rule.direction)
        ]
      ]
    ]))
    error_message = "NSG rule direction must be either 'Inbound' or 'Outbound'."
  }

  # Validation for NSG rule access
  validation {
    condition = alltrue(flatten([
      for vnet_key, vnet_config in var.vnets_config : [
        for subnet_key, subnet_config in vnet_config.subnets : [
          for rule in subnet_config.nsg_rules :
          contains(["Allow", "Deny"], rule.access)
        ]
      ]
    ]))
    error_message = "NSG rule access must be either 'Allow' or 'Deny'."
  }

  # Validation for NSG rule protocol
  validation {
    condition = alltrue(flatten([
      for vnet_key, vnet_config in var.vnets_config : [
        for subnet_key, subnet_config in vnet_config.subnets : [
          for rule in subnet_config.nsg_rules :
          contains(["Tcp", "Udp", "Icmp", "Esp", "Ah", "*"], rule.protocol)
        ]
      ]
    ]))
    error_message = "NSG rule protocol must be one of: Tcp, Udp, Icmp, Esp, Ah, or *."
  }

  # Validation for private endpoint network policies
  validation {
    condition = alltrue(flatten([
      for vnet_key, vnet_config in var.vnets_config : [
        for subnet_key, subnet_config in vnet_config.subnets :
        contains(["Enabled", "Disabled"], subnet_config.private_endpoint_network_policies_enabled)
      ]
    ]))
    error_message = "private_endpoint_network_policies_enabled must be either 'Enabled' or 'Disabled'."
  }

  # Validation for peering (cannot peer with itself)
  validation {
    condition = alltrue([
      for vnet_key, vnet_config in var.vnets_config :
      !contains(vnet_config.peer_with, vnet_key)
    ])
    error_message = "VNet cannot peer with itself."
  }
}


variable "private_dns_zone_configs" {
  description = "A map of Private DNS Zones to create, where each zone specifies which VNet keys it should be linked to."
  type = map(object({
    resource_group_key = string
    link_to_vnet_keys  = list(string)
  }))
  default = {}
}

# ===================================================================
# 3. Security
# ===================================================================

variable "keyvault_config" {
  description = "Configuration for Key Vault, including networking context and administrative access."
  type = object({
    resource_group_key         = string
    vnet_key                   = string
    subnet_key                 = string
    private_dns_zone_vault_ids = string
    sku_name                   = optional(string, "standard")
    tenant_id                  = optional(string, null)
    secrets                    = optional(map(string), {})
    enable_private_endpoint    = optional(bool, true)
    tags                       = optional(map(string), {})

    # Advanced configurations
    enabled_for_deployment          = optional(bool, false)
    enabled_for_disk_encryption     = optional(bool, false)
    enabled_for_template_deployment = optional(bool, false)
    enable_rbac_authorization       = optional(bool, false)
    purge_protection_enabled        = optional(bool, false)
    soft_delete_retention_days      = optional(number, 90)

    # Network access rules
    public_network_access_enabled = optional(bool, false)
    network_acls = optional(object({
      default_action             = optional(string, "Deny")
      bypass                     = optional(string, "AzureServices")
      ip_rules                   = optional(list(string), [])
      virtual_network_subnet_ids = optional(list(string), [])
      }), {
      default_action = "Deny"
      bypass         = "AzureServices"
    })

    # Access policies for additional users/services (beyond admin)
    access_policies = optional(list(object({
      tenant_id               = string
      object_id               = string
      key_permissions         = optional(list(string), [])
      secret_permissions      = optional(list(string), [])
      certificate_permissions = optional(list(string), [])
      storage_permissions     = optional(list(string), [])
    })), [])
  })

  validation {
    condition     = contains(["standard", "premium"], var.keyvault_config.sku_name)
    error_message = "SKU name must be either 'standard' or 'premium'."
  }

  validation {
    condition = (
      var.keyvault_config.soft_delete_retention_days >= 7 &&
      var.keyvault_config.soft_delete_retention_days <= 90
    )
    error_message = "Soft delete retention days must be between 7 and 90."
  }

  validation {
    condition = (
      var.keyvault_config.enable_private_endpoint == false ||
      (var.keyvault_config.enable_private_endpoint == true && var.keyvault_config.subnet_key != null)
    )
    error_message = "subnet_key must be provided when enable_private_endpoint is true."
  }

  validation {
    condition = (
      var.keyvault_config.public_network_access_enabled == true ||
      var.keyvault_config.enable_private_endpoint == true
    )
    error_message = "Either public_network_access_enabled must be true or enable_private_endpoint must be true (Key Vault must be accessible)."
  }

  validation {
    condition = alltrue([
      for policy in var.keyvault_config.access_policies :
      length(policy.key_permissions) > 0 ||
      length(policy.secret_permissions) > 0 ||
      length(policy.certificate_permissions) > 0 ||
      length(policy.storage_permissions) > 0
    ])
    error_message = "Each access policy must have at least one permission type defined."
  }

  sensitive = true
}

# ===================================================================
# Storage
# ===================================================================

variable "storage_accounts" {
  description = "A map of Storage Account configurations to deploy."
  type = map(object({
    resource_group_key              = string
    account_tier                    = optional(string, "Standard")
    account_replication_type        = optional(string, "LRS")
    public_network_access_enabled   = optional(bool, false)
    enable_blob_delete_retention    = optional(bool, true)
    blob_delete_retention_days      = optional(number, 7)
    container_delete_retention_days = optional(number, 7)
    containers                      = optional(list(string), [])
    fileshares                      = optional(list(string), [])
    enable_private_endpoint         = optional(bool, false)
    vnet_key                        = optional(string)
    subnet_key                      = optional(string)
    private_dns_zone_blob_ids       = optional(string)
    private_dns_zone_file_ids       = optional(string)
    network_rules = optional(object({
      default_action             = string
      bypass                     = optional(list(string), ["AzureServices"])
      ip_rules                   = optional(list(string), [])
      virtual_network_subnet_ids = optional(list(string), [])
      }), {
      default_action = "Allow"
      bypass         = ["AzureServices"]
    })
    key_vault_id = optional(string, null)
    tags         = optional(map(string), {})
  }))
  default = {}

  validation {
    condition = alltrue([
      for k, v in var.storage_accounts : contains(["Standard", "Premium"], v.account_tier)
    ])
    error_message = "Account tier must be either Standard or Premium for all storage accounts."
  }

  validation {
    condition = alltrue([
      for k, v in var.storage_accounts : contains(["LRS", "GRS", "RAGRS", "ZRS", "GZRS", "RAGZRS"], v.account_replication_type)
    ])
    error_message = "Account replication type must be one of: LRS, GRS, RAGRS, ZRS, GZRS, RAGZRS for all storage accounts."
  }

  validation {
    condition = alltrue([
      for k, v in var.storage_accounts : v.blob_delete_retention_days >= 1 && v.blob_delete_retention_days <= 365
    ])
    error_message = "Blob delete retention days must be between 1 and 365 for all storage accounts."
  }

  validation {
    condition = alltrue([
      for k, v in var.storage_accounts : v.container_delete_retention_days >= 1 && v.container_delete_retention_days <= 365
    ])
    error_message = "Container delete retention days must be between 1 and 365 for all storage accounts."
  }

  validation {
    condition = alltrue([
      for k, v in var.storage_accounts :
      v.enable_private_endpoint == false || (v.enable_private_endpoint == true && v.vnet_key != null && v.subnet_key != null)
    ])
    error_message = "private_endpoint_subnet_id must be provided when enable_private_endpoint is true."
  }
}

# ===================================================================
# 7. Monitoring
# ===================================================================

variable "log_analytics_workspaces" {
  description = "A map of Log Analytics workspaces to create."
  type = map(object({
    resource_group_key = string

    # SKU and capacity settings
    sku               = optional(string, "PerGB2018")
    daily_quota_gb    = optional(number, -1)
    retention_in_days = optional(number, 30)

    # Solutions to install
    solutions_to_install = optional(map(object({
      publisher = string
      product   = string
    })), {})

    # Advanced settings (optional)
    reservation_capacity_in_gb_per_day = optional(number, null)
    internet_ingestion_enabled         = optional(bool, true)
    internet_query_enabled             = optional(bool, true)
    local_authentication_disabled      = optional(bool, false)

    # Data export settings (optional)
    data_export_rules = optional(map(object({
      destination_resource_id = string
      table_names             = list(string)
      enabled                 = optional(bool, true)
    })), {})

    # Linked services (optional)
    linked_storage_accounts = optional(map(object({
      data_source_type   = string
      storage_account_id = string
    })), {})
  }))
  default = {}

  validation {
    condition = alltrue([
      for k, v in var.log_analytics_workspaces : contains(["Free", "PerNode", "Premium", "Standard", "Standalone", "Unlimited", "CapacityReservation", "PerGB2018"], v.sku)
    ])
    error_message = "SKU must be one of: Free, PerNode, Premium, Standard, Standalone, Unlimited, CapacityReservation, PerGB2018."
  }

  validation {
    condition = alltrue([
      for k, v in var.log_analytics_workspaces : v.retention_in_days >= 30 && v.retention_in_days <= 730
    ])
    error_message = "Retention in days must be between 30 and 730 days."
  }

  validation {
    condition = alltrue([
      for k, v in var.log_analytics_workspaces : v.daily_quota_gb == -1 || v.daily_quota_gb >= 0.023
    ])
    error_message = "Daily quota must be -1 (unlimited) or at least 0.023 GB."
  }
}


variable "aks_config" {
  description = "Configuration object for the AKS cluster."
  type = object({
    enabled                         = bool
    name_prefix                     = string
    kubernetes_version              = string
    resource_group_key              = string
    vnet_key                        = string
    subnet_key                      = string
    log_analytics_key               = optional(string)
    private_cluster_enabled         = bool
    azure_rbac_enabled              = bool
    aks_keyvault_enabled            = bool
    admin_group_object_ids          = list(string)
    attach_acrs                     = list(string)
    enable_azure_managed_prometheus = optional(bool, false)
    default_node_pool = object({
      name       = string
      vm_size    = string
      node_count = number
      # Add all the attributes you want to control from your .tfvars
      availability_zones  = optional(list(string), ["1", "2", "3"])
      enable_auto_scaling = optional(bool, true)
      min_count           = optional(number, 1)
      max_count           = optional(number, 3)
      os_disk_size_gb     = optional(number, 128)
    })

    additional_node_pools = optional(map(object({
      vm_size             = string
      node_count          = number
      availability_zones  = optional(list(string), ["1", "2", "3"])
      enable_auto_scaling = optional(bool, true)
      min_count           = optional(number, 1)
      max_count           = optional(number, 5)
      os_disk_size_gb     = optional(number, 128)
      node_labels         = optional(map(string), {})
      node_taints         = optional(list(string), [])
    })), {})
  })
}


variable "acr_config" {
  type = map(object({
    resource_group_key            = string
    sku                           = optional(string, "Premium")
    public_network_access_enabled = optional(bool, false)
    acr_pull_principal_ids        = optional(list(string), [])
    acr_push_principal_ids        = optional(list(string), [])
    georeplication_locations      = optional(list(string), [])
    enable_private_endpoint       = bool
    vnet_key                      = optional(string)
    subnet_key                    = optional(string)
    private_dns_zone_id           = optional(string)
  }))
}


# ----------------------------------------
# API Management Module Variables
# ----------------------------------------
variable "api_management_config" {
  description = "Configuration for the API Management module."
  type = object({
    enabled                    = bool
    name_prefix                = string
    publisher_name             = string
    publisher_email            = string
    sku_name                   = optional(string)
    virtual_network_type       = optional(string)
    subnet_key                 = optional(string)
    public_ip_address_id       = optional(string)
    identity_type              = optional(string)
    identity_ids               = optional(list(string))
    client_certificate_enabled = optional(bool)
    gateway_disabled           = optional(bool)
    min_api_version            = optional(string)
    notification_sender_email  = optional(string)
    zones                      = optional(list(string))
    additional_locations = optional(list(object({
      location             = string
      capacity             = optional(number)
      zones                = optional(list(string))
      public_ip_address_id = optional(string)
      subnet_key           = optional(string)
    })))
    protocols = optional(object({ enable_http2 = optional(bool) }))
    security = optional(object({
      enable_backend_ssl30                                = optional(bool)
      enable_backend_tls10                                = optional(bool)
      enable_backend_tls11                                = optional(bool)
      enable_frontend_ssl30                               = optional(bool)
      enable_frontend_tls10                               = optional(bool)
      enable_frontend_tls11                               = optional(bool)
      tls_ecdhe_ecdsa_with_aes128_cbc_sha_ciphers_enabled = optional(bool)
      tls_ecdhe_ecdsa_with_aes256_cbc_sha_ciphers_enabled = optional(bool)
      tls_ecdhe_rsa_with_aes128_cbc_sha_ciphers_enabled   = optional(bool)
      tls_ecdhe_rsa_with_aes256_cbc_sha_ciphers_enabled   = optional(bool)
      tls_rsa_with_aes128_cbc_sha256_ciphers_enabled      = optional(bool)
      tls_rsa_with_aes128_cbc_sha_ciphers_enabled         = optional(bool)
      tls_rsa_with_aes128_gcm_sha256_ciphers_enabled      = optional(bool)
      tls_rsa_with_aes256_cbc_sha256_ciphers_enabled      = optional(bool)
      tls_rsa_with_aes256_cbc_sha_ciphers_enabled         = optional(bool)
      tls_rsa_with_aes256_gcm_sha384_ciphers_enabled      = optional(bool)
      triple_des_ciphers_enabled                          = optional(bool)
    }))
    hostname_configuration = optional(object({
      management = optional(list(object({
        host_name                    = string
        key_vault_id                 = optional(string)
        certificate                  = optional(string)
        certificate_password         = optional(string)
        negotiate_client_certificate = optional(bool)
      })))
      portal = optional(list(object({
        host_name                    = string
        key_vault_id                 = optional(string)
        certificate                  = optional(string)
        certificate_password         = optional(string)
        negotiate_client_certificate = optional(bool)
      })))
      developer_portal = optional(list(object({
        host_name                    = string
        key_vault_id                 = optional(string)
        certificate                  = optional(string)
        certificate_password         = optional(string)
        negotiate_client_certificate = optional(bool)
      })))
      proxy = optional(list(object({
        default_ssl_binding          = optional(bool)
        host_name                    = string
        key_vault_id                 = optional(string)
        certificate                  = optional(string)
        certificate_password         = optional(string)
        negotiate_client_certificate = optional(bool)
      })))
      scm = optional(list(object({
        host_name                    = string
        key_vault_id                 = optional(string)
        certificate                  = optional(string)
        certificate_password         = optional(string)
        negotiate_client_certificate = optional(bool)
      })))
    }))
    sign_in_enabled = optional(bool)
    sign_up = optional(object({
      enabled = bool
      terms_of_service = optional(object({
        enabled          = bool
        consent_required = bool
        text             = optional(string)
      }))
    }))
    policy = optional(object({
      xml_content = optional(string)
      xml_link    = optional(string)
    }))
    named_values = optional(map(object({
      display_name = string
      value        = string
      secret       = optional(bool)
      tags         = optional(list(string))
    })))
    apis = optional(map(object({
      display_name          = string
      path                  = string
      protocols             = list(string)
      revision              = optional(string)
      description           = optional(string)
      service_url           = optional(string)
      soap_pass_through     = optional(bool)
      subscription_required = optional(bool)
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
    })))
    products = optional(map(object({
      display_name          = string
      description           = optional(string)
      published             = optional(bool)
      subscription_required = optional(bool)
      approval_required     = optional(bool)
      subscriptions_limit   = optional(number)
      terms                 = optional(string)
    })))
    enable_private_endpoint     = bool
    private_endpoint_subnet_key = optional(string)
    private_dns_zone_keys       = optional(list(string))
  })
}
