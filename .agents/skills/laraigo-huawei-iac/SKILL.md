---
name: laraigo-huawei-iac
description: Organizar, diseñar y revisar infraestructura Terraform de Laraigo en Huawei Cloud por ambiente y servicio, con control de costos y despliegues verificables. Usar al trabajar en este proyecto o sus ambientes.
---

# Infraestructura Laraigo en Huawei

Leer AGENTS.md y docs/architecture-decisions.md antes de modificar el proyecto. Respetar la etapa y autorización vigentes; esta guía no autoriza compras ni despliegues. Documentar en español.

## Organización

- Separar raíces ejecutables por ambiente y ciclo de vida: environments/dev/00-foundation, 10-network, 20-data, 30-platform y 40-workloads. Crear solo las capas que tengan implementación real. No crear producción por anticipado.
- Dentro de cada raíz usar versions.tf, providers.tf, variables.tf, locals.tf, outputs.tf y archivos por servicio, por ejemplo postgres.tf y redis.tf en 20-data. Terraform no carga recursivamente subcarpetas: toda carpeta de servicio debe ser un módulo llamado explícitamente o una raíz independiente documentada.
- Extraer módulos reutilizables en modules/<servicio> cuando tengan una interfaz clara; los módulos reciben variables, no contienen credenciales ni configuración de backend. Configurar proveedores en las raíces.
- Mantener manifests o valores Helm en kubernetes/dev/kafka y kubernetes/dev/apps; la capa 40-workloads puede gestionarlos posteriormente. No configurar el proveedor Kubernetes antes de disponer del clúster y su acceso.
- Separar estado por ambiente y raíz. Documentar orden y contratos de outputs entre capas; no usar -target como mecanismo habitual de despliegue. Revisar el alcance de acceso al consumir estados remotos.
- Antes de mover archivos comprobar recursos gestionados y estado existente sin imprimir secretos. Si existen recursos, preparar migración de direcciones/estado, no recrearlos. No trasladar ni borrar .terraform o estado a ciegas.

## Nombres y pertenencia

- Nombres físicos: <ambiente>-laraigo-<producto>-<servicio>-<nnn>. Desarrollo usa dev; producción futura prd. Producto app confirmado.
- Ejemplos: dev-laraigo-app-vpc-001, dev-laraigo-app-db-001, dev-laraigo-app-redis-001, dev-laraigo-app-cce-001 y dev-laraigo-app-kafka-001.
- Variables y direcciones Terraform usan identificadores estables como postgres, no nombres físicos completos. Revisar límites de longitud y caracteres por recurso.
- Para nombres globalmente únicos como buckets, verificar disponibilidad; si hay colisión acordar un sufijo y documentar la excepción sin cambiar toda la convención.
- Etiquetas cuando se admitan: environment, project=laraigo, product, service, managed_by=terraform, owner y cost_center. No inventar propietario ni centro de costos.
- Enterprise Project es agrupación administrativa cuando esté habilitada, no un sustituto universal de resource groups ni del proyecto regional IAM. Verificar soporte y permisos antes de incorporarlo.

## Verificación y costos

- Distinguir disponibilidad documentada, oferta real para cuenta/zona, permisos y capacidad de aprovisionamiento. Registrar fuente, fecha, versión y región. Una consulta de zonas no verifica todos los servicios.
- Fijar versiones probadas de Terraform y proveedores, conservar lockfiles por raíz y revisar actualizaciones deliberadamente.
- Cotizar USD/mes con horas, moneda, impuestos, discos, snapshots, respaldo, control plane, nodos, balanceador, IP, NAT/salida, tráfico, OBS, solicitudes, logs y DNS. No presentar objetivos de gasto como precios reales.
- El usuario retiró el límite USD 500/mes. Cotizar dos controles CCE, dos RDS candidatos del diagrama y todos los consumos. Proponer margen; alertas de presupuesto no son un límite duro. No asumir ahorro completo al apagar cómputo: discos, IP y otros servicios pueden seguir facturándose.
- Kafka será contenedorizado con almacenamiento persistente. Verificar versión, modo KRaft, recursos, listeners, retención y recuperación. Kafka debe soportar pérdida de cualquier zona; no aceptar una sola réplica ni quorum 2+1 en dos AZ como cumplimiento. CCE secundario independiente y menor capacidad que principal; resolver HA antes de desplegar. No reemplazarlo por DMS sin acuerdo.
- Redis y PostgreSQL privados; limitar reglas de red al origen requerido. Acceso público solo a entradas justificadas. Buckets privados por defecto, verificar operaciones S3 requeridas en OBS sin asumir equivalencia total.
- Credenciales se consumen mediante el mecanismo autorizado del proveedor; el agente no las inspecciona ni las imprime. No guardar secretos, planes ni estados en Git; sensitive no elimina secretos del estado.
- Elegir backend con control de acceso, cifrado, recuperación y bloqueo verificables. No asumir que OBS equivale plenamente al backend S3 de Terraform ni que soporta su bloqueo. Resolver bootstrap sin dependencias circulares.
- Ejecutar fmt y validate, luego plan con el usuario en la terminal autenticada. Revisar altas, bajas, reemplazos y exposición antes de apply autorizado; verificar después conectividad, persistencia y costo.
- En PRE solo documentación, código preparatorio y consultas de lectura autorizadas. Ante un 403 identificar API y permiso faltante; no asignar administración global como solución automática.

## Fuentes

- Proveedor: https://registry.terraform.io/providers/huaweicloud/huaweicloud/latest/docs
- Código y documentación: https://github.com/huaweicloud/terraform-provider-huaweicloud
- Terraform: https://developer.hashicorp.com/terraform/language
- Precios: https://www.huaweicloud.com/intl/en-us/pricing.html

Consultar documentación oficial actual para cada recurso y región; no fijar precios ni disponibilidad dinámica en esta guía.
