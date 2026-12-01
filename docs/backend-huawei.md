# Estado Terraform en Huawei OBS — propuesta PRE

Decisión vigente: almacenamiento de objetos Huawei OBS, sin PostgreSQL ni base de datos para el estado. No se ha creado bucket, activado backend ni migrado estado. Esta propuesta reemplaza la de backend pg.

## Almacenamiento

Bucket candidato dev-laraigo-app-tfstate-001 en la-south-2, sujeto a disponibilidad de nombre y oferta regional. Privado, HTTPS, cifrado del lado servidor y versionado habilitado desde el inicio. Separar estado por raíz:
- dev/network/terraform.tfstate
- dev/postgresql-contact/terraform.tfstate
- dev/postgresql-flow/terraform.tfstate
- dev/redis/terraform.tfstate
- dev/obs/terraform.tfstate
- dev/cluster-apps/terraform.tfstate
- dev/cluster-kafka/terraform.tfstate
- dev/workloads/terraform.tfstate

Estas son claves de objetos, no recursos existentes. No crear estados de capas aún no implementadas. El archivo .terraform.lock.hcl conserva versiones del proveedor y va a Git; NO es el bloqueo del estado.

## Bloqueo: condición de aceptación

Backend S3 de Terraform con endpoint OBS como candidato. use_lockfile=true solicita un objeto .tflock junto al estado. La compatibilidad S3 general no demuestra escritura condicional atómica del bloqueo. HashiCorp solo prueba este backend contra Amazon S3. No hay evidencia suficiente en la documentación revisada para afirmar que la oferta OBS de Santiago cumple ese mecanismo.

Prueba futura en prefijo laboratorio, sin recursos cloud gestionados por el estado: comprobar que dos clientes no pueden adquirir el mismo lock; que un segundo PUT condicional no sobrescribe el primero; timeout mientras el primero mantiene lock; liberación y adquisición posterior; interrupción del proceso y procedimiento de recuperación de lock huérfano. Verificar también que el objeto de estado no cambia durante contención. Las pruebas escriben objetos: requieren autorización posterior para almacenamiento/laboratorio.

Si OBS rechaza o ignora la condición de creación, NO aprobar el backend con bloqueo ni deshabilitar use_lockfile para eludirlo. Un único ejecutor y una cola central con permisos exclusivos pueden reducir concurrencia, pero no equivalen al bloqueo nativo y exigirían diseño y aceptación explícitos. Mantener decisión pendiente antes del despliegue si la prueba falla.

## Recuperación y permisos

Versionado conserva revisiones; no sustituye el bloqueo. No activar WORM general sobre el bucket del lock, porque el lock necesita borrarse. Separar copias con retención inmutable en otro bucket si se requiere más adelante. Retención de versiones y RPO/RTO pendientes de aprobación; sin reglas automáticas de borrado por ahora.

Identidad dedicada: listar únicamente prefijos necesarios, leer/escribir su estado y leer/escribir/borrar su lock. Restauración y borrado permanente de versiones para un rol separado; administradores de aplicaciones sin acceso. Traducir estas operaciones a políticas OBS verificadas, no copiar acciones AWS como si fueran IAM Huawei. Credenciales inyectadas fuera del repositorio; nunca en backend HCL ni planes compartidos. Verificar soporte de cifrado y permisos de clave en la oferta real.

Recuperación: detener todas las ejecuciones, preservar versión actual, seleccionar revisión conocida, restaurar primero a destino aislado, comparar lineage/serial y recursos reales sin imprimir secretos, reconciliar cambios posteriores y recién entonces reanudar. Restaurar estado no revierte infraestructura. No usar force-unlock mientras exista una ejecución activa.

## Arranque

Primero aprobar bucket, permisos y pruebas de objetos. Propuesta: crear almacenamiento administrativo mediante procedimiento separado de las raíces que aloja; registrar configuración e identificadores. No hacer que su único estado de bootstrap dependa del bucket que crea. Si se automatiza ese arranque, resolver explícitamente custodia cifrada y recuperación de su estado antes de aplicar. Después de pasar pruebas, activar backend por raíz y migrar estado existente con copia protegida; no borrar estados ni .terraform.

## Plantilla y costos

Plantilla inactiva templates/backend-obs/backend.tf.example. Endpoint deliberadamente pendiente, no es una configuración lista para usar. No renombrar a .tf ni ejecutar init con backend activo durante PRE. No se añadió proveedor AWS ni dependencia de DynamoDB.

Costo a cotizar: GB de versiones actuales/históricas, solicitudes, recuperación, tráfico y KMS si se elige. No se requiere una instancia PostgreSQL para esta propuesta. Sin precios estimados inventados ni bucket creado.

## Fuentes

- https://developer.hashicorp.com/terraform/language/backend/s3
- https://support.huaweicloud.com/intl/en-us/usermanual-obs/obs_03_0327.html
- https://support.huaweicloud.com/intl/en-us/usermanual-obs/obs_41_0015.html (condiciones de copia/descarga no prueban PUT condicional para locks)

## Resultado observado
Bucket creado con autorización limitada y recuperación histórica verificada. El bloqueo S3 nativo fue rechazado; Single-AZ observado. La ejecución centralizada CodeArts #16 verificó tres versiones distintas, lectura de versión anterior, restauración como versión vigente y rechazo de escritura fuera de `lab/centralized/`. `ListObjectVersions` sigue denegado y no se amplían permisos para resolverlo. Ver RESUMEN-OPERATIVO.md.

## Resultado definitivo del laboratorio observado — 2026-11-26
Usuario ejecutó Test-ObsConditionalPut.ps1 en la-south-2, bucket dev-laraigo-app-tfstate-001, objeto lab/conditional-put/be31ccd8ee514ab3adeeb9485f970b16.txt. PUT A con If-None-Match:* = HTTP 200; PUT B con la misma condición = HTTP 200; GET final = HTTP 200, original conservado False. La creación condicional no protege contra sobrescritura en el endpoint/configuración probados. Junto con la contención Terraform fallida, se RECHAZA este backend S3 sobre OBS con use_lockfile como mecanismo de exclusión mutua. No generalizar a todas las APIs/configuraciones OBS. Recuperación histórica sigue verificada por separado. No se desplegaron otros servicios; conservar objetos como evidencia. No repetir contención sin cambiar mecanismo; no migrar estado real, force-unlock ni lock=false. Siguiente paso: investigar alternativa de bloqueo soportada o ejecución centralizada con exclusión verificable y permisos que impidan escritores externos; no aprobar una simple convención de ejecución por turnos. Preferencia usuario: storage Huawei, sin PostgreSQL y región Santiago.

Alternativa centralizada seleccionada para este proyecto: CodeArts Free como único escritor, parámetros privados y estado/versiones en OBS. CodeArts no repara el bloqueo nativo; la seguridad depende de serialización, permisos de edición/ejecución y prohibición de escritores alternos. `use_lockfile=false` es explícito y no autoriza ejecución local concurrente. La configuración parcial por raíz está preparada, pero el estado real aún no fue migrado.
