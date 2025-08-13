# modules/storage_account/main.tf
resource "azurerm_storage_account" "main" {
  name                     = var.name
  resource_group_name      = var.resource_group_name
  location                 = var.location
  account_tier             = var.account_tier
  account_replication_type = var.account_replication_type

  # Security settings
  allow_nested_items_to_be_public = false
  shared_access_key_enabled       = true

  # Enable HTTPS traffic only
  https_traffic_only_enabled = true
  min_tls_version            = "TLS1_2"

  # Network access rules
  public_network_access_enabled = var.public_network_access_enabled

  blob_properties {
    versioning_enabled = true

    delete_retention_policy {
      days = var.blob_delete_retention_days
    }

    container_delete_retention_policy {
      days = var.container_delete_retention_days
    }
  }

  # Network rules
  network_rules {
    default_action             = var.network_rules.default_action
    bypass                     = var.network_rules.bypass
    ip_rules                   = var.network_rules.ip_rules
    virtual_network_subnet_ids = var.network_rules.virtual_network_subnet_ids
  }

  tags = var.tags
}

resource "azurerm_storage_container" "containers" {
  for_each = toset(var.containers)

  name                  = each.value
  storage_account_id    = azurerm_storage_account.main.id
  container_access_type = "private"
}

resource "azurerm_storage_share" "fileshare" {
  for_each = toset(var.fileshares)

  name               = each.value
  storage_account_id = azurerm_storage_account.main.id
  quota              = 100
}

# Enable soft delete for blobs
resource "azurerm_storage_management_policy" "main" {
  count              = var.enable_blob_delete_retention ? 1 : 0
  storage_account_id = azurerm_storage_account.main.id

  rule {
    name    = "default"
    enabled = true

    filters {
      blob_types = ["blockBlob"]
    }

    actions {
      base_blob {
        delete_after_days_since_modification_greater_than = 365
      }
      snapshot {
        delete_after_days_since_creation_greater_than = 30
      }
      version {
        delete_after_days_since_creation = 90
      }
    }
  }
}

# Private endpoint for blob storage
resource "azurerm_private_endpoint" "blob" {
  count = var.enable_private_endpoint ? 1 : 0

  name                = "${var.name}-blob-pe"
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = var.private_endpoint_subnet_id

  private_service_connection {
    name                           = "${var.name}-blob-psc"
    private_connection_resource_id = azurerm_storage_account.main.id
    is_manual_connection           = false
    subresource_names              = ["blob"]
  }

  dynamic "private_dns_zone_group" {
    for_each = length(var.private_dns_zone_blob_ids) > 0 ? [1] : []
    content {
      name                 = "blob-dns-zone"
      private_dns_zone_ids = var.private_dns_zone_blob_ids
    }
  }

  tags = var.tags
}

# Private endpoint for file storage
resource "azurerm_private_endpoint" "file" {
  count = var.enable_private_endpoint ? 1 : 0

  name                = "${var.name}-file-pe"
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = var.private_endpoint_subnet_id

  private_service_connection {
    name                           = "${var.name}-file-psc"
    private_connection_resource_id = azurerm_storage_account.main.id
    is_manual_connection           = false
    subresource_names              = ["file"]
  }

  dynamic "private_dns_zone_group" {
    for_each = length(var.private_dns_zone_file_ids) > 0 ? [1] : []
    content {
      name                 = "file-dns-zone"
      private_dns_zone_ids = var.private_dns_zone_file_ids
    }
  }

  tags = var.tags
}

resource "azurerm_key_vault_secret" "storage_account_primary_key" {
  name         = "st-${var.name}-primary-access-key"
  value        = azurerm_storage_account.main.primary_access_key
  key_vault_id = var.key_vault_id
  tags         = var.tags
}
