# modules/virtual_network/main.tf
locals {
  nsg_names = { for k, v in var.subnets : k => "${var.name}-${k}-nsg" if v.nsg_rules != null }
}

resource "azurerm_virtual_network" "main" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  address_space       = var.address_space
  dns_servers         = var.dns_servers

  dynamic "ddos_protection_plan" {
    for_each = var.ddos_protection_plan_id != null ? [1] : []
    content {
      id     = var.ddos_protection_plan_id
      enable = true
    }
  }

  tags = var.tags
}

resource "azurerm_subnet" "main" {
  for_each = var.subnets

  name                                          = each.key
  resource_group_name                           = var.resource_group_name
  virtual_network_name                          = azurerm_virtual_network.main.name
  address_prefixes                              = each.value.address_prefixes
  service_endpoints                             = lookup(each.value, "service_endpoints", [])
  private_endpoint_network_policies             = lookup(each.value, "private_endpoint_network_policies_enabled", "Disabled")
  private_link_service_network_policies_enabled = lookup(each.value, "private_link_service_network_policies_enabled", false)
}

module "network_security_group" {
  source   = "./network_security_group"
  for_each = { for k, v in var.subnets : k => v if lookup(v, "nsg_rules", null) != null }

  name                = local.nsg_names[each.key]
  location            = var.location
  resource_group_name = var.resource_group_name
  rules               = each.value.nsg_rules
  tags                = var.tags
}


resource "azurerm_subnet_network_security_group_association" "main" {
  for_each = module.network_security_group

  subnet_id                 = azurerm_subnet.main[each.key].id
  network_security_group_id = each.value.id
}
