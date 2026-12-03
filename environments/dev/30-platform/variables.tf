variable "region" {
  type    = string
  default = "la-south-2"

  validation {
    condition     = var.region == "la-south-2"
    error_message = "Este ambiente debe permanecer en LA-Santiago (la-south-2)."
  }
}

variable "vpc_id" { type = string }
variable "apps_subnet_az1_id" { type = string }
variable "apps_subnet_az2_id" { type = string }
variable "kafka_subnet_az1_id" { type = string }
variable "kafka_subnet_az2_id" { type = string }
variable "management_subnet_id" { type = string }

variable "availability_zones" {
  type    = list(string)
  default = ["la-south-2a", "la-south-2b"]

  validation {
    condition     = length(var.availability_zones) == 2 && length(distinct(var.availability_zones)) == 2
    error_message = "Se requieren exactamente dos zonas distintas."
  }
}

variable "cce_cluster_flavor" {
  description = "Flavor HA del plano de control CCE: tres nodos de control y hasta 50 workers."
  type        = string
  default     = "cce.s2.small"
}

variable "cce_cluster_version" {
  description = "Versión CCE soportada y verificada. null usa la versión predeterminada del servicio."
  type        = string
  default     = null
  nullable    = true
}

variable "apps_node_flavor" {
  description = "Flavor exacto 4 vCPU/8 GB por nodo; dos nodos suman 8 vCPU/16 GB."
  type        = string
}

variable "kafka_node_flavor" {
  description = "Flavor exacto 2 vCPU/4 GB por nodo; dos nodos suman 4 vCPU/8 GB."
  type        = string
}

variable "cce_node_os" {
  description = "Sistema operativo admitido por CCE para los nodos."
  type        = string
  default     = "Huawei Cloud EulerOS 2.0"
}

variable "ssh_key_pair_name" {
  description = "Par de claves existente para CCE y VM; Terraform no gestiona la clave privada."
  type        = string
}

variable "vm_flavor" {
  description = "Flavor ECS exacto 2 vCPU/4 GB disponible en Santiago."
  type        = string
}

variable "vm_image_id" {
  description = "ID de imagen pública Ubuntu 24.04 LTS o versión equivalente aprobada."
  type        = string
}

variable "vm_availability_zone" {
  type    = string
  default = "la-south-2a"
}

variable "trusted_ssh_cidr" {
  description = "IP o red corporativa autorizada para SSH; no se permite 0.0.0.0/0."
  type        = string

  validation {
    condition     = var.trusted_ssh_cidr != "0.0.0.0/0"
    error_message = "SSH no puede exponerse a Internet completo. Use una IP /32 o CIDR confiable."
  }
}

variable "eip_type" {
  description = "Tipo de EIP disponible en LA-Santiago."
  type        = string
  default     = "5_bgp"
}

variable "eip_bandwidth_mbps" {
  type    = number
  default = 5
}
