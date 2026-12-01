locals {
  subnet_names = {
    apps_001   = "dev-laraigo-app-subnet-apps-001"
    apps_002   = "dev-laraigo-app-subnet-apps-002"
    kafka_001  = "dev-laraigo-app-subnet-kafka-001"
    kafka_002  = "dev-laraigo-app-subnet-kafka-002"
    data       = "dev-laraigo-app-subnet-data-001"
    management = "dev-laraigo-app-subnet-mgmt-001"
  }
}

# No forzar AZ en subredes: distribución de nodos/instancias se define en sus capas.
# Una subred por función no crea aislamiento sin reglas de seguridad asociadas.
resource "huaweicloud_vpc_subnet" "private" {
  for_each = local.design.subnets

  name        = local.subnet_names[each.key]
  description = "Laraigo dev: ${each.key}; sin IP publica ni NAT en esta capa."
  vpc_id      = huaweicloud_vpc.main.id
  cidr        = each.value
  gateway_ip  = cidrhost(each.value, 1)
  dhcp_enable = true
  ipv6_enable = false

  tags = {
    environment = "dev"
    project     = "laraigo"
    product     = "app"
    service     = "network"
    managed_by  = "terraform"
  }

  lifecycle {
    prevent_destroy = true
  }
}
