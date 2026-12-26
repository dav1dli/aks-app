variable "location" {
  type        = string
  description = "Azure Region of the environment"
  default     = "westeurope"
}
variable "environment" {
  type        = string
  description = "Environment"
}
variable "project" {
  type        = string
  description = "Application project"
}
variable "region" {
  type        = string
  description = "Environment region"
  default     = "EUR-WW"
}
variable "private_cluster_enabled" {
  type        = bool
  description = "Not used by the platform stage; declared so the shared env.tfvars can be passed as-is."
  default     = false
}

variable "cert_manager_version" {
  type        = string
  description = "cert-manager Helm chart version"
  default     = "v1.22.0"
}
variable "cluster_issuer" {
  type        = string
  description = "ClusterIssuer used for the ingress certificate"
  default     = "letsencrypt-prod"

  validation {
    condition     = contains(["letsencrypt-prod", "letsencrypt-staging"], var.cluster_issuer)
    error_message = "cluster_issuer must be letsencrypt-prod or letsencrypt-staging."
  }
}
variable "gateway_class_name" {
  type        = string
  description = "GatewayClass of the AKS application routing Gateway API implementation"
  default     = "approuting-istio"
}
variable "deploy_example_app" {
  type        = bool
  description = "Deploy the example app exposed at https://<ingress fqdn>/hello"
  default     = false
}
variable "app_storage_class_name" {
  type        = string
  description = "StorageClass for Azure Files volumes on the app storage account"
  default     = "azurefile-app"
}
