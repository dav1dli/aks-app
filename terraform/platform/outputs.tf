output "ingress_url" {
  value = "https://${data.azurerm_public_ip.ingress.fqdn}"
}

output "example_app_url" {
  value = var.deploy_example_app ? "https://${data.azurerm_public_ip.ingress.fqdn}/hello" : null
}

output "app_storage_class_name" {
  value = var.app_storage_class_name
}
