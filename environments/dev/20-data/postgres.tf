resource "huaweicloud_rds_instance" "postgres" {
  for_each = {
    "db-001" = "dev-laraigo-app-db-001"
    "db-002" = "dev-laraigo-app-db-002"
  }

  name                = each.value
  flavor              = var.postgres_flavor
  ha_replication_mode = "sync"
  vpc_id              = var.vpc_id
  subnet_id           = var.data_subnet_id
  security_group_id   = huaweicloud_networking_secgroup.data.id
  availability_zone   = var.availability_zones
  charging_mode       = "postPaid"
  switch_strategy     = "reliability"

  db {
    type     = "PostgreSQL"
    version  = "18"
    password = var.postgres_passwords[each.key]
    port     = 5432
  }

  volume {
    type = "CLOUDSSD"
    size = 200
  }

  backup_strategy {
    start_time = "06:00-07:00"
    keep_days  = 7
    period     = "1,2,3,4,5,6,7"
  }

  maintain_begin = "07:00"
  maintain_end   = "09:00"

  tags = merge(local.common_tags, { service = "postgresql" })

  lifecycle {
    prevent_destroy = true
  }
}
