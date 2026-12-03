# Datos de desarrollo

Esta raíz administra dos RDS PostgreSQL 18 Primary/Standby, un DCS Redis 6
Master/Standby y el bucket OBS privado de archivos. No administra el backend
OBS de Terraform.

La ejecución autorizada es exclusivamente el pipeline centralizado de CodeArts.
El estado usa `dev/data/terraform.tfstate`; OBS no aporta bloqueo y la exclusión
depende de una única ejecución centralizada.

Flavors verificados en la consola LA-Santiago: RDS PostgreSQL HA 4 vCPU/8 GB
`rds.pg.n1.xlarge.2.ha` y DCS Redis 6 Master/Standby 1 GB
`redis.ha.xu1.large.r2.1`. Redis 6 no admite asociación a grupos de seguridad
en esta región; debe mantenerse en la subred privada y configurarse su lista
de permitidos después de crear la instancia, antes de conectar aplicaciones.

La creación de buckets OBS en LA-Santiago no muestra una opción Multi-AZ. El
bucket de archivos se crea privado, cifrado y versionado, pero no debe
presentarse como tolerante a la pérdida completa de una zona. Las contraseñas
son parámetros privados del pipeline y nunca archivos `.tfvars`, salidas,
planes publicados o Git.
