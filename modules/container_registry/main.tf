# modules/container_registry/main.tf

locals {
  registry_name = lower(replace("${var.name_prefix}acr${random_string.suffix.result}", "[^a-zA-Z0-9]", ""))
}

resource "random_string" "suffix" {
  length  = 6
  special = false
  upper   = false
}

# Create the Azure Container Registry resource.
resource "azurerm_container_registry" "main" {
  name                = local.registry_name
  resource_group_name = var.resource_group_name
  location            = var.location
  sku                 = var.sku

  admin_enabled = false

  public_network_access_enabled = var.public_network_access_enabled
  network_rule_set {
    default_action = var.public_network_access_enabled ? "Allow" : "Deny"
    ip_rule        = []
  }

  # Configure Geo-Replication if the SKU is Premium.
  dynamic "georeplications" {
    for_each = var.sku == "Premium" ? var.georeplication_locations : []
    content {
      location                  = georeplications.value
      zone_redundancy_enabled   = true
      regional_endpoint_enabled = true
    }
  }

  tags = var.tags
}

# --- Role-Based Access Control (RBAC) ---
resource "azurerm_role_assignment" "acr_pull" {
  for_each = toset(var.acr_pull_principal_ids)

  scope                = azurerm_container_registry.main.id
  role_definition_name = "AcrPull"
  principal_id         = each.value
}

resource "azurerm_role_assignment" "acr_push" {
  for_each = toset(var.acr_push_principal_ids)

  scope                = azurerm_container_registry.main.id
  role_definition_name = "AcrPush"
  principal_id         = each.value
}

# Create a Private Endpoint if requested.
resource "azurerm_private_endpoint" "main" {
  count = var.enable_private_endpoint ? 1 : 0

  name                = "${local.registry_name}-pe"
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = var.private_endpoint_subnet_id

  private_service_connection {
    name                           = "${local.registry_name}-psc"
    private_connection_resource_id = azurerm_container_registry.main.id
    subresource_names              = ["registry"]
    is_manual_connection           = false
  }

  dynamic "private_dns_zone_group" {
    for_each = var.private_dns_zone_id != null ? [1] : []
    content {
      name                 = "default"
      private_dns_zone_ids = [var.private_dns_zone_id]
    }
  }

  tags = var.tags
}
