# Ejecución centralizada y estado OBS — propuesta, 2026-11-26

## Estado de aceptación

No implementado ni aprobado para estados reales. Solo investigación documental y archivos locales. Sin creación de proyectos, pipelines, agencias, runners ni modificación de permisos. Región obligatoria la-south-2; sin PostgreSQL.

OBS S3 use_lockfile rechazado en las pruebas de esta cuenta: segundo PUT condicional devolvió 200 y sustituyó el contenido. Versionado recuperable no aporta exclusión mutua.

## Candidato principal: CodeArts Pipeline y Build

Pipeline documenta endpoint Santiago pipeline-external.la-south-2.myhuaweicloud.com. La guía Build documenta Santiago y tareas con fuente Pipeline que no pueden ejecutarse por separado. Esto no confirma habilitación, paquete, residencia de todos los datos o funciones en esta cuenta: comprobarlos en consola sin aceptar activación ni agencias.

Diseño propuesto: GitHub (código existente) -> un Pipeline administrativo en Santiago -> tarea Build regional -> OBS existente. Fuente de tarea Pipeline, commit fijado y revisado. No crear segundo pipeline con acceso al mismo estado. Empezar con un único flujo para todas las raíces, ejecutadas secuencialmente; parámetros de raíz limitados a una lista permitida, sin rutas arbitrarias.

Configurar máximo una ejecución, extras Wait, preemption deshabilitado. No confiar en valores predeterminados: guía documenta cinco ejecuciones por defecto. La cola no es un lock distribuido del backend ni protege de clientes externos.

Mantener plan, revisión y eventual apply dentro de la misma exclusión. Verificar si aprobaciones/pausas retienen plaza; si no, rediseñar antes de usar. Plan y estado contienen datos sensibles: no publicarlos en logs, GitHub ni artefactos generales. OBS y almacenamiento temporal/logs en Santiago, cifrados y con retención definida. No suponer que la agencia del servicio entrega automáticamente credenciales utilizables por Terraform; comprobar mecanismo de identidad de runtime.

## Identidades y controles necesarios, aún sin aplicar

- Identidad exclusiva del ejecutor: listado restringido y lectura/escritura solo a prefijos de estado necesarios. Piloto únicamente lab/centralized/. Sin borrado de versiones ni modificación de política, versionado o cifrado del bucket.
- Operadores: iniciar/ver flujo autorizado; sin escribir objetos de estado, editar tareas, clonar tareas con identidad privilegiada ni asumir identidad de ejecución.
- Revisores/administradores de flujo separados de operadores; proteger rama y cambios de scripts, ya que código arbitrario puede usar la identidad del ejecutor.
- Restauración: identidad separada, acceso a versiones y promoción controlada únicamente con ejecutor detenido y sin procesos residuales. Administración de emergencia fuera del uso cotidiano y auditada.
- Auditar IAM, bucket policy, ACL y agencias existentes antes de restringir acceso. Las autorizaciones amplias predeterminadas CodeArts no son evidencia de mínimo privilegio. No revocar permisos en esta fase.

## Prueba de aceptación futura (requiere autorizar la creación del piloto)

1. Confirmar cuenta/paquete, runner, logs y artefactos regionales y costo; no estimar gratuidad sin cotización.
2. Crear flujo de laboratorio con identidad limitada al prefijo lab/centralized/, sin permisos de despliegue. Sin recursos Terraform de proveedor.
3. Ejecución A mantiene una tarea activa con duración acotada; B entra en cola sin iniciar su tarea. Evidenciar identificadores y tiempos sin secretos.
4. Verificar revisión manual, reintento, ejecución vía API, diferentes ramas y ausencia de vía directa Build. Un segundo flujo no debe obtener la identidad de escritura.
5. Cancelar o provocar timeout de A y comprobar que su proceso y cualquier tarea hija terminaron ANTES de iniciar B. Si puede sobrevivir un escritor, rechazar diseño; no liberar por simple expiración de tiempo.
6. Comprobar que una identidad de operador no puede escribir en el prefijo; un administrador de emergencia se trata como excepción controlada, no como garantía imposible de eliminar.
7. Solo tras exclusión verificada, diseñar piloto Terraform de outputs sin recursos y recuperar una versión de su estado. Cualquier cambio de use_lockfile requiere decisión explícita: centralizar no repara el lock OBS y no se cambia hoy la configuración.

## Alternativas y límites

Ejecutor propio único en ECS Santiago con bloqueo del sistema operativo sería otra opción futura, pero agrega servidor, mantenimiento y punto único de disponibilidad. No se crea ni se recomienda antes de evaluar CodeArts. Duplicar runners o activar failover automático requiere coordinación/fencing real; un archivo indicador en OBS o un TTL no lo resuelve.

Si CodeArts no puede demostrar exclusión en pausas/cancelaciones y escritor único, OBS más cola no cumple el requisito. No migrar estados ni recomendar lock=false como arreglo.

## Fuentes oficiales consultadas

- Endpoint Pipeline Santiago: https://support.huaweicloud.com/intl/en-us/api-pipeline/pipeline_03_0000.html
- Límite por pipeline, Wait y preemption: https://support.huaweicloud.com/intl/en-us/usermanual-pipeline/pipeline_01_0017.html
- Build Santiago, fuente Pipeline y GitHub: https://support.huaweicloud.com/intl/en-us/usermanual-codeci/codeci_ug_0000.html
- Permisos de tareas Build: https://support.huaweicloud.com/intl/en-us/usermanual-codeci/codeci_ug_2005.html
- Delegación y permisos predeterminados: https://support.huaweicloud.com/intl/id-id/usermanual-pipeline/pipeline_01_0036.html

