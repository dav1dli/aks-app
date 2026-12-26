# Persistent volumes on the existing app storage account via the Azure Files CSI driver (SMB, keyless mounts)

data "azurerm_storage_account" "app" {
  name                = local.app_storage_account
  resource_group_name = local.resource_group
}

# The account firewall denies public traffic; nodes reach Azure Files through a private endpoint
module "file_private_dns_zone" {
  source              = "./modules/private_dns_zone"
  name                = "privatelink.file.core.windows.net"
  resource_group_name = data.azurerm_resource_group.rg.name
  tags                = var.tags
  virtual_networks_to_link = {
    (data.azurerm_virtual_network.vnet.name) = {
      subscription_id     = data.azurerm_client_config.current.subscription_id
      resource_group_name = data.azurerm_virtual_network.vnet.resource_group_name
    }
  }
}

module "app_storage_file_private_endpoint" {
  source                         = "./modules/private_endpoint"
  name                           = local.app_storage_file_pep_name
  location                       = data.azurerm_resource_group.rg.location
  resource_group_name            = data.azurerm_resource_group.rg.name
  subnet_id                      = data.azurerm_subnet.pep_subnet.id
  private_connection_resource_id = data.azurerm_storage_account.app.id
  subresource_name               = "file"
  private_dns_zone_group_name    = "default"
  private_dns_zone_group_ids     = [module.file_private_dns_zone.id]
  tags                           = var.tags
}

# Required for keyless SMB mounts with managed identity (mountWithManagedIdentity in the StorageClass)
resource "azapi_update_resource" "app_storage_smb_oauth" {
  type        = "Microsoft.Storage/storageAccounts@2026-09-01"
  resource_id = data.azurerm_storage_account.app.id

  body = {
    properties = {
      azureFilesIdentityBasedAuthentication = {
        directoryServiceOptions = "None"
        smbOAuthSettings = {
          isSmbOAuthEnabled = true
        }
      }
    }
  }
}

# Lets the CSI driver create file shares in the account (management plane)
resource "azurerm_role_assignment" "aks_app_storage_contributor" {
  scope                            = data.azurerm_storage_account.app.id
  role_definition_name             = "Storage Account Contributor"
  principal_id                     = module.aks_cluster.aks_cluster_managed_id
  skip_service_principal_aad_check = true
}

# Lets nodes mount shares with the kubelet managed identity instead of account keys (mountWithManagedIdentity)
resource "azurerm_role_assignment" "kubelet_app_storage_smb" {
  scope                            = data.azurerm_storage_account.app.id
  role_definition_name             = "Storage File Data SMB MI Admin"
  principal_id                     = module.aks_cluster.kubelet_identity_object_id
  skip_service_principal_aad_check = true
}
