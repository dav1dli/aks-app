terraform {
  required_providers {
    azurerm    = {
      source   = "hashicorp/azurerm"
    }
    kubernetes = {
      source   = "hashicorp/kubernetes"
    }
    azapi      = {
      source   = "Azure/azapi"
    }
  }
  backend "azurerm" {}
}
provider "azurerm" {
  features {}
}