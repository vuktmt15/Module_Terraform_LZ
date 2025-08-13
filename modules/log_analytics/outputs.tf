# modules/log_analytics/outputs.tf
output "id" {
  description = "The ID of the Log Analytics workspace"
  value       = azurerm_log_analytics_workspace.main.id
}

output "name" {
  description = "The name of the Log Analytics workspace"
  value       = azurerm_log_analytics_workspace.main.name
}

output "location" {
  description = "The location of the Log Analytics workspace"
  value       = azurerm_log_analytics_workspace.main.location
}

output "resource_group_name" {
  description = "The resource group name of the Log Analytics workspace"
  value       = azurerm_log_analytics_workspace.main.resource_group_name
}

output "workspace_id" {
  description = "The workspace ID of the Log Analytics workspace"
  value       = azurerm_log_analytics_workspace.main.workspace_id
}

output "primary_shared_key" {
  description = "The primary shared key of the Log Analytics workspace"
  value       = azurerm_log_analytics_workspace.main.primary_shared_key
  sensitive   = true
}

output "secondary_shared_key" {
  description = "The secondary shared key of the Log Analytics workspace"
  value       = azurerm_log_analytics_workspace.main.secondary_shared_key
  sensitive   = true
}

output "sku" {
  description = "The SKU of the Log Analytics workspace"
  value       = azurerm_log_analytics_workspace.main.sku
}

output "retention_in_days" {
  description = "The retention period of the Log Analytics workspace"
  value       = azurerm_log_analytics_workspace.main.retention_in_days
}

output "daily_quota_gb" {
  description = "The daily quota of the Log Analytics workspace"
  value       = azurerm_log_analytics_workspace.main.daily_quota_gb
}

output "solutions" {
  description = "Map of installed solutions"
  value = {
    for k, v in azurerm_log_analytics_solution.solutions : k => {
      id        = v.id
      name      = v.solution_name
      publisher = v.plan[0].publisher
      product   = v.plan[0].product
    }
  }
}

output "data_export_rules" {
  description = "Map of data export rules"
  value = {
    for k, v in azurerm_log_analytics_data_export_rule.export_rules : k => {
      id                      = v.id
      name                    = v.name
      destination_resource_id = v.destination_resource_id
      table_names             = v.table_names
      enabled                 = v.enabled
    }
  }
}

output "linked_storage_accounts" {
  description = "Map of linked storage accounts"
  value = {
    for k, v in azurerm_log_analytics_linked_storage_account.linked_storage : k => {
      id                  = v.id
      data_source_type    = v.data_source_type
      storage_account_ids = v.storage_account_ids
    }
  }
}
