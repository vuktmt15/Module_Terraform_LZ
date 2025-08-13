# modules/storage_account/outputs.tf
output "id" {
  description = "ID of the storage account"
  value       = azurerm_storage_account.main.id
}

output "name" {
  description = "Name of the storage account"
  value       = azurerm_storage_account.main.name
}

output "primary_access_key" {
  description = "Primary access key of the storage account"
  value       = azurerm_storage_account.main.primary_access_key
  sensitive   = true
}

output "secondary_access_key" {
  description = "Secondary access key of the storage account"
  value       = azurerm_storage_account.main.secondary_access_key
  sensitive   = true
}

output "primary_connection_string" {
  description = "Primary connection string of the storage account"
  value       = azurerm_storage_account.main.primary_connection_string
  sensitive   = true
}

output "secondary_connection_string" {
  description = "Secondary connection string of the storage account"
  value       = azurerm_storage_account.main.secondary_connection_string
  sensitive   = true
}

output "primary_blob_endpoint" {
  description = "Primary blob endpoint of the storage account"
  value       = azurerm_storage_account.main.primary_blob_endpoint
}

output "blob_private_endpoint_id" {
  description = "ID of blob private endpoint"
  value       = var.enable_private_endpoint ? azurerm_private_endpoint.blob[0].id : null
}

output "blob_private_endpoint_ip" {
  description = "Private IP address of blob private endpoint"
  value       = var.enable_private_endpoint ? azurerm_private_endpoint.blob[0].private_service_connection[0].private_ip_address : null
}

output "primary_file_endpoint" {
  description = "Primary file endpoint of the storage account"
  value       = azurerm_storage_account.main.primary_file_endpoint
}

output "file_private_endpoint_id" {
  description = "ID of file private endpoint"
  value       = var.enable_private_endpoint ? azurerm_private_endpoint.file[0].id : null
}

output "file_private_endpoint_ip" {
  description = "Private IP address of file private endpoint"
  value       = var.enable_private_endpoint ? azurerm_private_endpoint.file[0].private_service_connection[0].private_ip_address : null
}
