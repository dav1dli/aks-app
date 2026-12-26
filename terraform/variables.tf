variable "location" {
  type = string
  description = "Azure Region where resources will be provisioned"
  default = "westeurope"
}
variable "environment" {
  type = string
  description = "Environment"
  default = ""
}

variable "project" {
  type = string
  description = "Application project"
  default = ""
}

variable "region" {
  type = string
  description = "Environment region"
  default = "EUR-WW"
}
variable "tags" {
  description = "Specifies tags for all the resources"
  default     = {
    createdWith = "Terraform"
  }
}
variable "log_analytics_workspace_name" {
  description = "Specifies the name of the log analytics workspace"
  default     = ""
  type        = string
}
variable "log_analytics_retention_days" {
  description = "Specifies the number of days of the retention policy"
  type        = number
  default     = 30
}

variable "aks_vnet_address_space" {
  description = "Specifies the address prefix of the AKS subnet"
  default     =  ["10.0.0.0/16"]
  type        = list(string)
}

variable "nodes_subnet_name" {
  description = "Specifies the name of the subnet that hosts the nodes"
  default     =  "NodesSubnet"
  type        = string
}

variable "nodes_subnet_address_prefix" {
  description = "Specifies the address prefix of the subnet that hosts nodes"
  default     =  ["10.0.0.0/23"]
  type        = list(string)
}

variable "pods_subnet_name" {
  description = "Specifies the name of the subnet that hosts the nodes"
  default     =  "PodsSubnet"
  type        = string
}

variable "pods_subnet_address_prefix" {
  description = "Specifies the address prefix of the subnet that hosts nodes"
  default     =  ["10.0.32.0/19"]
  type        = list(string)
}
variable "pep_subnet_name" {
  description = "Specifies the name of the subnet that hosts the nodes"
  default     =  "PrivateEndpointsSubnet"
  type        = string
}
variable "pep_subnet_address_prefix" {
  description = "Specifies the address prefix of the subnet that hosts nodes"
  default     =  ["10.0.2.128/25"]
  type        = list(string)
}

# ACR ---------------------------------------------------------------
variable "acr_name" {
  description = "Specifies the name of the container registry"
  type        = string
  default     = ""
}

variable "acr_sku" {
  description = "Specifies the name of the container registry"
  type        = string
  default     = "Premium"

  validation {
    condition = contains(["Basic", "Standard", "Premium"], var.acr_sku)
    error_message = "The container registry sku is invalid."
  }
}

variable "acr_admin_enabled" {
  description = "Specifies whether admin is enabled for the container registry"
  type        = bool
  default     = true
}

# AKS ---------------------------------------------------------------
variable "private_cluster_enabled" {
  type = bool
  description = "AKS access mode: public | private"
  default = true
}
variable "kubernetes_version" {
  description = "Specifies the AKS Kubernetes version. Defaults to the latest non-preview version available in the location."
  default     = null
  type        = string
}
variable "default_node_pool_name" {
  description = "Specifies the name of the default node pool"
  default     =  "systempool"
  type        = string
}
variable "default_node_pool_vm_size" {
  description = "Specifies the vm size of the default node pool"
  default     = "Standard_B4ms"
  type        = string
}
variable "default_node_pool_availability_zones" {
  description = "Specifies the availability zones of the default node pool"
  default     = ["1", "2", "3"]
  type        = list(string)
}
variable "default_node_pool_node_labels" {
  description = "(Optional) A list of Kubernetes taints which should be applied to nodes in the agent pool"
  type          = map(any)
  default       = {}
}
variable "default_node_pool_enable_auto_scaling" {
  description = "(Optional) Whether to enable auto-scaler. Defaults to false."
  type          = bool
  default       = true
}
variable "default_node_pool_max_pods" {
  description = "(Optional) The maximum number of pods that can run on each agent."
  type          = number
  default       = 30
}
variable "default_node_pool_max_count" {
  description = "(Required) The maximum number of nodes which should exist within this Node Pool."
  type          = number
  default       = 10
}
variable "default_node_pool_min_count" {
  description = "(Required) The minimum number of nodes which should exist within this Node Pool."
  type          = number
  default       = 3
}
variable "default_node_pool_node_count" {
  description = "(Optional) The initial number of nodes which should exist within this Node Pool."
  type          = number
  default       = 3
}
variable "network_dns_service_ip" {
  description = "Specifies the DNS service IP"
  default     = "10.1.0.10"
  type        = string
}

variable "network_service_cidr" {
  description = "Specifies the service CIDR"
  default     = "10.1.0.0/16"
  type        = string
}

variable "network_plugin" {
  description = "Specifies the network plugin of the AKS cluster"
  default     = "azure"
  type        = string
}
variable "admin_username" {
  description = "(Required) Specifies the admin username of the jumpbox virtual machine and AKS worker nodes."
  type        = string
  default     = "azureuser"
}
variable "ssh_public_key" {
  description = "(Required) Specifies the SSH public key for the jumpbox virtual machine and AKS worker nodes."
  type        = string
  default     = "~/.ssh/aks-tf-ssh-key.pub"
}
variable "ingress_host_name" {
  description = "Specifies the name of the default ingress"
  type        = string
  default     = ""
}
variable "nginx_namespace" {
  description = "AKS namespace for nginx ingress controller"
  default     = "ingress-nginx"
  type        = string
}
# Storage account ---------------------------------------------------------------
variable "storage_account_kind" {
  description = "(Optional) Specifies the account kind of the storage account"
  default     = "StorageV2"
  type        = string

   validation {
    condition = contains(["Storage", "StorageV2"], var.storage_account_kind)
    error_message = "The account kind of the storage account is invalid."
  }
}
variable "storage_account_tier" {
  description = "(Optional) Specifies the account tier of the storage account"
  default     = "Standard"
  type        = string

   validation {
    condition = contains(["Standard", "Premium"], var.storage_account_tier)
    error_message = "The account tier of the storage account is invalid."
  }
}
variable "storage_account_replication_type" {
  description = "(Optional) Specifies the replication type of the storage account"
  default     = "LRS"
  type        = string

  validation {
    condition = contains(["LRS", "ZRS", "GRS", "GZRS", "RA-GRS", "RA-GZRS"], var.storage_account_replication_type)
    error_message = "The replication type of the storage account is invalid."
  }
}

