# Datos de desarrollo

Esta raíz administra dos RDS PostgreSQL 18 Primary/Standby, un DCS Redis 6
Master/Standby y el bucket OBS privado de archivos. No administra el backend
OBS de Terraform.

La ejecución autorizada es exclusivamente el pipeline centralizado de CodeArts.
El estado usa `dev/data/terraform.tfstate`; OBS no aporta bloqueo y la exclusión
depende de una única ejecución centralizada.

Antes del plan se deben descubrir en LA-Santiago y fijar los códigos exactos de
flavor para RDS y DCS. Las contraseñas son parámetros privados del pipeline y
nunca archivos `.tfvars`, salidas, planes publicados o Git.
