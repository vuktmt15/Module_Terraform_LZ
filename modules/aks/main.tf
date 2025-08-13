# modules/aks/main.tf

# Random string for unique naming
resource "random_string" "aks_suffix" {
  length  = 4
  special = false
  upper   = false
}

# Local values
locals {
  aks_name = "${var.name_prefix}-aks-${random_string.aks_suffix.result}"
}

# Azure Kubernetes Service
resource "azurerm_kubernetes_cluster" "main" {
  name                = local.aks_name
  location            = var.location
  resource_group_name = var.resource_group_name
  dns_prefix          = var.dns_prefix != "" ? var.dns_prefix : replace(local.aks_name, "-", "")

  kubernetes_version        = var.kubernetes_version
  private_cluster_enabled   = var.private_cluster_enabled
  automatic_upgrade_channel = var.automatic_channel_upgrade
  sku_tier                  = var.sku_tier

  # Network Profile
  network_profile {
    network_plugin    = var.network_plugin
    network_policy    = var.network_policy
    dns_service_ip    = var.dns_service_ip
    service_cidr      = var.service_cidr
    load_balancer_sku = var.load_balancer_sku
    outbound_type     = var.outbound_type
  }

  # Default Node Pool
  default_node_pool {
    name                   = var.default_node_pool.name
    node_count             = var.default_node_pool.node_count
    vm_size                = var.default_node_pool.vm_size
    type                   = var.default_node_pool.type
    zones                  = var.default_node_pool.availability_zones
    auto_scaling_enabled   = var.default_node_pool.enable_auto_scaling
    min_count              = var.default_node_pool.enable_auto_scaling ? var.default_node_pool.min_count : null
    max_count              = var.default_node_pool.enable_auto_scaling ? var.default_node_pool.max_count : null
    max_pods               = var.default_node_pool.max_pods
    os_disk_size_gb        = var.default_node_pool.os_disk_size_gb
    os_disk_type           = var.default_node_pool.os_disk_type
    vnet_subnet_id         = var.subnet_id
    node_public_ip_enabled = var.default_node_pool.enable_node_public_ip
    orchestrator_version   = var.default_node_pool.orchestrator_version

    # Node labels
    node_labels = var.default_node_pool.node_labels

    upgrade_settings {
      max_surge = var.default_node_pool.max_surge
    }
  }

  # Identity
  identity {
    type         = var.identity_type
    identity_ids = var.identity_type == "UserAssigned" ? var.identity_ids : null
  }

  # Azure Active Directory Integration
  dynamic "azure_active_directory_role_based_access_control" {
    for_each = var.azure_rbac_enabled ? [1] : []
    content {
      tenant_id              = var.tenant_id
      admin_group_object_ids = var.admin_group_object_ids
      azure_rbac_enabled     = var.azure_rbac_enabled
    }
  }

  # OMS Agent (Log Analytics Integration)
  dynamic "oms_agent" {
    for_each = var.log_analytics_workspace_id != null ? [1] : []
    content {
      log_analytics_workspace_id      = var.log_analytics_workspace_id
      msi_auth_for_monitoring_enabled = var.msi_auth_for_monitoring_enabled
    }
  }

  # Monitor Profile - Fixed to use correct block name
  dynamic "monitor_metrics" {
    for_each = var.enable_azure_managed_prometheus ? [1] : []
    content {
      annotations_allowed = null
      labels_allowed      = null
    }
  }

  # Azure Policy Add-on - Fixed to use correct attribute
  azure_policy_enabled = var.azure_policy_enabled

  # HTTP Application Routing
  http_application_routing_enabled = var.http_application_routing_enabled

  # Key Vault Secrets Provider
  dynamic "key_vault_secrets_provider" {
    for_each = var.key_vault_secrets_provider_enabled ? [1] : []
    content {
      secret_rotation_enabled  = var.secret_rotation_enabled
      secret_rotation_interval = var.secret_rotation_interval
    }
  }

  # Auto Scaler Profile
  dynamic "auto_scaler_profile" {
    for_each = var.auto_scaler_profile_enabled ? [1] : []
    content {
      balance_similar_node_groups      = var.auto_scaler_profile.balance_similar_node_groups
      expander                         = var.auto_scaler_profile.expander
      max_graceful_termination_sec     = var.auto_scaler_profile.max_graceful_termination_sec
      max_node_provisioning_time       = var.auto_scaler_profile.max_node_provisioning_time
      max_unready_nodes                = var.auto_scaler_profile.max_unready_nodes
      max_unready_percentage           = var.auto_scaler_profile.max_unready_percentage
      new_pod_scale_up_delay           = var.auto_scaler_profile.new_pod_scale_up_delay
      scale_down_delay_after_add       = var.auto_scaler_profile.scale_down_delay_after_add
      scale_down_delay_after_delete    = var.auto_scaler_profile.scale_down_delay_after_delete
      scale_down_delay_after_failure   = var.auto_scaler_profile.scale_down_delay_after_failure
      scan_interval                    = var.auto_scaler_profile.scan_interval
      scale_down_unneeded              = var.auto_scaler_profile.scale_down_unneeded
      scale_down_unready               = var.auto_scaler_profile.scale_down_unready
      scale_down_utilization_threshold = var.auto_scaler_profile.scale_down_utilization_threshold
      empty_bulk_delete_max            = var.auto_scaler_profile.empty_bulk_delete_max
      skip_nodes_with_local_storage    = var.auto_scaler_profile.skip_nodes_with_local_storage
      skip_nodes_with_system_pods      = var.auto_scaler_profile.skip_nodes_with_system_pods
    }
  }

  # Workload Identity - Fixed to use correct attribute
  workload_identity_enabled = var.workload_identity_enabled

  # OIDC Issuer - Fixed to use correct attribute
  oidc_issuer_enabled = var.oidc_issuer_enabled

  # Maintenance Window
  dynamic "maintenance_window" {
    for_each = var.maintenance_window != null ? [1] : []
    content {
      dynamic "allowed" {
        for_each = var.maintenance_window.allowed
        content {
          day   = allowed.value.day
          hours = allowed.value.hours
        }
      }
      dynamic "not_allowed" {
        for_each = var.maintenance_window.not_allowed
        content {
          end   = not_allowed.value.end
          start = not_allowed.value.start
        }
      }
    }
  }

  tags = var.tags
}


