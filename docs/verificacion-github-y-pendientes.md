# Verificación remota y próximos controles PRE

La consulta directa git ls-remote confirmó refs/heads/prep/huawei-dev en el commit 23f3d7d4fee4a6f2786849cd10885bc85d314c6f, idéntico al HEAD local: los 21 archivos revisados están publicados. El árbol local estaba limpio. Esto no verifica la visibilidad del repositorio, protección de ramas ni permisos administrativos.

## Orden de trabajo pendiente

1. Estado remoto: elegir servicio, ubicación y responsables. Debe tener cifrado, acceso restringido, historial recuperable y bloqueo concurrente comprobado. Separar por ambiente y raíz. No guardar estado en GitHub ni activar backend sin decisión. Alternativas a evaluar: servicio Terraform administrado con bloqueo, o backend en almacenamiento compatible probado. No asumir que OBS funciona con el bloqueo del backend S3; HashiCorp solo garantiza pruebas contra Amazon S3. La prueba de bloqueo/restauración exige escrituras y se hará en una etapa autorizada, no durante esta revisión.
2. IAM: inventariar grupos/políticas efectivos del usuario y proyecto la-south-2 en solo lectura, sin exportar claves. Preparar permisos por servicio y dependencias; separar identidad de infraestructura, administración IAM y aplicaciones. Verificar delegaciones CCE y RBAC. No asignar permisos globales como atajo.
3. Kafka: resolver dominio de fallo antes de fijar nodos. Con tres controladores, mayoría = dos; distribución 2+1 falla si cae la zona mayoritaria. Aumentar nodos sin un tercer dominio independiente no resuelve supervivencia a cualquiera de dos zonas. Confirmar una región/oferta con tres zonas y CCE compatible, o una arquitectura alternativa explícitamente aprobada. No trasladar recursos ni degradar el requisito silenciosamente.
4. Red: confirmar CIDR de acceso administrativo y método VPN/bastión; cerrar matriz de puertos, salida y DNS. Mantener bases, Redis y Kafka privados. Red nueva no significa abrir administración a Internet.
5. Aplicaciones y costos: obtener imágenes, carga, retención Kafka, RTO/RPO y extensiones PostgreSQL; verificar si hacen falta las dos bases candidatas. Dimensionar el clúster principal mayor que el secundario, con capacidad restante suficiente ante fallos. Cotizar control planes, nodos, discos, respaldo, balanceadores, salida y operación.
6. Solo después: completar módulos/capas, validar, revisar plan y obtener autorización de despliegue. No se ejecutaron comandos de despliegue en esta revisión.

## Fuentes consultadas

- https://developer.hashicorp.com/terraform/language/backend/s3
- https://kafka.apache.org/44/operations/kraft/

La documentación Kafka fundamenta la necesidad de mayoría; no fija la versión de Kafka del futuro despliegue.
