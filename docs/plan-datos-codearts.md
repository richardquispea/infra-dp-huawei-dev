# Plan centralizado de datos

Este procedimiento genera únicamente el plan de `environments/dev/20-data`.
No ejecuta `apply`, no publica el plan como artefacto y elimina sus archivos
temporales al finalizar.

Si Terraform no está disponible en el ejecutor, el script descarga
temporalmente la versión 1.17.2 desde HashiCorp y comprueba su SHA256 oficial
antes de ejecutarla. El binario se elimina junto con el directorio temporal.

## Alcance esperado

- 2 RDS PostgreSQL 18 Primary/Standby, 4 vCPU/8 GB y 200 GB;
- 1 DCS Redis 6 Master/Standby de 1 GB;
- 1 bucket OBS privado, cifrado y versionado;
- 1 grupo de seguridad para PostgreSQL;
- 1 regla de salida y 5 reglas de entrada TCP/5432.

Resultado obligatorio: `11_ADD_0_CHANGE_0_DESTROY_0_REPLACE`. Cualquier otro
resultado hace fallar el script y bloquea la continuación.

## Parámetros del pipeline

Parámetros normales:

- `LAYER=20-data`
- `APPROVED_COMMIT=<SHA exacto publicado y revisado>`
- `TF_VAR_vpc_id=9a6ee28d-0897-4804-a2bc-f8d43f2f4b8d`
- `TF_VAR_data_subnet_id=fcea4b67-c84c-4c25-b76b-4a4a8921de31`
- `TF_VAR_apps_subnet_az1_cidr=10.60.10.0/24`
- `TF_VAR_apps_subnet_az2_cidr=10.60.11.0/24`
- `TF_VAR_kafka_subnet_az1_cidr=10.60.20.0/24`
- `TF_VAR_kafka_subnet_az2_cidr=10.60.21.0/24`
- `TF_VAR_management_subnet_cidr=10.60.40.0/24`
- `TF_VAR_postgres_flavor=rds.pg.n1.xlarge.2.ha`
- `TF_VAR_redis_flavor=redis.ha.xu1.large.r2.1`
- `TF_VAR_files_bucket_name=dev-laraigo-app-files-001`

Parámetros privados, introducidos exclusivamente en CodeArts:

- `TF_VAR_postgres_passwords`, JSON con las claves `db-001` y `db-002`;
- `TF_VAR_redis_password`;
- credenciales OBS del backend;
- credenciales Huawei de la identidad técnica regional.

No mostrar, copiar a logs, guardar en archivos `.tfvars` ni versionar esos
valores. El script mantiene `set +x` para que el shell no imprima comandos
expandidos.

## Comando del paso de planificación

```sh
sh scripts/codearts-layer-plan.sh
```

## Criterios de aprobación posteriores

Antes de preparar un `apply` separado se debe comprobar en el log:

1. `SOURCE_COMMIT` coincide con el commit revisado;
2. `PLAN_SUMMARY=11_ADD_0_CHANGE_0_DESTROY_0_REPLACE`;
3. `PLAN_SCOPE=PASS` y `LAYER_PLAN=PASS`;
4. nombres, región, dos zonas, tamaños, almacenamiento y precios;
5. ninguna contraseña, clave, plan binario o estado aparece publicado.

El plan no autoriza el despliegue. El `apply` requerirá una confirmación
independiente después de revisar alcance y costos.

## Acceso al estado

La política propuesta
`templates/backend-obs/data-state-iam-policy.proposed.json` concede únicamente
lectura, escritura y recuperación de versiones bajo `dev/data/*` del bucket de
estado actual. No concede eliminación, otros buckets ni otros prefijos. Su
creación y asignación a la identidad técnica requieren autorización explícita
y no deben confundirse con permisos para crear RDS, DCS, OBS o reglas de red.
