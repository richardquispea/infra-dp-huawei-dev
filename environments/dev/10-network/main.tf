# Base de red. El plan debe poder generarse antes de autorizar su aplicación.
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
  }
}

output "vpc_id" {
  description = "Identificador de la futura VPC; no existe hasta aplicar un plan autorizado."
  value       = huaweicloud_vpc.main.id
}
