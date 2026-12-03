locals {
  common_tags = {
    environment = "dev"
    project     = "laraigo"
    product     = "app"
    managed_by  = "terraform"
  }

  clusters = {
    apps = {
      name                   = "dev-laraigo-app-cce-001"
      subnet_id              = var.apps_subnet_az1_id
      container_network_cidr = "10.61.0.0/16"
      service_network_cidr   = "10.63.0.0/20"
      node_flavor            = var.apps_node_flavor
      node_subnets           = [var.apps_subnet_az1_id, var.apps_subnet_az2_id]
      service                = "cce-apps"
    }
    kafka = {
      name                   = "dev-laraigo-app-kafka-001"
      subnet_id              = var.kafka_subnet_az1_id
      container_network_cidr = "10.62.0.0/16"
      service_network_cidr   = "10.63.16.0/20"
      node_flavor            = var.kafka_node_flavor
      node_subnets           = [var.kafka_subnet_az1_id, var.kafka_subnet_az2_id]
      service                = "cce-kafka"
    }
  }

  node_pools = merge([
    for cluster_key, cluster in local.clusters : {
      for index, zone in var.availability_zones : "${cluster_key}-az${index + 1}" => {
        cluster_key = cluster_key
        name        = "dev-laraigo-app-${cluster_key}-np-${index + 1}"
        zone        = zone
        subnet_id   = cluster.node_subnets[index]
        flavor      = cluster.node_flavor
        service     = cluster.service
      }
    }
  ]...)
}
