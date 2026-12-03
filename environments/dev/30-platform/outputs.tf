output "cce_clusters" {
  description = "IDs y endpoints no secretos; no exporta kubeconfig ni certificados."
  value = {
    for key, cluster in huaweicloud_cce_cluster.cluster : key => {
      id        = cluster.id
      name      = cluster.name
      endpoints = cluster.endpoints
    }
  }
}

output "vm_connection" {
  description = "Conexión no secreta para el inventario."
  value = {
    id        = huaweicloud_compute_instance.vm.id
    public_ip = huaweicloud_vpc_eip.vm.address
    port      = 22
    user      = "ubuntu"
  }
}
