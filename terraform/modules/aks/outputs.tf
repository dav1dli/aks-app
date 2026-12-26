output "id" {
  value       = azurerm_kubernetes_cluster.aks_cluster.id
  description = "Specifies the ID of the AKS cluster."
}
output "name" {
  value       = azurerm_kubernetes_cluster.aks_cluster.name
  description = "Specifies the name of the AKS cluster."
}

output "node_resource_group" {
  value       = azurerm_kubernetes_cluster.aks_cluster.node_resource_group
  description = "Specifies the resource id of the Resource Group which contains the resources for this Managed Kubernetes Cluster."
}

output "aks_cluster_kubernetes_version" {
  value = azurerm_kubernetes_cluster.aks_cluster.kubernetes_version
}

output "aks_cluster_managed_id" {
  value       = azurerm_kubernetes_cluster.aks_cluster.identity[0].principal_id
  description = "Principal ID of the cluster's System Assigned identity. Null when a User Assigned identity is used."
}

output "identity_type" {
  value       = azurerm_kubernetes_cluster.aks_cluster.identity[0].type
  description = "Type of the cluster identity: SystemAssigned or UserAssigned."
}

output "user_assigned_identity_id" {
  value       = var.user_assigned_identity_id
  description = "Resource ID of the User Assigned identity used by the cluster. Null when a System Assigned identity is used."
}

output "identity_principal_id" {
  value = (var.user_assigned_identity_id != null
    ? data.azurerm_user_assigned_identity.cluster[0].principal_id
    : azurerm_kubernetes_cluster.aks_cluster.identity[0].principal_id)
  description = "Principal (object) ID of the active cluster identity, System or User Assigned. Use as principal_id in role assignments."
}

output "identity_client_id" {
  value       = var.user_assigned_identity_id != null ? data.azurerm_user_assigned_identity.cluster[0].client_id : null
  description = "Client ID of the User Assigned cluster identity. Null when a System Assigned identity is used."
}

output "kubelet_identity_object_id" {
  value       = try(azurerm_kubernetes_cluster.aks_cluster.kubelet_identity[0].object_id, null)
  description = "Object ID of the kubelet identity used by nodes, e.g. for AcrPull role assignments."
}

resource "local_file" "kubeconfig" {
  depends_on   = [azurerm_kubernetes_cluster.aks_cluster]
  filename     = "kubeconfig"
  content      = azurerm_kubernetes_cluster.aks_cluster.kube_config_raw
}
output "kv_secret_provider_client_id" {
  value = azurerm_kubernetes_cluster.aks_cluster.key_vault_secrets_provider[0].secret_identity[0].client_id
  description = "Specifies the client ID of the AKS cluster KV secret provider."
}
output "kv_secret_provider_object_id" {
  value = azurerm_kubernetes_cluster.aks_cluster.key_vault_secrets_provider[0].secret_identity[0].object_id
  description = "Specifies the object ID of the AKS cluster KV secret provider."
}
output "kv_secret_provider_assigned_identity" {
  value = azurerm_kubernetes_cluster.aks_cluster.key_vault_secrets_provider[0].secret_identity[0].user_assigned_identity_id
  description = "Specifies the user assigned identity of the AKS cluster KV secret provider."
}
output "gateway_class_name" {
  value       = var.gateway_api_enabled ? "approuting-istio" : null
  description = "GatewayClass to use in Gateway resources. Null when the Gateway API implementation is disabled."
}
