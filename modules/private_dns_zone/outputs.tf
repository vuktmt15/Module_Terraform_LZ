# modules/private_dns_zone/outputs.tf

output "zone_ids" {
  description = "A map of the created Private DNS Zone names to their resource IDs."
  value       = { for k, v in azurerm_private_dns_zone.main : k => v.id }
}

output "zone_names" {
  description = "A map of the created Private DNS Zone names to their names."
  value       = { for k, v in azurerm_private_dns_zone.main : k => v.name }
}

output "vnet_link_ids" {
  description = "The IDs of the virtual network links created."
  value       = { for k, v in azurerm_private_dns_zone_virtual_network_link.main : k => v.id }
}
