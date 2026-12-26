terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 5.0"
    }
    local = {
      source = "hashicorp/local"
    }
    azapi = {
      source  = "Azure/azapi"
      version = ">= 2.0"
    }
  }
}

data "azurerm_kubernetes_service_versions" "current" {
  location        = var.location
  include_preview = false
}

locals {
  user_assigned_identity = var.user_assigned_identity_id != null ? provider::azurerm::parse_resource_id(var.user_assigned_identity_id) : null
}

data "azurerm_user_assigned_identity" "cluster" {
  count               = var.user_assigned_identity_id != null ? 1 : 0
  name                = local.user_assigned_identity.resource_name
  resource_group_name = local.user_assigned_identity.resource_group_name
}

resource "azurerm_kubernetes_cluster" "aks_cluster" {
  name                     = var.name
  location                 = var.location
  resource_group_name      = var.resource_group_name
  kubernetes_version       = coalesce(var.kubernetes_version, data.azurerm_kubernetes_service_versions.current.latest_version)
  node_resource_group      = var.node_resource_group
  dns_prefix               = var.dns_prefix
  private_cluster_enabled  = var.private_cluster_enabled
  azure_policy_enabled     = var.azure_policy_enabled
  default_node_pool {
    name                   = var.default_node_pool_name
    zones                  = var.default_node_pool_availability_zones
    type                   = var.default_node_pool_name_type
    auto_scaling_enabled   = var.default_node_pool_enable_auto_scaling
    max_count              = var.default_node_pool_max_count
    min_count              = var.default_node_pool_min_count
    node_count             = var.default_node_pool_node_count
    vm_size                = var.default_node_pool_vm_size
    max_pods               = var.default_node_pool_max_pods
    vnet_subnet_id         = var.vnet_subnet_id
    node_labels            = var.default_node_pool_node_labels
    only_critical_addons_enabled = true
    tags                   = var.tags

    upgrade_settings {
      max_surge = "10%"
    }
  }

  node_provisioning_profile {
    mode = "Manual"
  }

  identity {
    type         = var.user_assigned_identity_id != null ? "UserAssigned" : "SystemAssigned"
    identity_ids = var.user_assigned_identity_id != null ? [var.user_assigned_identity_id] : null
  }
  key_vault_secrets_provider {
    secret_rotation_enabled = true
  }
  oms_agent {
    log_analytics_workspace_id = var.log_analytics_workspace_id
  }
  linux_profile {
    admin_username = "azureuser"
    ssh_key {
      key_data = file(var.ssh_public_key)
    }
  }
  network_profile {
    network_plugin      = var.network_plugin
    network_plugin_mode = var.network_plugin_mode
    network_data_plane  = "cilium"
    network_policy      = "cilium"
    service_cidr        = var.network_service_cidr
    dns_service_ip      = var.network_dns_service_ip
  }

  lifecycle {
    ignore_changes = [
      kubernetes_version,
      tags,
      default_node_pool[0].node_count,
      default_node_pool[0].max_count,
      default_node_pool[0].tags
    ]
  }
}

resource "azurerm_kubernetes_cluster_node_pool" "user"  {
  name                   = var.user_node_pool_name
  zones                  = var.user_node_pool_availability_zones
  kubernetes_cluster_id  = azurerm_kubernetes_cluster.aks_cluster.id
  vm_size                = var.user_node_pool_vm_size
  auto_scaling_enabled   = var.user_node_pool_enable_auto_scaling
  max_count              = var.user_node_pool_max_count
  min_count              = var.user_node_pool_min_count
  vnet_subnet_id         = var.vnet_subnet_id
  max_pods               = var.user_node_pool_max_pods
  mode                   = var.user_node_pool_mode
  tags                   = var.tags

  upgrade_settings {
    max_surge = "10%"
  }

  depends_on = [
    azurerm_kubernetes_cluster.aks_cluster,
  ]
  lifecycle {
    ignore_changes = [
        tags
    ]
  }
}

# Managed Gateway API CRDs + application routing Gateway API implementation (GatewayClass "approuting-istio").
# Not yet exposed by azurerm, so it's set via azapi on top of the cluster.
resource "azapi_update_resource" "gateway_api" {
  count       = var.gateway_api_enabled ? 1 : 0
  type        = "Microsoft.ContainerService/managedClusters@2026-10-01"
  resource_id = azurerm_kubernetes_cluster.aks_cluster.id

  body = {
    properties = {
      ingressProfile = {
        gatewayAPI = {
          installation = "Standard"
        }
        webAppRouting = {
          gatewayAPIImplementations = {
            appRoutingIstio = {
              mode = "Enabled"
            }
          }
        }
      }
    }
  }

  depends_on = [azurerm_kubernetes_cluster_node_pool.user]
}