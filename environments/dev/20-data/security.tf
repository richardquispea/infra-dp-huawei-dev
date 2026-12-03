resource "huaweicloud_networking_secgroup" "data" {
  name                 = "dev-laraigo-app-data-sg-001"
  description          = "Acceso privado mínimo a PostgreSQL y Redis"
  delete_default_rules = true
}

resource "huaweicloud_networking_secgroup_rule" "egress_ipv4" {
  security_group_id = huaweicloud_networking_secgroup.data.id
  direction         = "egress"
  ethertype         = "IPv4"
  remote_ip_prefix  = "0.0.0.0/0"
}

resource "huaweicloud_networking_secgroup_rule" "postgres" {
  for_each = toset(local.workload_cidrs)

  security_group_id = huaweicloud_networking_secgroup.data.id
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 5432
  port_range_max    = 5432
  remote_ip_prefix  = each.value
}

resource "huaweicloud_networking_secgroup_rule" "redis" {
  for_each = toset(local.workload_cidrs)

  security_group_id = huaweicloud_networking_secgroup.data.id
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 6379
  port_range_max    = 6379
  remote_ip_prefix  = each.value
}
