output "aks_cluster_name" {
  value = module.aks_cluster.name
}

output "aks_resource_group" {
  value = data.azurerm_resource_group.rg.name
}

output "aks_node_resource_group" {
  value = module.aks_cluster.node_resource_group
}

output "ingress_fqdn" {
  value       = azurerm_public_ip.ingress_ip.fqdn
  description = "Azure-provided FQDN (<label>.<region>.cloudapp.azure.com) of the ingress public IP."
}

output "ingress_ip_name" {
  value = azurerm_public_ip.ingress_ip.name
}

output "ingress_ip_address" {
  value = azurerm_public_ip.ingress_ip.ip_address
}

output "gateway_class_name" {
  value = module.aks_cluster.gateway_class_name
}
