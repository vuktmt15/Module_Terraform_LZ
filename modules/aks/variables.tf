# modules/aks/variables.tf

# Basic Configuration
variable "name_prefix" {
  description = "Prefix for naming resources"
  type        = string
}


variable "location" {
  description = "Azure region where the AKS cluster will be created"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "dns_prefix" {
  description = "DNS prefix for the AKS cluster. If empty, will be generated from cluster name"
  type        = string
  default     = ""
}

variable "kubernetes_version" {
  description = "Version of Kubernetes to use for the AKS cluster"
  type        = string
  default     = null
}

variable "sku_tier" {
  description = "The SKU Tier that should be used for this Kubernetes Cluster"
  type        = string
  default     = "Free"
  validation {
    condition     = contains(["Free", "Paid"], var.sku_tier)
    error_message = "sku_tier must be either 'Free' or 'Paid'."
  }
}

variable "automatic_channel_upgrade" {
  description = "The upgrade channel for this Kubernetes Cluster"
  type        = string
  default     = "stable"
  validation {
    condition     = contains(["patch", "rapid", "node-image", "stable"], var.automatic_channel_upgrade)
    error_message = "automatic_channel_upgrade must be one of: patch, rapid, node-image, stable."
  }
}

# Network Configuration
variable "private_cluster_enabled" {
  description = "Should this Kubernetes Cluster have its API server only exposed on internal IP addresses?"
  type        = bool
  default     = true
}

variable "network_plugin" {
  description = "Network plugin to use for networking"
  type        = string
  default     = "azure"
  validation {
    condition     = contains(["azure", "kubenet"], var.network_plugin)
    error_message = "network_plugin must be either 'azure' or 'kubenet'."
  }
}

variable "network_policy" {
  description = "Sets up network policy to be used with Azure CNI"
  type        = string
  default     = "azure"
  validation {
    condition     = contains(["azure", "calico"], var.network_policy)
    error_message = "network_policy must be either 'azure' or 'calico'."
  }
}

variable "dns_service_ip" {
  description = "IP address within the Kubernetes service address range that will be used by cluster service discovery"
  type        = string
  default     = "10.240.0.10"
}

variable "service_cidr" {
  description = "The Network Range used by the Kubernetes service"
  type        = string
  default     = "10.240.0.0/16"
}

variable "load_balancer_sku" {
  description = "Specifies the SKU of the Load Balancer used for this Kubernetes Cluster"
  type        = string
  default     = "standard"
  validation {
    condition     = contains(["basic", "standard"], var.load_balancer_sku)
    error_message = "load_balancer_sku must be either 'basic' or 'standard'."
  }
}

variable "outbound_type" {
  description = "The outbound (egress) routing method"
  type        = string
  default     = "loadBalancer"
  validation {
    condition     = contains(["loadBalancer", "userDefinedRouting", "managedNATGateway", "userAssignedNATGateway"], var.outbound_type)
    error_message = "outbound_type must be one of: loadBalancer, userDefinedRouting, managedNATGateway, userAssignedNATGateway."
  }
}

variable "subnet_id" {
  description = "The ID of the Subnet where the AKS cluster should be deployed"
  type        = string
}

variable "vnet_id" {
  description = "The ID of the Virtual Network where the AKS cluster resides"
  type        = string
}

# Default Node Pool Configuration
variable "default_node_pool" {
  description = "Configuration for the default node pool"
  type = object({
    name                  = string
    node_count            = number
    vm_size               = string
    type                  = optional(string, "VirtualMachineScaleSets")
    availability_zones    = optional(list(string), ["1", "2", "3"])
    enable_auto_scaling   = optional(bool, true)
    min_count             = optional(number, 1)
    max_count             = optional(number, 3)
    max_pods              = optional(number, 110)
    os_disk_size_gb       = optional(number, 50)
    os_disk_type          = optional(string, "Managed")
    enable_node_public_ip = optional(bool, false)
    orchestrator_version  = optional(string, null)
    node_labels           = optional(map(string), {})
    max_surge             = optional(string, "10%")
  })
  default = {
    name                  = "system"
    node_count            = 2
    vm_size               = "Standard_D2s_v3"
    type                  = "VirtualMachineScaleSets"
    availability_zones    = ["1", "2", "3"]
    enable_auto_scaling   = true
    min_count             = 1
    max_count             = 3
    max_pods              = 110
    os_disk_size_gb       = 50
    os_disk_type          = "Managed"
    enable_node_public_ip = false
    orchestrator_version  = null
    node_labels           = {}
    max_surge             = "10%"
  }
}

# Additional Node Pools
variable "additional_node_pools" {
  description = "Map of additional node pool configurations"
  type = map(object({
    vm_size              = string
    node_count           = number
    availability_zones   = optional(list(string), ["1", "2", "3"])
    enable_auto_scaling  = optional(bool, true)
    min_count            = optional(number, 1)
    max_count            = optional(number, 3)
    max_pods             = optional(number, 110)
    os_disk_size_gb      = optional(number, 50)
    os_disk_type         = optional(string, "Managed")
    os_type              = optional(string, "Linux")
    orchestrator_version = optional(string, null)
    node_labels          = optional(map(string), {})
    node_taints          = optional(list(string), [])
    max_surge            = optional(string, "10%")
  }))
  default = {}
}

# Identity Configuration
variable "identity_type" {
  description = "The type of Managed Service Identity that should be configured on this Kubernetes Cluster"
  type        = string
  default     = "SystemAssigned"
  validation {
    condition     = contains(["SystemAssigned", "UserAssigned"], var.identity_type)
    error_message = "identity_type must be either 'SystemAssigned' or 'UserAssigned'."
  }
}

variable "identity_ids" {
  description = "Specifies a list of User Assigned Managed Identity IDs to be assigned to this Kubernetes Cluster"
  type        = list(string)
  default     = []
}

# Azure RBAC Configuration
variable "azure_rbac_enabled" {
  description = "Is Role Based Access Control based on Azure AD enabled?"
  type        = bool
  default     = true
}

variable "azure_rbac_managed" {
  description = "Is the Azure Active Directory integration Managed?"
  type        = bool
  default     = true
}

variable "tenant_id" {
  description = "The Tenant ID used for Azure Active Directory Application"
  type        = string
  default     = null
}

variable "admin_group_object_ids" {
  description = "A list of Object IDs of Azure Active Directory Groups which should have Admin Role on the Cluster"
  type        = list(string)
  default     = []
}

# Log Analytics Integration
variable "log_analytics_workspace_id" {
  description = "The ID of the Log Analytics Workspace which the OMS Agent should send data to"
  type        = string
  default     = null
}

variable "enable_azure_managed_prometheus" {
  description = "If set to true, enables the Azure Managed Prometheus add-on."
  type        = bool
  default     = false
}

variable "msi_auth_for_monitoring_enabled" {
  description = "Is managed identity authentication for monitoring enabled?"
  type        = bool
  default     = true
}

# Add-ons Configuration
variable "azure_policy_enabled" {
  description = "Is the Azure Policy for Kubernetes Add On enabled?"
  type        = bool
  default     = false
}

variable "http_application_routing_enabled" {
  description = "Is HTTP Application Routing enabled?"
  type        = bool
  default     = false
}

variable "key_vault_secrets_provider_enabled" {
  description = "Is the Azure Key Vault Secrets Provider enabled?"
  type        = bool
  default     = false
}

variable "secret_rotation_enabled" {
  description = "Is secret rotation enabled?"
  type        = bool
  default     = false
}

variable "secret_rotation_interval" {
  description = "The interval to poll for secret rotation"
  type        = string
  default     = "2m"
}

variable "workload_identity_enabled" {
  description = "Specifies whether Azure AD Workload Identity should be enabled for the Cluster"
  type        = bool
  default     = false
}

variable "oidc_issuer_enabled" {
  description = "Enable or Disable the OIDC issuer URL"
  type        = bool
  default     = false
}

# Auto Scaler Profile Configuration
variable "auto_scaler_profile_enabled" {
  description = "Enable auto scaler profile configuration"
  type        = bool
  default     = false
}

variable "auto_scaler_profile" {
  description = "Auto scaler profile configuration"
  type = object({
    balance_similar_node_groups      = optional(bool, false)
    expander                         = optional(string, "random")
    max_graceful_termination_sec     = optional(string, "600")
    max_node_provisioning_time       = optional(string, "15m")
    max_unready_nodes                = optional(number, 3)
    max_unready_percentage           = optional(number, 45)
    new_pod_scale_up_delay           = optional(string, "10s")
    scale_down_delay_after_add       = optional(string, "10m")
    scale_down_delay_after_delete    = optional(string, "10s")
    scale_down_delay_after_failure   = optional(string, "3m")
    scan_interval                    = optional(string, "10s")
    scale_down_unneeded              = optional(string, "10m")
    scale_down_unready               = optional(string, "20m")
    scale_down_utilization_threshold = optional(number, 0.5)
    empty_bulk_delete_max            = optional(string, "10")
    skip_nodes_with_local_storage    = optional(bool, true)
    skip_nodes_with_system_pods      = optional(bool, true)
  })
  default = {
    balance_similar_node_groups      = false
    expander                         = "random"
    max_graceful_termination_sec     = "600"
    max_node_provisioning_time       = "15m"
    max_unready_nodes                = 3
    max_unready_percentage           = 45
    new_pod_scale_up_delay           = "10s"
    scale_down_delay_after_add       = "10m"
    scale_down_delay_after_delete    = "10s"
    scale_down_delay_after_failure   = "3m"
    scan_interval                    = "10s"
    scale_down_unneeded              = "10m"
    scale_down_unready               = "20m"
    scale_down_utilization_threshold = 0.5
    empty_bulk_delete_max            = "10"
    skip_nodes_with_local_storage    = true
    skip_nodes_with_system_pods      = true
  }
}

# Maintenance Window Configuration
variable "maintenance_window" {
  description = "Maintenance window configuration"
  type = object({
    allowed = list(object({
      day   = string
      hours = list(number)
    }))
    not_allowed = list(object({
      end   = string
      start = string
    }))
  })
  default = null
}

# Role Assignments
variable "assign_network_contributor_role" {
  description = "Assign Network Contributor role to AKS cluster identity"
  type        = bool
  default     = true
}

variable "acr_id" {
  description = "Azure Container Registry ID for AcrPull role assignment"
  type        = string
  default     = null
}

variable "aks_keyvault_enabled" {
  type    = bool
  default = true
}

variable "key_vault_id" {
  type    = string
  default = ""
}


variable "tags" {
  description = "A map of tags to assign to the resources"
  type        = map(string)
  default     = {}
}