# Additional Node Pools
resource "azurerm_kubernetes_cluster_node_pool" "additional" {
  for_each = var.additional_node_pools

  name                  = each.key
  kubernetes_cluster_id = azurerm_kubernetes_cluster.main.id
  vm_size               = each.value.vm_size
  node_count            = each.value.node_count
  zones                 = each.value.availability_zones
  auto_scaling_enabled  = each.value.enable_auto_scaling
  min_count             = each.value.enable_auto_scaling ? each.value.min_count : null
  max_count             = each.value.enable_auto_scaling ? each.value.max_count : null
  max_pods              = each.value.max_pods
  os_disk_size_gb       = each.value.os_disk_size_gb
  os_disk_type          = each.value.os_disk_type
  os_type               = each.value.os_type
  vnet_subnet_id        = var.subnet_id
  orchestrator_version  = each.value.orchestrator_version

  # Node labels and taints
  node_labels = each.value.node_labels
  node_taints = each.value.node_taints

  upgrade_settings {
    max_surge = each.value.max_surge
  }

  tags = var.tags
}

# Role Assignment for Network Contributor
resource "azurerm_role_assignment" "aks_network_contributor" {
  count                = var.assign_network_contributor_role ? 1 : 0
  scope                = var.vnet_id
  role_definition_name = "Network Contributor"
  principal_id         = azurerm_kubernetes_cluster.main.identity[0].principal_id
}

# Role Assignment for ACR Pull
resource "azurerm_role_assignment" "aks_acr_pull" {
  for_each             = var.acr_id != null ? toset(["acr_pull"]) : toset([])
  scope                = var.acr_id
  role_definition_name = "AcrPull"
  principal_id         = azurerm_kubernetes_cluster.main.kubelet_identity[0].object_id
}

resource "azurerm_role_assignment" "aks_keyvault_secrets_user" {
  count                = var.aks_keyvault_enabled ? 1 : 0
  scope                = var.key_vault_id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_kubernetes_cluster.main.kubelet_identity[0].object_id
}

# Role assignment for AKS managed identity to access Key Vault
resource "azurerm_role_assignment" "aks_keyvault_reader" {
  count                = var.aks_keyvault_enabled ? 1 : 0
  scope                = var.key_vault_id
  role_definition_name = "Key Vault Reader"
  principal_id         = azurerm_kubernetes_cluster.main.identity[0].principal_id
}
