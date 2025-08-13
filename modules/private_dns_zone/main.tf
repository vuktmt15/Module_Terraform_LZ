# modules/private_dns_zone/main.tf

# Create all the required Private DNS Zones.
resource "azurerm_private_dns_zone" "main" {
  for_each = toset(var.zone_names)

  name                = each.key
  resource_group_name = var.resource_group_name
  tags                = var.tags
}


resource "azurerm_private_dns_zone_virtual_network_link" "main" {
  for_each = {
    for pair in setproduct(var.zone_names, keys(var.virtual_networks_map)) :
    "${pair[0]}-${pair[1]}" => {
      zone_name = pair[0]
      vnet_key  = pair[1]
    }
  }

  name                  = "${each.value.zone_name}-link-to-${each.value.vnet_key}"
  resource_group_name   = var.resource_group_name
  private_dns_zone_name = each.value.zone_name
  registration_enabled  = false

  virtual_network_id = var.virtual_networks_map[each.value.vnet_key]
  tags               = var.tags
}
