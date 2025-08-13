# Root Configuration - Calling Modules

# ===================================================================
# Data Sources
# ===================================================================
data "azurerm_client_config" "current" {}

# Random string for unique resource naming
resource "random_string" "suffix" {
  length  = 8
  special = false
  upper   = false
}

locals {
  common_tags = merge(var.tags, {
    Environment = var.environment
    Project     = var.project_name
    ManagedBy   = "Terraform"
  })
  vnet_peering_pairs = {
    for pair in flatten([
      for vnet_key, vnet_value in var.vnets_config : [
        for peer_key in vnet_value.peer_with : {
          source_vnet_key      = vnet_key
          destination_vnet_key = peer_key
        }
      ]
    ]) : "${pair.source_vnet_key}-to-${pair.destination_vnet_key}" => pair
  }
}


# ===================================================================
# Resource Groups
# ===================================================================
module "resource_groups" {
  source   = "./modules/resource_group"
  for_each = var.resource_groups

  name_prefix  = each.key
  project_name = var.project_name
  environment  = var.environment
  location     = each.value.location != null ? each.value.location : var.location
  tags         = local.common_tags
  lock_level   = each.value.lock_level
}

# ===================================================================
# Networking
# ===================================================================

# Virtual Network
module "virtual_networks" {
  source   = "./modules/virtual_network"
  for_each = var.vnets_config

  name                = each.key
  resource_group_name = module.resource_groups[each.value.resource_group_key].name
  location            = module.resource_groups[each.value.resource_group_key].location

  address_space           = each.value.address_space
  subnets                 = each.value.subnets
  ddos_protection_plan_id = each.value.ddos_protection_plan_id
}

module "vnet_peering" {
  source   = "./modules/vnet_peering"
  for_each = local.vnet_peering_pairs

  peering_name = each.key

  resource_group_name  = module.resource_groups[var.vnets_config[each.value.source_vnet_key].resource_group_key].name
  virtual_network_name = module.virtual_networks[each.value.source_vnet_key].vnet_name

  remote_virtual_network_id = module.virtual_networks[each.value.destination_vnet_key].vnet_id
}

module "private_dns_zones" {
  source   = "./modules/private_dns_zone"
  for_each = var.private_dns_zone_configs

  resource_group_name = module.resource_groups[each.value.resource_group_key].name
  zone_names          = [each.key]

  virtual_networks_map = {
    for vnet_key in each.value.link_to_vnet_keys :
    vnet_key => module.virtual_networks[vnet_key].vnet_id
  }

  tags = local.common_tags
}


# ===================================================================
# Security - Key Vault
# ===================================================================

module "key_vault" {
  source = "./modules/key_vault"

  name      = "${var.project_name}-kv-${var.environment}"
  tenant_id = data.azurerm_client_config.current.tenant_id
  object_id = data.azurerm_client_config.current.object_id
  tags      = local.common_tags

  resource_group_name = module.resource_groups[var.keyvault_config.resource_group_key].name
  location            = module.resource_groups[var.keyvault_config.resource_group_key].location

  private_endpoint_subnet_id = module.virtual_networks[var.keyvault_config.vnet_key].subnet_ids[var.keyvault_config.subnet_key]
  private_dns_zone_vault_ids = [module.private_dns_zones[var.keyvault_config.private_dns_zone_vault_ids].zone_ids[var.keyvault_config.private_dns_zone_vault_ids]]
}

# ===================================================================
# Storage
# ===================================================================
module "storage_accounts" {
  source   = "./modules/storage_account"
  for_each = var.storage_accounts

  name                = "${each.key}${random_string.suffix.result}"
  resource_group_name = module.resource_groups[each.value.resource_group_key].name
  location            = module.resource_groups[each.value.resource_group_key].location
  tags                = local.common_tags

  account_tier                  = each.value.account_tier
  public_network_access_enabled = each.value.public_network_access_enabled

