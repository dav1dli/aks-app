data "azurerm_subnet" "nodes_subnet" {
  name                 = local.nodes_subnet
  virtual_network_name = data.azurerm_virtual_network.vnet.name
  resource_group_name  = local.resource_group
}

# AKS kubernetes cluster ---------------------------------------------------------------
module "aks_cluster" {
  source                                   = "./modules/aks"
  name                                     = local.cluster_name
  location                                 = data.azurerm_resource_group.rg.location
  resource_group_name                      = data.azurerm_resource_group.rg.name
  kubernetes_version                       = var.kubernetes_version
  node_resource_group                      = local.node_resource_group
  dns_prefix                               = lower(local.cluster_name)
  private_cluster_enabled                  = var.private_cluster_enabled
  default_node_pool_name                   = var.default_node_pool_name
  default_node_pool_vm_size                = var.default_node_pool_vm_size
  vnet_subnet_id                           = data.azurerm_subnet.nodes_subnet.id
  default_node_pool_availability_zones     = var.default_node_pool_availability_zones
  default_node_pool_node_labels            = var.default_node_pool_node_labels
  default_node_pool_enable_auto_scaling    = var.default_node_pool_enable_auto_scaling
  default_node_pool_max_pods               = var.default_node_pool_max_pods
  default_node_pool_max_count              = var.default_node_pool_max_count
  default_node_pool_min_count              = var.default_node_pool_min_count
  default_node_pool_node_count             = var.default_node_pool_node_count
  tags                                     = var.tags
  network_dns_service_ip                   = var.network_dns_service_ip
  network_plugin                           = var.network_plugin
  network_service_cidr                     = var.network_service_cidr
  admin_username                           = var.admin_username
  ssh_public_key                           = var.ssh_public_key
  log_analytics_workspace_id               = data.azurerm_log_analytics_workspace.log_analytics_workspace.id
}

resource "azurerm_role_assignment" "aks_network_contributor" {
  scope                            = data.azurerm_resource_group.rg.id
  role_definition_name             = "Network Contributor"
  principal_id                     = module.aks_cluster.aks_cluster_managed_id
  skip_service_principal_aad_check = true
}
resource "azurerm_role_assignment" "acr_pull" {
  # Image pulls are performed by the kubelet (node) identity, not the cluster identity
  principal_id                     = module.aks_cluster.kubelet_identity_object_id
  role_definition_name             = "AcrPull"
  scope                            = data.azurerm_container_registry.acr.id
  skip_service_principal_aad_check = true
}
locals {
  key_vault_rbac_enabled = data.azurerm_key_vault.key_vault.rbac_authorization_enabled

  # RBAC equivalents of the permissions granted by kv_read_access_aks
  aks_key_vault_roles = toset([
    "Key Vault Crypto User",      # keys: Get, Encrypt, Decrypt
    "Key Vault Secrets User",     # secrets: Get
    "Key Vault Certificate User", # certificates: Get
  ])
}

resource "azurerm_role_assignment" "kv_read_access_aks" {
  for_each                         = local.key_vault_rbac_enabled ? local.aks_key_vault_roles : toset([])
  scope                            = data.azurerm_key_vault.key_vault.id
  role_definition_name             = each.value
  principal_id                     = module.aks_cluster.aks_cluster_managed_id
  skip_service_principal_aad_check = true
}

resource "azurerm_key_vault_access_policy" "kv_read_access_aks" {
  count        = local.key_vault_rbac_enabled ? 0 : 1
  key_vault_id = data.azurerm_key_vault.key_vault.id
  tenant_id    = data.azurerm_client_config.current.tenant_id
  object_id    = module.aks_cluster.aks_cluster_managed_id

  key_permissions = [
    "Get",
    "Encrypt",
    "Decrypt",
  ]
  secret_permissions = [
    "Get",
  ]
  certificate_permissions = [
    "Get",
  ]
}

moved {
  from = azurerm_key_vault_access_policy.kv_read_access_aks
  to   = azurerm_key_vault_access_policy.kv_read_access_aks[0]
}

# Allocate public IP for kubernetes ingress controller
resource "azurerm_public_ip" "ingress_ip" {
  name                = "${local.cluster_name}-IngressIp"
  location            = data.azurerm_resource_group.rg.location
  resource_group_name = module.aks_cluster.node_resource_group
  allocation_method   = "Static"
  domain_name_label   = lower(local.ingress_host_name)
  sku                 = "Standard"
  tags                = var.tags

  lifecycle {
    ignore_changes = [
        tags
    ]
  }
}

output "aks_name" {
  value = local.cluster_name
}
output "aks_ingress_public_ip" {
  value = azurerm_public_ip.ingress_ip.ip_address
}
output "aks_ingress_fqdn" {
  value = azurerm_public_ip.ingress_ip.fqdn
}
output "aks_kv_secret_provider_client_id" {
  value = module.aks_cluster.kv_secret_provider_client_id
}