# Código PRE: únicamente VPC. No constituye una red completa desplegable.
locals {
  design = jsondecode(file("${path.module}/../../../config/dev-design.json"))
}

provider "huaweicloud" {
  region = local.design.preferred_region
}

resource "huaweicloud_vpc" "main" {
  name = "dev-laraigo-app-vpc-001"
  cidr = local.design.networks.vpc
  tags = {
    environment = "dev"
    project     = "laraigo"
    product     = "app"
    service     = "network"
    managed_by  = "terraform"
  }

  lifecycle {
    prevent_destroy = true
    precondition {
      condition     = local.design.deployment_approved && local.design.kafka_zone_failure_design_resolved
      error_message = "PRE: faltan autorización de despliegue y resolución de HA zonal. Revisar también backend y costos; no cambiar banderas para eludir revisión."
    }
  }
}

output "vpc_id" {
  description = "Identificador de la futura VPC; no existe hasta aplicar un plan autorizado."
  value       = huaweicloud_vpc.main.id
}
