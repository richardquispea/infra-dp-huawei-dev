data "huaweicloud_availability_zones" "preflight" {}

output "preflight_availability_zones" {
  description = "Zonas disponibles consultadas en LA-Santiago."
  value       = data.huaweicloud_availability_zones.preflight.names
}
