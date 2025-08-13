# modules/vnet_peering/outputs.tf
output "peering_id" {
  description = "ID of the VNet peering"
  value       = azurerm_virtual_network_peering.main.id
}

output "peering_name" {
  description = "Name of the VNet peering"
  value       = azurerm_virtual_network_peering.main.name
}
