# modules/api_management/main.tf

# Random string for unique naming
resource "random_string" "apim_suffix" {
  length  = 4
  special = false
  upper   = false
}

# Local values
locals {
  apim_name = "${var.name_prefix}-apim-${random_string.apim_suffix.result}"
}

# API Management Service
resource "azurerm_api_management" "main" {
  name                = local.apim_name
  location            = var.location
  resource_group_name = var.resource_group_name
  publisher_name      = var.publisher_name
  publisher_email     = var.publisher_email
  sku_name            = var.sku_name

  # Network Configuration
  virtual_network_type = var.virtual_network_type

  dynamic "virtual_network_configuration" {
    for_each = var.virtual_network_type != "None" ? [1] : []
    content {
      subnet_id = var.subnet_id
    }
  }

  # Identity
  dynamic "identity" {
    for_each = var.identity_type != "None" ? [1] : []
    content {
      type         = var.identity_type
      identity_ids = var.identity_type == "UserAssigned" ? var.identity_ids : null
    }
  }

  # Security Configuration
  client_certificate_enabled = var.client_certificate_enabled
  gateway_disabled           = var.gateway_disabled
  min_api_version            = var.min_api_version

  # Notification sender email
  notification_sender_email = var.notification_sender_email

  # Public IP addresses (for External VNet mode)
  public_ip_address_id = var.public_ip_address_id

  # Zone redundancy
  zones = var.zones

  # Additional locations
  dynamic "additional_location" {
    for_each = var.additional_locations
    content {
      location             = additional_location.value.location
      capacity             = additional_location.value.capacity
      zones                = additional_location.value.zones
      public_ip_address_id = additional_location.value.public_ip_address_id

      dynamic "virtual_network_configuration" {
        for_each = additional_location.value.subnet_id != null ? [1] : []
        content {
          subnet_id = additional_location.value.subnet_id
        }
      }
    }
  }

  # Security protocols
  dynamic "protocols" {
    for_each = var.protocols != null ? [var.protocols] : []
    content {
      http2_enabled = protocols.value.enable_http2
    }
  }

  # Security settings
  dynamic "security" {
    for_each = var.security != null ? [var.security] : []
    content {
      backend_ssl30_enabled                               = security.value.enable_backend_ssl30
      backend_tls10_enabled                               = security.value.enable_backend_tls10
      backend_tls11_enabled                               = security.value.enable_backend_tls11
      frontend_ssl30_enabled                              = security.value.enable_frontend_ssl30
      frontend_tls10_enabled                              = security.value.enable_frontend_tls10
      frontend_tls11_enabled                              = security.value.enable_frontend_tls11
      tls_ecdhe_ecdsa_with_aes128_cbc_sha_ciphers_enabled = security.value.tls_ecdhe_ecdsa_with_aes128_cbc_sha_ciphers_enabled
      tls_ecdhe_ecdsa_with_aes256_cbc_sha_ciphers_enabled = security.value.tls_ecdhe_ecdsa_with_aes256_cbc_sha_ciphers_enabled
      tls_ecdhe_rsa_with_aes128_cbc_sha_ciphers_enabled   = security.value.tls_ecdhe_rsa_with_aes128_cbc_sha_ciphers_enabled
      tls_ecdhe_rsa_with_aes256_cbc_sha_ciphers_enabled   = security.value.tls_ecdhe_rsa_with_aes256_cbc_sha_ciphers_enabled
      tls_rsa_with_aes128_cbc_sha256_ciphers_enabled      = security.value.tls_rsa_with_aes128_cbc_sha256_ciphers_enabled
      tls_rsa_with_aes128_cbc_sha_ciphers_enabled         = security.value.tls_rsa_with_aes128_cbc_sha_ciphers_enabled
      tls_rsa_with_aes128_gcm_sha256_ciphers_enabled      = security.value.tls_rsa_with_aes128_gcm_sha256_ciphers_enabled
      tls_rsa_with_aes256_cbc_sha256_ciphers_enabled      = security.value.tls_rsa_with_aes256_cbc_sha256_ciphers_enabled
      tls_rsa_with_aes256_cbc_sha_ciphers_enabled         = security.value.tls_rsa_with_aes256_cbc_sha_ciphers_enabled
      tls_rsa_with_aes256_gcm_sha384_ciphers_enabled      = security.value.tls_rsa_with_aes256_gcm_sha384_ciphers_enabled
      triple_des_ciphers_enabled                          = security.value.triple_des_ciphers_enabled
    }
  }

  # Hostname configuration
  dynamic "hostname_configuration" {
    for_each = var.hostname_configuration != null ? [var.hostname_configuration] : []
    content {
      dynamic "management" {
        for_each = hostname_configuration.value.management
        content {
          host_name                    = management.value.host_name
          key_vault_certificate_id     = management.value.key_vault_id
          certificate                  = management.value.certificate
          certificate_password         = management.value.certificate_password
          negotiate_client_certificate = management.value.negotiate_client_certificate
        }
      }

      dynamic "portal" {
        for_each = hostname_configuration.value.portal
        content {
          host_name                    = portal.value.host_name
          key_vault_certificate_id     = portal.value.key_vault_id
          certificate                  = portal.value.certificate
          certificate_password         = portal.value.certificate_password
          negotiate_client_certificate = portal.value.negotiate_client_certificate
        }
      }

      dynamic "developer_portal" {
        for_each = hostname_configuration.value.developer_portal
        content {
          host_name                    = developer_portal.value.host_name
          key_vault_certificate_id     = developer_portal.value.key_vault_id
          certificate                  = developer_portal.value.certificate
          certificate_password         = developer_portal.value.certificate_password
          negotiate_client_certificate = developer_portal.value.negotiate_client_certificate
        }
      }

      dynamic "proxy" {
        for_each = hostname_configuration.value.proxy
        content {
          default_ssl_binding          = proxy.value.default_ssl_binding
          host_name                    = proxy.value.host_name
          key_vault_certificate_id     = proxy.value.key_vault_id
          certificate                  = proxy.value.certificate
          certificate_password         = proxy.value.certificate_password
          negotiate_client_certificate = proxy.value.negotiate_client_certificate
        }
      }

      dynamic "scm" {
        for_each = hostname_configuration.value.scm
        content {
          host_name                    = scm.value.host_name
          key_vault_certificate_id     = scm.value.key_vault_id
          certificate                  = scm.value.certificate
          certificate_password         = scm.value.certificate_password
          negotiate_client_certificate = scm.value.negotiate_client_certificate
        }
      }
    }
  }

  # Sign-in and Sign-up settings
  dynamic "sign_in" {
    for_each = var.sign_in_enabled != null ? [1] : []
    content {
      enabled = var.sign_in_enabled
    }
  }

  dynamic "sign_up" {
    for_each = var.sign_up != null ? [var.sign_up] : []
    content {
      enabled = sign_up.value.enabled

      dynamic "terms_of_service" {
        for_each = sign_up.value.terms_of_service != null ? [sign_up.value.terms_of_service] : []
        content {
          enabled          = terms_of_service.value.enabled
          consent_required = terms_of_service.value.consent_required
          text             = terms_of_service.value.text
        }
      }
    }
  }
  tags = var.tags
}

