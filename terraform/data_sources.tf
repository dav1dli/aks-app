data "azurerm_client_config" "current" {
}
data "azurerm_resource_group" "rg" {
  name = local.resource_group
}
data "azurerm_log_analytics_workspace" "log_analytics_workspace" {
  name                = local.log_analytics_workspace_name
  resource_group_name = local.resource_group
}
data "azurerm_application_insights" "app_insights" {
  name                = local.appinsights_name
  resource_group_name = local.resource_group
}
data "azurerm_virtual_network" "vnet" {
  name                = local.vnet_name
  resource_group_name = local.resource_group
}
data "azurerm_subnet" "pep_subnet" {
  name                 = local.pep_subnet
  virtual_network_name = data.azurerm_virtual_network.vnet.name
  resource_group_name  = local.resource_group
}
data "azurerm_container_registry" "acr" {
  name                = local.acr_name
  resource_group_name = local.resource_group
}
data "azurerm_key_vault" "key_vault" {
  name                = local.kv_name
  resource_group_name = local.resource_group
}