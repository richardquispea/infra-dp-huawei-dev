# Laboratorio autorizado: solo objetos OBS de prueba. Sin recursos ni proveedores.
terraform {
  required_version = "= 1.17.2"
  backend "s3" {
    bucket                      = "dev-laraigo-app-tfstate-001"
    key                         = "lab/locking-20261126/terraform.tfstate"
    region                      = "la-south-2"
    endpoints                   = { s3 = "https://obs.la-south-2.myhuaweicloud.com" }
    use_lockfile                = true
    use_path_style              = false
    skip_credentials_validation = true
    skip_region_validation      = true
    skip_requesting_account_id  = true
    skip_metadata_api_check     = true
    skip_s3_checksum            = true
  }
}
output "probe" {
  value = "OBS locking laboratory only"
}