# Named Values
resource "azurerm_api_management_named_value" "main" {
  for_each = var.named_values

  name                = each.key
  resource_group_name = var.resource_group_name
  api_management_name = azurerm_api_management.main.name
  display_name        = each.value.display_name
  value               = each.value.value
  secret              = each.value.secret
  tags                = each.value.tags

  depends_on = [azurerm_api_management.main]
}

# APIs
resource "azurerm_api_management_api" "main" {
  for_each = var.apis

  name                  = each.key
  resource_group_name   = var.resource_group_name
  api_management_name   = azurerm_api_management.main.name
  display_name          = each.value.display_name
  path                  = each.value.path
  protocols             = each.value.protocols
  revision              = each.value.revision
  description           = each.value.description
  service_url           = each.value.service_url
  subscription_required = each.value.subscription_required
  version               = each.value.version
  version_set_id        = each.value.version_set_id

  # Import configuration
  dynamic "import" {
    for_each = each.value.import != null ? [each.value.import] : []
    content {
      content_format = import.value.content_format
      content_value  = import.value.content_value

      dynamic "wsdl_selector" {
        for_each = import.value.wsdl_selector != null ? [import.value.wsdl_selector] : []
        content {
          service_name  = wsdl_selector.value.service_name
          endpoint_name = wsdl_selector.value.endpoint_name
        }
      }
    }
  }

  depends_on = [azurerm_api_management.main]
}

# Products
resource "azurerm_api_management_product" "main" {
  for_each = var.products

  product_id            = each.key
  resource_group_name   = var.resource_group_name
  api_management_name   = azurerm_api_management.main.name
  display_name          = each.value.display_name
  description           = each.value.description
  published             = each.value.published
  subscription_required = each.value.subscription_required
  approval_required     = each.value.approval_required
  subscriptions_limit   = each.value.subscriptions_limit
  terms                 = each.value.terms

  depends_on = [azurerm_api_management.main]
}

# Private Endpoint
resource "azurerm_private_endpoint" "apim" {
  count               = var.enable_private_endpoint ? 1 : 0
  name                = "${local.apim_name}-pe"
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = var.private_endpoint_subnet_id

  private_service_connection {
    name                           = "${local.apim_name}-psc"
    private_connection_resource_id = azurerm_api_management.main.id
    subresource_names              = ["Gateway"]
    is_manual_connection           = false
  }

  dynamic "private_dns_zone_group" {
    for_each = length(var.private_dns_zone_ids) > 0 ? [1] : []
    content {
      name                 = "default"
      private_dns_zone_ids = var.private_dns_zone_ids
    }
  }

  tags = var.tags
}

resource "azurerm_api_management_policy" "main" {
  count = var.policy != null ? 1 : 0

  api_management_id = azurerm_api_management.main.id
  xml_content       = var.policy.xml_content
}
