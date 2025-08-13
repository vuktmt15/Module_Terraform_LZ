# modules/api_management/outputs.tf

output "id" {
  description = "The ID of the API Management Service"
  value       = azurerm_api_management.main.id
}

output "name" {
  description = "The name of the API Management Service"
  value       = azurerm_api_management.main.name
}

output "gateway_url" {
  description = "The URL of the Gateway for the API Management Service"
  value       = azurerm_api_management.main.gateway_url
}

output "management_api_url" {
  description = "The URL for the Management API associated with this API Management service"
  value       = azurerm_api_management.main.management_api_url
}

output "portal_url" {
  description = "The URL for the Publisher Portal associated with this API Management service"
  value       = azurerm_api_management.main.portal_url
}

output "developer_portal_url" {
  description = "The URL for the Developer Portal associated with this API Management service"
  value       = azurerm_api_management.main.developer_portal_url
}

output "scm_url" {
  description = "The URL for the SCM (Source Code Management) Endpoint associated with this API Management service"
  value       = azurerm_api_management.main.scm_url
}

output "public_ip_addresses" {
  description = "The Public IP addresses of the API Management Service"
  value       = azurerm_api_management.main.public_ip_addresses
}

output "private_ip_addresses" {
  description = "The Private IP addresses of the API Management Service"
  value       = azurerm_api_management.main.private_ip_addresses
}

output "identity" {
  description = "An identity block"
  value       = azurerm_api_management.main.identity
}

output "hostname_configuration" {
  description = "A hostname_configuration block"
  value       = azurerm_api_management.main.hostname_configuration
}

output "additional_location" {
  description = "One or more additional_location blocks"
  value       = azurerm_api_management.main.additional_location
}

output "tenant_access" {
  description = "A tenant_access block"
  value       = azurerm_api_management.main.tenant_access
  sensitive   = true
}

output "apis" {
  description = "Map of created APIs"
  value       = { for k, v in azurerm_api_management_api.main : k => v.id }
}

output "products" {
  description = "Map of created products"
  value       = { for k, v in azurerm_api_management_product.main : k => v.id }
}

output "named_values" {
  description = "Map of created named values"
  value       = { for k, v in azurerm_api_management_named_value.main : k => v.id }
}

output "private_endpoint_id" {
  description = "The ID of the private endpoint"
  value       = var.enable_private_endpoint ? azurerm_private_endpoint.apim[0].id : null
}

output "private_endpoint_private_ip" {
  description = "The private IP address of the private endpoint"
  value       = var.enable_private_endpoint ? azurerm_private_endpoint.apim[0].private_service_connection[0].private_ip_address : null
}
