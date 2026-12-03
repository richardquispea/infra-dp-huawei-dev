resource "huaweicloud_cce_cluster" "cluster" {
  for_each = local.clusters

  name                   = each.value.name
  flavor_id              = var.cce_cluster_flavor
  cluster_version        = var.cce_cluster_version
  cluster_type           = "VirtualMachine"
  container_network_type = "overlay_l2"
  container_network_cidr = each.value.container_network_cidr
  service_network_cidr   = each.value.service_network_cidr
  authentication_mode    = "rbac"
  vpc_id                 = var.vpc_id
  subnet_id              = each.value.subnet_id
  description            = "Cluster ${each.key} de desarrollo administrado por Terraform"
  charging_mode          = "postPaid"

  tags = merge(local.common_tags, { service = each.value.service })

  lifecycle {
    prevent_destroy = true
  }
}

resource "huaweicloud_cce_node_pool" "pool" {
  for_each = local.node_pools

  cluster_id         = huaweicloud_cce_cluster.cluster[each.value.cluster_key].id
  name               = each.value.name
  initial_node_count = 1
  flavor_id          = each.value.flavor
  availability_zone  = each.value.zone
  subnet_id          = each.value.subnet_id
  os                 = var.cce_node_os
  key_pair           = var.ssh_key_pair_name
  type               = "vm"
  runtime            = "containerd"
  charging_mode      = "postPaid"
  scale_enable       = false

  root_volume {
    size       = 50
    volumetype = "GPSSD"
  }

  data_volumes {
    size       = 100
    volumetype = "GPSSD"
  }

  labels = {
    "laraigo.com/cluster" = each.value.cluster_key
    "laraigo.com/zone"    = each.value.zone
  }

  tags = merge(local.common_tags, { service = each.value.service })

  lifecycle {
    prevent_destroy = true
  }
}
