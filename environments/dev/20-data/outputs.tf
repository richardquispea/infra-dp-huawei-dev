output "postgres_connections" {
  description = "Endpoints no secretos para actualizar el inventario."
  value = {
    for key, db in huaweicloud_rds_instance.postgres : key => {
      id                = db.id
      private_ips       = db.private_ips
      private_dns_names = db.private_dns_names
      port              = 5432
      user              = try(db.db[0].user_name, null)
    }
  }
}

output "redis_connection" {
  description = "Endpoint no secreto de Redis."
  value = {
    id          = huaweicloud_dcs_instance.redis.id
    domain_name = huaweicloud_dcs_instance.redis.domain_name
    port        = 6379
  }
}

output "files_bucket" {
  description = "Datos no secretos del bucket de archivos."
  value = {
    id     = huaweicloud_obs_bucket.files.id
    bucket = huaweicloud_obs_bucket.files.bucket
  }
}
