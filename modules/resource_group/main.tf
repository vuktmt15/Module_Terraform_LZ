# modules/resource_group/main.tf
locals {
  resource_group_name = join("-", compact([
    var.project_name,
    "rg",
    var.name_prefix,
    var.environment
  ]))
  lock_name = "${local.resource_group_name}-lock"
}

resource "azurerm_resource_group" "main" {
  name     = local.resource_group_name
  location = var.location
  tags     = var.tags
}

resource "azurerm_management_lock" "main" {
  count = var.lock_level != "" ? 1 : 0

  name       = "${local.resource_group_name}-lock"
  scope      = azurerm_resource_group.main.id
  lock_level = var.lock_level
  notes      = var.lock_notes != "" ? var.lock_notes : "This resource group is protected by Terraform."
}
