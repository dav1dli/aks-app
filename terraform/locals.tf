locals {
  resource_group               = "RG-${var.region}-${var.environment}-${var.project}"
  node_resource_group          = "RG-AKS-${var.region}-${var.environment}-${var.project}"
  vnet_name                    = "VNET-${var.region}-${var.environment}-${var.project}"
  nodes_subnet                 = "SBNT-AKS-${var.region}-${var.environment}-${var.project}"
  pods_subnet                  = "SBNT-PODS-${var.region}-${var.environment}-${var.project}"
  pep_subnet                   = "SBNT-PEP-${var.region}-${var.environment}-${var.project}"
  acr_name                     = "ACR${replace(var.region, "-", "")}${var.environment}${var.project}"
  acr_pep_name                 = "PEP-ACR-${var.region}-${var.environment}-${var.project}"
  cluster_name                 = "AKS-${var.region}-${var.environment}-${var.project}"
  ingress_host_name            = "AKS${var.region}${var.environment}${var.project}"
  kv_name                      = "KV-${var.region}-${var.environment}-${var.project}"
  kv_pep_name                  = "PEP-KV-${var.region}-${var.environment}-${var.project}"
  log_analytics_workspace_name = "LAW-${var.region}-${var.environment}-${var.project}"
  storage_account_prefix       = "sa${var.environment}${var.project}"
  app_storage_account          = lower("sa${var.environment}${var.project}app")
  app_storage_file_pep_name    = "PEP-SAAPP-FILE-${var.region}-${var.environment}-${var.project}"
  appinsights_name             = "AIN-${var.region}-${var.environment}-${var.project}"
}