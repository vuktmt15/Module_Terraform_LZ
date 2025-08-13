# Log Analytics Workspace
resource "azurerm_log_analytics_workspace" "main" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = var.sku
  retention_in_days   = var.retention_in_days

  # Daily quota settings
  daily_quota_gb = var.daily_quota_gb != -1 ? var.daily_quota_gb : null

  # Reservation capacity (only for CapacityReservation SKU)
  reservation_capacity_in_gb_per_day = var.sku == "CapacityReservation" ? var.reservation_capacity_in_gb_per_day : null

  # Internet access settings
  internet_ingestion_enabled   = var.internet_ingestion_enabled
  internet_query_enabled       = var.internet_query_enabled
  local_authentication_enabled = var.local_authentication_disabled

  tags = var.tags

  lifecycle {
    ignore_changes = [
      # Ignore changes to retention_in_days if using Free SKU
      retention_in_days
    ]
  }
}

# Log Analytics Solutions
resource "azurerm_log_analytics_solution" "solutions" {
  for_each = var.solutions_to_install

  solution_name         = each.key
  location              = var.location
  resource_group_name   = var.resource_group_name
  workspace_resource_id = azurerm_log_analytics_workspace.main.id
  workspace_name        = azurerm_log_analytics_workspace.main.name

  plan {
    publisher = each.value.publisher
    product   = each.value.product
  }

  tags = var.tags

  depends_on = [azurerm_log_analytics_workspace.main]
}

# Data Export Rules
resource "azurerm_log_analytics_data_export_rule" "export_rules" {
  for_each = var.data_export_rules

  name                    = each.key
  resource_group_name     = var.resource_group_name
  workspace_resource_id   = azurerm_log_analytics_workspace.main.id
  destination_resource_id = each.value.destination_resource_id
  table_names             = each.value.table_names
  enabled                 = each.value.enabled

  depends_on = [azurerm_log_analytics_workspace.main]
}

# Linked Storage Accounts
resource "azurerm_log_analytics_linked_storage_account" "linked_storage" {
  for_each = var.linked_storage_accounts

  data_source_type      = each.value.data_source_type
  resource_group_name   = var.resource_group_name
  workspace_resource_id = azurerm_log_analytics_workspace.main.id
  storage_account_ids   = [each.value.storage_account_id]

  depends_on = [azurerm_log_analytics_workspace.main]
}
