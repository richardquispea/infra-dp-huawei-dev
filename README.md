# Huawei-IaC — preparación dev

Infraestructura Laraigo en Huawei Cloud. CCE aceptado para clúster principal de aplicaciones y clúster separado Kafka. Red independiente. Región preferida LA-Santiago (la-south-2), sujeta a resolver HA Kafka ante pérdida de zona. Sin autorización de despliegue.

## Entradas y documentación

- [Preparación integral](docs/preparacion-despliegue.md): diseño, IAM, red, servicios y aceptación.
- [Decisiones vigentes](docs/architecture-decisions.md).
- [Inventario del diagrama](docs/application-inventory.csv):14 componentes; puertos no mostrados pendientes.
- [Costos y bloqueos](docs/costos-y-bloqueos.md): USD500 dejó de ser límite.
- [GitHub](docs/github-preparacion.md): destino infra-dp-huawei-dev, lectura verificada; preparación en rama prep/huawei-dev.
- [Checklist](docs/pre-checklist.md).
- [Guía del proyecto](.agents/skills/laraigo-huawei-iac/SKILL.md).

## Código y comprobaciones

Raíz: preflight de lectura original. El usuario verificó anteriormente Git2.55.0.windows.5, Terraform1.17.2, proveedor1.100.0, fmt/validate y consulta de zonas la-south-2a/b sin altas/bajas/cambios. Estos resultados históricos no validan código nuevo.

environments/dev/10-network: borrador VPC con guardia PRE. config/dev-design.json: plan IP y decisiones sin secretos. No crear recursos hasta configurar backend y resolver HA/costos/permisos.

scripts/Test-Design.ps1 verifica rangos e inventario sin red. scripts/Test-Terraform.ps1 ejecuta fmt/init sin backend/validate en ambas raíces; descarga proveedor y requiere Terraform accesible. No ejecuta plan/apply. El usuario ejecutó fmt -check, init -backend=false -input=false -lockfile=readonly y validate en ambas raíces y compartió resultados exitosos. Evidencia aportada por el usuario, no ejecución del agente. No se inspeccionan credenciales ni se publica estado.

Propuesta de estado dentro de Huawei: [backend y recuperación](docs/backend-huawei.md). Plantilla inactiva en templates/backend-obs.
