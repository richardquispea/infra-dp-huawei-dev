resource "huaweicloud_networking_secgroup" "vm" {
  name                 = "dev-laraigo-app-vm-sg-001"
  description          = "Acceso mínimo a la VM de administración"
  delete_default_rules = true
}

resource "huaweicloud_networking_secgroup_rule" "vm_egress" {
  security_group_id = huaweicloud_networking_secgroup.vm.id
  direction         = "egress"
  ethertype         = "IPv4"
  remote_ip_prefix  = "0.0.0.0/0"
}

resource "huaweicloud_networking_secgroup_rule" "vm_ssh" {
  security_group_id = huaweicloud_networking_secgroup.vm.id
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 22
  port_range_max    = 22
  remote_ip_prefix  = var.trusted_ssh_cidr
}

resource "huaweicloud_compute_instance" "vm" {
  name               = "dev-laraigo-app-vm-001"
  flavor_id          = var.vm_flavor
  image_id           = var.vm_image_id
  key_pair           = var.ssh_key_pair_name
  security_group_ids = [huaweicloud_networking_secgroup.vm.id]
  availability_zone  = var.vm_availability_zone
  charging_mode      = "postPaid"
  system_disk_type   = "GPSSD"
  system_disk_size   = 100

  network {
    uuid = var.management_subnet_id
  }

  tags = merge(local.common_tags, { service = "vm" })

  lifecycle {
    prevent_destroy = true
  }
}

resource "huaweicloud_vpc_eip" "vm" {
  publicip {
    type = var.eip_type
  }

  bandwidth {
    name        = "dev-laraigo-app-vm-bandwidth-001"
    size        = var.eip_bandwidth_mbps
    share_type  = "PER"
    charge_mode = "traffic"
  }

  tags = merge(local.common_tags, { service = "vm-eip" })

  lifecycle {
    prevent_destroy = true
  }
}

resource "huaweicloud_compute_eip_associate" "vm" {
  public_ip   = huaweicloud_vpc_eip.vm.address
  instance_id = huaweicloud_compute_instance.vm.id
}
