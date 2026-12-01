output "subnets" {
  description = "IDs de red y subred IPv4; cada consumidor debe usar el atributo exigido por su recurso."
  value = {
    for name, subnet in huaweicloud_vpc_subnet.private : name => {
      network_id     = subnet.id
      ipv4_subnet_id = subnet.ipv4_subnet_id
      cidr           = subnet.cidr
      gateway_ip     = subnet.gateway_ip
    }
  }
}
