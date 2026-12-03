resource "huaweicloud_dcs_instance" "redis" {
  name               = "dev-laraigo-app-redis-001"
  engine             = "Redis"
  engine_version     = "6.0"
  capacity           = 1
  flavor             = var.redis_flavor
  availability_zones = var.availability_zones
  password           = var.redis_password
  vpc_id             = var.vpc_id
  subnet_id          = var.data_subnet_id
  security_group_id  = huaweicloud_networking_secgroup.data.id
  charging_mode      = "postPaid"
  ssl_enable         = true

  maintain_begin = "07:00:00"
  maintain_end   = "08:00:00"

  backup_policy {
    backup_type = "auto"
    save_days   = 7
    backup_at   = [1, 2, 3, 4, 5, 6, 7]
    begin_at    = "06:00-07:00"
  }

  tags = merge(local.common_tags, { service = "redis" })

  lifecycle {
    prevent_destroy = true
  }
}
