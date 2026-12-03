locals {
  common_tags = {
    environment = "dev"
    project     = "laraigo"
    product     = "app"
    managed_by  = "terraform"
  }

  workload_cidrs = [
    var.apps_subnet_az1_cidr,
    var.apps_subnet_az2_cidr,
    var.kafka_subnet_az1_cidr,
    var.kafka_subnet_az2_cidr,
    var.management_subnet_cidr,
  ]
}