No existe prueba de funcionamiento de este diseño todavía. Siguiente paso de solo lectura: consola CodeArts Santiago, paquete/costos, ejecutores y controles disponibles; no pulsar habilitar/autorizar/comprar/crear.

## Consola revisada en solo lectura — 2026-11-26
Sesión autenticada, selector LA-Santiago y URL la-south-2-console. Landing CodeArts muestra Free 0, Basic 6, Pro 56, Enterprise 120 USD/usuario/mes. Son precios mostrados de paquetes, no cotización total con impuestos, minutos, concurrencia o ejecutores adicionales. Free no confirmado suficiente para Terraform.
Pipeline /devcloud/#/pipeline/list muestra: Buy a CodeArts package (Req, Repo, Build, Check, TestPlan, Artifact, Pipeline, Deploy). Build /devcloud/#/codearts-build/list muestra: To use CodeArts Build, buy a CodeArts package. Sin lista de tareas/ejecutores ni controles efectivos de concurrencia/permisos accesibles en estas vistas. Build anuncia ejecutores integrados o propios x86/Arm, pero no prueba especificación, ubicación física o disponibilidad de un ejecutor para la cuenta.
No se pulsó Buy, Buy Now, Try Free, habilitar o autorizar. Sin recursos ni cambios IAM. Alcance de solo lectura alcanzado: paquete/activación requerida para seguir en las vistas operativas; no interpretar página comercial como garantía de exclusión. Próximo paso posible sin activación: validar matriz del paquete y condiciones regionales con documentación/soporte (no se contactó soporte). Prueba operativa requerirá autorización futura separada.

## Selección de paquete — revisión documental 2026-11-26
Mínimo funcional documentado para piloto: Free, con Build y Pipeline incluidos; no equivale a aprobación del backend ni disponibilidad operativa comprobada. Para uso sostenido, candidato Basic si cada tarea completa queda por debajo de su timeout; evaluar Pro si requiere más tiempo. Nunca dividir un apply en tareas para eludir un timeout ni promover estado sin exclusión probada.
Matriz oficial: Free/Basic/Pro limitan cada build a 30/60/240 minutos; ejecutor integrado 2 vCPU y 8 GB. Free tiene 1800 minutos mensuales de Build y 1800 de Pipeline. Basic y Pro sin ese límite mensual documentado. Free permite una ejecución concurrente; Basic cinco, por lo que debe limitarse explícitamente a una en el flujo.
Fuente: https://support.huaweicloud.com/intl/en-us/price-devcloud/codearts_29_0006.html
Guía de compra: Free se ofrece por un mes, paquetes pagados desde cinco usuarios; no asumir renovación gratuita perpetua. Combinando mínimo cinco usuarios con precios observados en consola: Basic 5 x USD6 = USD30/mes; Pro 5 x USD56 = USD280/mes, antes de impuestos/OBS/extras y sujeto a cotización final.
Fuente: https://support.huaweicloud.com/intl/en-us/usermanual-devcloud/devcloud_01_0002.html
La región del paquete debe ser Santiago. No se activó nada. Sigue pendiente prueba de runner, identidad, pausa/cancelación y escritor único; paquete comprado no soluciona estos puntos.
Portabilidad acordada: scripts de Terraform y contratos de módulos independientes del ejecutor; integración CodeArts en capa separada; backend configurable fuera de módulos. Proveedores y recursos concretos siguen específicos de nube. Este proyecto conserva ejecución y estado en Huawei/Santiago. No mover carpetas/estados ni añadir nubes sin necesidad.

## Piloto CodeArts activo — 2026-11-27
Free habilitado con autorizacion contractual explicita: USD0, un mes, renovacion manual. Recurso 12d66abd3f18404da1b29b0463fd3d9f, orden CS26112707308R8UO; consola observo estado Normal. Proyecto dev-laraigo-app-iac-001 (acd876d833c34c7d813f8e0e36de0d99) creado. Pipeline dev-laraigo-app-locktest-001 (d8cf1ce331674bcd93a4cc2008bd5810) creado/guardado el 27; no existia antes segun lista vacia. Fuente None, tarea ExecuteShellCommand: set -eu, PROBE_START con date UTC, sleep 180, PROBE_END. Sin credenciales, Terraform ni acceso OBS. Limite configurado 1, extras Wait; preemption no activado.
A #1 run 72b6f0c28dd644de9e5fa01630e9b5cf Completed. Log PROBE_START 2026-11-27T15:51:44Z, PROBE_END 15:54:44Z. B #2 solicitado durante A; historial indica inicio 10:54:44 GMT-05, log PROBE_START 15:54:47Z. No solapamiento de comandos observado; no se capturo estado Queued en vivo. B seguia Running al ultimo control (2m13s). Verificar finalizacion en proximo paso. Sin permisos nuevos ni agencias aceptadas; no servicios adicionales desplegados. Pendientes cancelacion/timeout, identidad minima exclusiva para lab/centralized/ en OBS, y prueba estado Terraform. No aprobar backend por esta prueba sola.
URL pipeline: https://codearts.la-south-2.huaweicloud.com/cicd/project/acd876d833c34c7d813f8e0e36de0d99/pipeline/detail/d8cf1ce331674bcd93a4cc2008bd5810
