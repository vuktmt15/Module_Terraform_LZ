# modules/aks/outputs.tf

output "id" {
  description = "The Kubernetes Managed Cluster ID"
  value       = azurerm_kubernetes_cluster.main.id
}

output "name" {
  description = "The Kubernetes Managed Cluster name"
  value       = azurerm_kubernetes_cluster.main.name
}

output "fqdn" {
  description = "The FQDN of the Azure Kubernetes Managed Cluster"
  value       = azurerm_kubernetes_cluster.main.fqdn
}

output "private_fqdn" {
  description = "The FQDN for the Kubernetes Cluster when private link has been enabled"
  value       = azurerm_kubernetes_cluster.main.private_fqdn
}

output "kube_config" {
  description = "Raw Kubernetes config to be used by kubectl and other compatible tools"
  value       = azurerm_kubernetes_cluster.main.kube_config_raw
  sensitive   = true
}

output "kube_config_host" {
  description = "The Kubernetes cluster server host"
  value       = azurerm_kubernetes_cluster.main.kube_config.0.host
  sensitive   = true
}

output "kube_config_client_certificate" {
  description = "Base64 encoded public certificate used by clients to authenticate to the Kubernetes cluster"
  value       = azurerm_kubernetes_cluster.main.kube_config.0.client_certificate
  sensitive   = true
}

output "kube_config_client_key" {
  description = "Base64 encoded private key used by clients to authenticate to the Kubernetes cluster"
  value       = azurerm_kubernetes_cluster.main.kube_config.0.client_key
  sensitive   = true
}

output "kube_config_cluster_ca_certificate" {
  description = "Base64 encoded public CA certificate used as the root of trust for the Kubernetes cluster"
  value       = azurerm_kubernetes_cluster.main.kube_config.0.cluster_ca_certificate
  sensitive   = true
}

output "kubelet_identity" {
  description = "The Kubelet Identity of the AKS cluster"
  value       = azurerm_kubernetes_cluster.main.kubelet_identity
}

output "identity" {
  description = "The Principal ID of the System Assigned Managed Service Identity that is used by the AKS cluster"
  value       = azurerm_kubernetes_cluster.main.identity
}

output "oidc_issuer_url" {
  description = "The OIDC issuer URL that is associated with the cluster"
  value       = azurerm_kubernetes_cluster.main.oidc_issuer_url
}

output "node_resource_group" {
  description = "The auto-generated Resource Group which contains the resources for this Managed Kubernetes Cluster"
  value       = azurerm_kubernetes_cluster.main.node_resource_group
}

output "portal_fqdn" {
  description = "The FQDN for the Kubernetes Cluster when private link has been enabled, which is only resolvable inside the Virtual Network used by the Kubernetes Cluster"
  value       = azurerm_kubernetes_cluster.main.portal_fqdn
}

output "effective_outbound_ips" {
  description = "The outcome (resource IDs) of the specified arguments"
  value       = try(azurerm_kubernetes_cluster.main.network_profile[0].load_balancer_profile[0].effective_outbound_ips, [])
}

output "ingress_application_gateway" {
  description = "The Application Gateway Ingress Controller details"
  value       = try(azurerm_kubernetes_cluster.main.ingress_application_gateway, [])
}

output "oms_agent" {
  description = "The OMS Agent configuration"
  value       = try(azurerm_kubernetes_cluster.main.oms_agent, [])
}

output "key_vault_secrets_provider" {
  description = "The Key Vault Secrets Provider configuration"
  value       = try(azurerm_kubernetes_cluster.main.key_vault_secrets_provider, [])
}

output "network_profile" {
  description = "The network profile configuration of the AKS cluster"
  value       = azurerm_kubernetes_cluster.main.network_profile
}

output "default_node_pool_name" {
  description = "The name of the default node pool"
  value       = azurerm_kubernetes_cluster.main.default_node_pool[0].name
}

output "default_node_pool_config" {
  description = "The configuration of the default node pool"
  value       = azurerm_kubernetes_cluster.main.default_node_pool[0]
}

output "additional_node_pools" {
  description = "Map of additional node pool names to their IDs"
  value       = { for k, v in azurerm_kubernetes_cluster_node_pool.additional : k => v.id }
}
