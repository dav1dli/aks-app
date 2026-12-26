locals {
  resource_group = "RG-${var.region}-${var.environment}-${var.project}"
  cluster_name   = "AKS-${var.region}-${var.environment}-${var.project}"
  manifests_dir  = "${path.module}/../../k8s/ingress"
  storage_dir    = "${path.module}/../../k8s/storage"

  manifest_vars = {
    INGRESS_FQDN              = data.azurerm_public_ip.ingress.fqdn
    INGRESS_IP_NAME           = data.azurerm_public_ip.ingress.name
    INGRESS_IP_RESOURCE_GROUP = data.azurerm_public_ip.ingress.resource_group_name
    GATEWAY_CLASS             = var.gateway_class_name
    CLUSTER_ISSUER            = var.cluster_issuer
    STORAGE_CLASS_NAME        = var.app_storage_class_name
    STORAGE_ACCOUNT           = lower("sa${var.environment}${var.project}app")
    STORAGE_RESOURCE_GROUP    = local.resource_group
  }

  rendered = {
    cluster_issuers = file("${local.manifests_dir}/cluster-issuers.yaml")
    gateway         = templatefile("${local.manifests_dir}/gateway.yaml", local.manifest_vars)
    example_app     = templatefile("${local.manifests_dir}/example-app.yaml", local.manifest_vars)
    storage         = templatefile("${local.storage_dir}/storageclass.yaml", local.manifest_vars)
  }

  # Split multi-document YAML into "Kind/namespace/name" => document
  manifests = {
    for file_key, content in local.rendered : file_key => {
      for doc in [for part in split("\n---\n", content) : try(yamldecode(part), null)] :
      "${doc.kind}/${try(doc.metadata.namespace, "_")}/${doc.metadata.name}" => yamlencode(doc)
      if doc != null
    }
  }
}

data "azurerm_kubernetes_cluster" "aks" {
  name                = local.cluster_name
  resource_group_name = local.resource_group
}

data "azurerm_public_ip" "ingress" {
  name                = "${local.cluster_name}-IngressIp"
  resource_group_name = data.azurerm_kubernetes_cluster.aks.node_resource_group
}

resource "helm_release" "cert_manager" {
  name             = "cert-manager"
  repository       = "oci://quay.io/jetstack/charts"
  chart            = "cert-manager"
  version          = var.cert_manager_version
  namespace        = "cert-manager"
  create_namespace = true
  values           = [file("${local.manifests_dir}/cert-manager-values.yaml")]
  wait             = true
}

resource "kubectl_manifest" "cluster_issuers" {
  for_each   = local.manifests.cluster_issuers
  yaml_body  = each.value
  depends_on = [helm_release.cert_manager]
}

resource "kubectl_manifest" "gateway" {
  for_each   = local.manifests.gateway
  yaml_body  = each.value
  depends_on = [kubectl_manifest.cluster_issuers]
}

resource "kubectl_manifest" "example_app" {
  for_each   = var.deploy_example_app ? local.manifests.example_app : {}
  yaml_body  = each.value
  depends_on = [kubectl_manifest.gateway]
}

resource "kubectl_manifest" "storage" {
  for_each  = local.manifests.storage
  yaml_body = each.value
}
