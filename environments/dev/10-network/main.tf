# Base de red PRE. No ejecutar apply antes de aprobar backend y plan.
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
      condition     = local.design.deployment_approved && var.backend_exclusivity_verified
      error_message = "PRE: faltan autorización del plan de red y verificación de exclusividad/recuperación del backend. Kafka se valida en su propia capa."
    }
  }
}

output "vpc_id" {
  description = "Identificador de la futura VPC; no existe hasta aplicar un plan autorizado."
  value       = huaweicloud_vpc.main.id
}