  account_replication_type        = each.value.account_replication_type
  enable_blob_delete_retention    = each.value.enable_blob_delete_retention
  blob_delete_retention_days      = each.value.blob_delete_retention_days
  container_delete_retention_days = each.value.container_delete_retention_days

  containers = each.value.containers
  fileshares = each.value.fileshares

  enable_private_endpoint    = each.value.enable_private_endpoint
  private_endpoint_subnet_id = module.virtual_networks[each.value.vnet_key].subnet_ids[each.value.subnet_key]
  private_dns_zone_blob_ids  = [module.private_dns_zones[each.value.private_dns_zone_blob_ids].zone_ids[each.value.private_dns_zone_blob_ids]]
  private_dns_zone_file_ids  = [module.private_dns_zones[each.value.private_dns_zone_file_ids].zone_ids[each.value.private_dns_zone_file_ids]]

  key_vault_id = module.key_vault.id
}



# ===================================================================
# Log Analytics Workspaces
# ===================================================================
module "log_analytics" {
  source   = "./modules/log_analytics"
  for_each = var.log_analytics_workspaces

  # Core configuration
  name                = each.key
  location            = module.resource_groups[each.value.resource_group_key].location
  resource_group_name = module.resource_groups[each.value.resource_group_key].name

  # SKU and capacity settings - use try() to provide defaults for optional fields
  sku               = try(each.value.sku, "PerGB2018")
  daily_quota_gb    = try(each.value.daily_quota_gb, -1)
  retention_in_days = try(each.value.retention_in_days, 30)

  # Solutions to install
  solutions_to_install = try(each.value.solutions_to_install, {})

  # Advanced settings - use try() for optional fields
  reservation_capacity_in_gb_per_day = try(each.value.reservation_capacity_in_gb_per_day, null)
  internet_ingestion_enabled         = try(each.value.internet_ingestion_enabled, true)
  internet_query_enabled             = try(each.value.internet_query_enabled, true)
  local_authentication_disabled      = try(each.value.local_authentication_disabled, false)

  # Data export settings - use try() for optional fields
  data_export_rules = try(each.value.data_export_rules, {})

  # Linked services - use try() for optional fields
  linked_storage_accounts = try(each.value.linked_storage_accounts, {})

  # Tags - merge common tags with workspace-specific tags
  tags = merge(local.common_tags, try(each.value.tags, {}))
}

# ===================================================================
# Azure Kubernetes
# ===================================================================

module "aks" {
  count = var.aks_config.enabled ? 1 : 0

  source = "./modules/aks"

  # Basic configuration
  name_prefix         = var.aks_config.name_prefix
  resource_group_name = module.resource_groups[var.aks_config.resource_group_key].name
  location            = module.resource_groups[var.aks_config.resource_group_key].location

  # Networking
  vnet_id                 = module.virtual_networks[var.aks_config.vnet_key].vnet_id
  subnet_id               = module.virtual_networks[var.aks_config.vnet_key].subnet_ids[var.aks_config.subnet_key]
  private_cluster_enabled = var.aks_config.private_cluster_enabled

  # Kubernetes version
  kubernetes_version = var.aks_config.kubernetes_version

  # RBAC
  azure_rbac_enabled     = var.aks_config.azure_rbac_enabled
  admin_group_object_ids = var.aks_config.admin_group_object_ids

  # Monitoring
  log_analytics_workspace_id      = module.log_analytics[var.aks_config.log_analytics_key].id
  enable_azure_managed_prometheus = var.aks_config.enable_azure_managed_prometheus

  # Keyvault
  aks_keyvault_enabled = var.aks_config.aks_keyvault_enabled
  key_vault_id         = module.key_vault.id

  default_node_pool     = var.aks_config.default_node_pool
  additional_node_pools = var.aks_config.additional_node_pools

  tags = local.common_tags
}

