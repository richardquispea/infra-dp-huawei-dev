# Acceso exclusivo OBS — diseño pendiente de aplicación

## Resultado efectivo de ejecutor — 30 noviembre

Agencia y política mínima creadas con autorización del usuario; IAM mostró una sola política asignada. Set Agency enviado al pipeline piloto. Ejecución #8 instaló y ejecutó Terraform 1.17.2 tras verificar SHA256 oficial. AWS CLI intentó ListObjectsV2 solo en lab/centralized/ y falló por NO_CREDENTIALS; las variables AWS temporales y HW comprobadas no estaban presentes. No se probaron PUT, recuperación del estado ni rechazo de otros escritores. No confundir falta de autenticación con denegación efectiva de una identidad autenticada.

El instalador es por ejecución y temporal. Scripts comunes conservados en scripts/codearts-terraform-preflight.sh. Para continuar se necesita un mecanismo soportado de credenciales de ejecución; no basta asignar la agencia. No se han creado claves ni asignado administración general. La validez inicial de la agencia es un día y debe revisarse antes de la próxima ejecución.

## Vinculación localizada — 2026-11-30

La lista regional sí ofrece vinculación: seleccionar la fila del pipeline, abrir More de la barra de selección inferior y pulsar Set Agency. Se observó formulario Agency URN con solo dev-laraigo-app-locktest-001 como destino. Se canceló sin guardar. Corrige el bloqueo de interfaz descrito abajo; no confirma entrega de credenciales al shell.

Preparada templates/backend-obs/pilot-iam-policy.json, candidata para agencia dev-laraigo-app-tfstate-001 de tipo Cloud service / CodeArtsPipeline. Solo GetObject/PutObject en lab/centralized/* y ListBucket condicionado al mismo prefijo. Sin DeleteObject, permisos de administración o acceso a otros servicios. Validación JSON local no equivale a validación IAM ni prueba efectiva. OBS utiliza ámbito IAM global: los comodines de región/cuenta son sintaxis de OBS; el bucket nombrado sigue físicamente en Santiago.

URN previsto (agencia aún NO creada): iam::01a1f50ecb8a7f3d81475a2384c29648:agency:dev-laraigo-app-tfstate-001. Preferir validez de un día para primera prueba si consola la permite. Antes de conceder acceso solicitar confirmación concreta por tratarse de nueva delegación de seguridad. No incorporar permisos amplios del delegado predeterminado ni nuevas claves personales.

Fuente de sintaxis: https://support.huaweicloud.com/intl/en-us/perms-cfg-obs/obs_40_0003.html . La política permite acceso acotado, NO exclusión por sí sola. Mantener pendientes revisión de escritores externos, roles CodeArts necesarios y mecanismo runtime de Terraform. El backend deberá listar bajo lab/centralized/ (incluido workspace_key_prefix de laboratorio), nunca solicitar env:/ con esta política.

Fecha: 2026-11-30. Región de ejecución y almacenamiento: LA-Santiago, la-south-2. Solo piloto Free. No representa una configuración aplicada ni un bloqueo aprobado.

## Alcance mínimo propuesto

- Bucket existente: dev-laraigo-app-tfstate-001.
- Prefijo exclusivo del laboratorio: lab/centralized/. Sin acceso a estados reales de ambientes.
- Identidad técnica separada para el único pipeline autorizado; preferir delegación y credenciales temporales. No usar las claves personales de Richard.
- Permitir lectura y escritura de objetos del prefijo; listado limitado al prefijo cuando la política/API lo soporte. No otorgar administración del bucket, ACL, políticas, versionado ni eliminación de versiones.
- Recuperación: identidad operativa separada con lectura de versiones. Restaurar mediante procedimiento controlado con pipeline detenido; conservar versiones antiguas.
- Solo una ejecución activa, cola Wait, sin preemption. Restringir edición del pipeline, scripts, parámetros y uso de identidad: quien puede editar scripts puede aprovechar sus permisos.
- Una política Allow mínima no excluye otros usuarios con permisos amplios. Revisar permisos IAM, políticas de bucket y ACL antes de definir restricciones explícitas de escritura; preservar administración de emergencia. No aplicar Deny genérico que bloquee la recuperación.

## Evidencia y límite actual

Cancelación #4 eliminó el pod y permitió avanzar #5, que terminó correctamente. Esto comprueba la prueba normal de cancelación, no toda falla posible del servicio ni exclusión de escritores externos.

IAM ofrece CodeArtsPipeline como servicio delegable, pero Basic Information del pipeline no mostró Agency URN. La documentación describe ese campo y Set Delegate. Aún no está probado cómo el shell recibe credenciales temporales para Terraform; una delegación de llamadas entre servicios no demuestra por sí sola esa capacidad.

Fuente: https://support.huaweicloud.com/intl/en-us/usermanual-pipeline/pipeline_01_0036.html

No aceptar el delegado por defecto como atajo: incluye permisos para CCE, SWR y otros servicios fuera del laboratorio.

## Condiciones para aplicar y validar

1. Confirmar mecanismo de vinculación y entrega de identidad al shell en esta cuenta/región; identificar acciones y recursos exactos antes de generar política ejecutable.
2. Inventariar escritores actuales del bucket sin leer secretos. Preparar cambios de mínimo privilegio y recuperación; confirmar la concesión concreta antes de aplicarla en consola.
3. Probar desde el pipeline acceso permitido a un objeto de laboratorio y denegado fuera del prefijo; no imprimir credenciales ni contenido del estado.
4. Probar que una identidad ajena no puede escribir el mismo objeto y que otro pipeline no puede utilizar la identidad autorizada.
5. Ejecutar dos trabajos sobre el mismo estado exclusivamente de prueba; verificar espera, cancelación y terminación del proceso antes de permitir al siguiente escribir.
6. Recuperar una versión histórica y verificar integridad. Registrar estados de ejecución, códigos de respuesta y resultados sin secretos.

Hasta aprobar estas condiciones no migrar estado real ni presentar OBS como backend con bloqueo nativo seguro. Mantener scripts Terraform comunes separados del adaptador CodeArts/Huawei para reutilización en otras nubes.
