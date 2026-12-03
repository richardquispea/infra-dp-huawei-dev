variable "region" {
  description = "Región de Huawei Cloud."
  type        = string
  default     = "la-south-2"

  validation {
    condition     = var.region == "la-south-2"
    error_message = "Este ambiente debe permanecer en LA-Santiago (la-south-2)."
  }
}

variable "vpc_id" {
  description = "ID de la VPC desplegada por 10-network."
  type        = string
}

variable "data_subnet_id" {
  description = "Network ID de la subred data."
  type        = string
}

variable "availability_zones" {
  description = "AZ primaria y standby, en ese orden."
  type        = list(string)
  default     = ["la-south-2a", "la-south-2b"]

  validation {
    condition     = length(var.availability_zones) == 2 && length(distinct(var.availability_zones)) == 2
    error_message = "Se requieren exactamente dos zonas distintas."
  }
}

variable "apps_subnet_az1_cidr" { type = string }
variable "apps_subnet_az2_cidr" { type = string }
variable "kafka_subnet_az1_cidr" { type = string }
variable "kafka_subnet_az2_cidr" { type = string }
variable "management_subnet_cidr" { type = string }

variable "postgres_flavor" {
  description = "Código exacto disponible en Santiago para PostgreSQL HA 4 vCPU/8 GB."
  type        = string
}

variable "postgres_passwords" {
  description = "Claves administrativas de db-001 y db-002. Inyectar solo como variable privada del pipeline."
  type        = map(string)
  sensitive   = true

  validation {
    condition     = alltrue([for key in ["db-001", "db-002"] : contains(keys(var.postgres_passwords), key)])
    error_message = "Deben existir las claves privadas db-001 y db-002."
  }
}

variable "redis_flavor" {
  description = "Código exacto disponible en Santiago para Redis 6 Master/Standby de 1 GB."
  type        = string
}

variable "redis_password" {
  description = "Clave de Redis. Inyectar solo como variable privada del pipeline."
  type        = string
  sensitive   = true
}

variable "files_bucket_name" {
  description = "Nombre OBS globalmente único para archivos de aplicación."
  type        = string
  default     = "dev-laraigo-app-files-001"
}