# ===================================================================
# Azure Container Registry
# ===================================================================
module "container_registry" {
  source   = "./modules/container_registry"
  for_each = var.acr_config

  name_prefix         = each.key
  location            = module.resource_groups[each.value.resource_group_key].location
  resource_group_name = module.resource_groups[each.value.resource_group_key].name
  sku                 = each.value.sku

  private_endpoint_subnet_id = module.virtual_networks[each.value.vnet_key].subnet_ids[each.value.subnet_key]
  private_dns_zone_id        = module.private_dns_zones[each.value.private_dns_zone_id].zone_ids[each.value.private_dns_zone_id]
  enable_private_endpoint    = each.value.enable_private_endpoint

  acr_pull_principal_ids = each.value.acr_pull_principal_ids
  acr_push_principal_ids = each.value.acr_push_principal_ids

  georeplication_locations = each.value.georeplication_locations

  tags = local.common_tags
}

resource "azurerm_role_assignment" "aks_acr_pull" {
  for_each = toset(var.aks_config.attach_acrs)

  scope                = module.container_registry[each.key].id
  role_definition_name = "AcrPull"
  principal_id         = module.aks[0].identity[0].principal_id
}


# ----------------------------------------
# API Management Module
# ----------------------------------------
module "api_management" {
  count = var.api_management_config.enabled ? 1 : 0

  source = "./modules/api_management"

  # Core Configuration
  name_prefix         = var.api_management_config.name_prefix
  location            = var.location
  resource_group_name = module.resource_groups["sharedservices"].name
  publisher_name      = var.api_management_config.publisher_name
  publisher_email     = var.api_management_config.publisher_email
  sku_name            = var.api_management_config.sku_name

  # Network Configuration
  virtual_network_type = var.api_management_config.virtual_network_type
  subnet_id            = var.api_management_config.virtual_network_type != "None" ? module.virtual_networks["share-vnet"].subnet_ids[var.api_management_config.subnet_key] : null
  public_ip_address_id = var.api_management_config.public_ip_address_id

  # Identity
  identity_type = var.api_management_config.identity_type
  identity_ids  = var.api_management_config.identity_ids

  # Security Configuration
  client_certificate_enabled = var.api_management_config.client_certificate_enabled
  gateway_disabled           = var.api_management_config.gateway_disabled
  min_api_version            = var.api_management_config.min_api_version
  notification_sender_email  = var.api_management_config.notification_sender_email
  zones                      = var.api_management_config.zones

  # Additional Locations
  additional_locations = [
    for loc in var.api_management_config.additional_locations : {
      location             = loc.location
      capacity             = loc.capacity
      zones                = loc.zones
      public_ip_address_id = loc.public_ip_address_id
      subnet_id            = loc.subnet_key != null ? module.virtual_networks[loc.vnet_key].subnet_ids[loc.subnet_key] : null
    }
  ]

  # Protocol and Security
  protocols = var.api_management_config.protocols
  security  = var.api_management_config.security

  # Hostname Configuration
  hostname_configuration = var.api_management_config.hostname_configuration

  # Sign-in and Sign-up
  sign_in_enabled = var.api_management_config.sign_in_enabled
  sign_up         = var.api_management_config.sign_up

  # Policy Configuration
  policy = var.api_management_config.policy

  # APIs, Products, and Named Values
  named_values = var.api_management_config.named_values
  apis         = var.api_management_config.apis
  products     = var.api_management_config.products

  # Private Endpoint Configuration
  enable_private_endpoint    = var.api_management_config.enable_private_endpoint
  private_endpoint_subnet_id = var.api_management_config.enable_private_endpoint ? module.virtual_networks["share-vnet"].subnet_ids[var.api_management_config.private_endpoint_subnet_key] : null
  private_dns_zone_ids       = var.api_management_config.enable_private_endpoint ? [for key in var.api_management_config.private_dns_zone_keys : module.private_dns_zones[key].id] : []

  tags = local.common_tags
}
