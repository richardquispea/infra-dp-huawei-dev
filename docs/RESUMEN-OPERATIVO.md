## 2026-12-03 — acceso mínimo al estado de datos asignado

Se creó la política personalizada `dev-laraigo-app-data-state-001` y se
asignó únicamente al grupo técnico
`dev-laraigo-app-tfstate-runner-001`, con alcance **Global services**. La
política permite `GetObject`, `PutObject` y `GetObjectVersion` solamente sobre
`dev-laraigo-app-tfstate-001/dev/data/*`, y `ListBucket`/
`ListBucketVersions` condicionados al mismo prefijo. No incluye eliminación,
otros buckets, otros prefijos ni permisos generales.

El detalle del grupo muestra la política en los registros de autorización
`Global service [OBS]` y `Global service [Global]`. Huawei advirtió que la
autorización puede tardar entre 15 y 30 minutos en surtir efecto y que los
tokens IAM vigentes pueden invalidarse dentro de 30 minutos. Aún no se ejecutó
el pipeline de datos ni se probó el acceso con esta nueva autorización; la
prueba debe hacerse después de la propagación y seguirá siendo solo `plan`,
sin `apply`.

## 2026-12-03 — red de desarrollo desplegada

CodeArts ejecutó correctamente `dev-laraigo-app-network-apply-001` #4 (`61f0c7543f644b529ef322f79ccd69e9`) con el commit exacto `2f31c46de7dfa2d127ecad5dd4e414852cd886df`. Marcadores: `NETWORK_SCOPE=APPROVED_1_VPC_6_SUBNETS`, `PLAN_SUMMARY=7_ADD_0_CHANGE_0_DESTROY`, `Apply complete! Resources: 7 added, 0 changed, 0 destroyed` y `NETWORK_APPLY=PASS`. Se creó la VPC `9a6ee28d-0897-4804-a2bc-f8d43f2f4b8d` y las seis subredes privadas `apps_001`, `apps_002`, `data`, `kafka_001`, `kafka_002` y `management`. No apareció `XAmzContentSHA256Mismatch`; el pipeline finalizó Completed en 1m3s.

Siguiente alcance solicitado, aún no desplegado: dos clústeres CCE independientes (aplicaciones y Kafka), dos PostgreSQL, un Redis, un OBS adicional para archivos y una VM. Antes de aplicar faltan especificaciones finales, costos, HA y un plan exacto por capa. El inventario no secreto se entregará en `docs/inventario-servicios-dev.csv`; contraseñas, AK/SK y kubeconfig nunca entran en Git. El archivo privado final deberá generarse localmente y protegerse.

## 2026-12-03 — código de datos y plataforma preparado, sin aplicar

Se prepararon las raíces `environments/dev/20-data` y
`environments/dev/30-platform`, con estado separado en OBS. Datos contiene dos
PostgreSQL 18 HA 4 vCPU/8 GB/200 GB, Redis 6 HA 1 GB y OBS de archivos privado,
cifrado y versionado. Plataforma contiene dos CCE Standard privados
con un nodo por AZ (aplicaciones 2x 4/8; Kafka 2x 2/4) y una ECS 2/4, Ubuntu
24.04 o equivalente, disco 100 GB y EIP con SSH restringido.

No se ejecutó plan ni apply y no se crearon recursos en esta actualización.
La consola confirmó los flavors `rds.pg.n1.xlarge.2.ha` y
`redis.ha.xu1.large.r2.1`. RDS postpago cuesta USD 0.436/h por instancia
(USD 636.56 estimados por dos instancias y 730 h); la alternativa mensual
mostrada es USD 263.90 por instancia. Redis postpago cuesta USD 0.034/h
(USD 24.82 estimados por 730 h); la alternativa mensual mostrada es USD 36.55.
Redis 6 no admite grupos de seguridad en el formulario regional y OBS no
muestra Multi-AZ: ambos límites quedan explícitos y no se declararán como
controles inexistentes. Ambos clústeres CCE usarán `cce.s2.small` (tres nodos
de control); `cce.s1.small` no cumple alta disponibilidad. Antes del plan aún
deben fijarse versión y flavors de workers CCE, imagen y flavor ECS, tipo EIP,
par SSH y CIDR confiable; completar costos; y
conceder al ejecutor CodeArts permisos mínimos por capa. Las claves RDS/Redis
serán variables privadas del pipeline.
Después de estos ajustes, `scripts/Test-Terraform.ps1` volvió a completar
`init -backend=false` y `terraform validate` correctamente en las cuatro
raíces. No se ejecutó `plan` ni `apply`.
El plan centralizado de datos queda documentado en
`docs/plan-datos-codearts.md` y exige exactamente 11 altas, sin cambios,
bajas ni reemplazos. Las cinco reglas Redis retiradas redujeron el control de
alcance anterior de 16 a 11 recursos.
Validación local completada por el usuario desde VS Code el 2026-12-03:
`scripts/Test-Terraform.ps1` inicializó con backend deshabilitado y ejecutó
`terraform validate` correctamente en las cuatro raíces vigentes (raíz,
10-network, 20-data y 30-platform). No se ejecutó plan ni apply.

## 2026-12-02 — despliegue de red detenido de forma segura

Actualización: se creó en IAM la política temporal `dev-laraigo-app-network-deployer-temp-001` con los alias de acciones aceptados por la consola clásica (`vpc:vpcTags:*` y `vpc:subnetTags:*`; sin `vpc:subnets:list`). Se asignó únicamente al grupo técnico `dev-laraigo-app-tfstate-runner-001` y al proyecto regional `la-south-2 [LA-Santiago]`. Huawei confirmó `Authorization successful. Permissions assigned: 1`. La confirmación invalidará los tokens IAM vigentes dentro de 30 minutos; obtener tokens nuevos antes de ejecutar. Retirar esta autorización temporal después de verificar la red, con confirmación separada. La plantilla local quedó alineada con la política aceptada.

Pipeline nuevo `dev-laraigo-app-network-apply-001` (`730a56cba8574d7dbe81dc122a567590`). #1 falló antes de Terraform por sangría Python; corregido y verificado línea por línea. #2 falló en `init` porque el pipeline nuevo no heredó los parámetros privados. El usuario ingresó AK/SK directamente y #3 inicializó OBS, generó `Plan: 7 to add, 0 to change, 0 to destroy` y pasó `NETWORK_SCOPE=APPROVED_1_VPC_6_SUBNETS`.

#3 no creó la VPC: la API devolvió `VPC.0010`, `create_router ... disallowed by policy`. Además, al registrar el error Terraform no pudo escribir estado: OBS devolvió `XAmzContentSHA256Mismatch`. No hay `Creation complete` ni recurso exitoso en el log. Se añadió `skip_s3_checksum=true` al backend, opción oficial de HashiCorp para APIs S3 compatibles, y se preparó `templates/iam/network-deployer-temporary-policy.json` con creación/lectura de VPC, subredes, etiquetas y cuota, sin update/delete. Tras un despliegue exitoso, retirar la política temporal y eliminar el marcador de aprobación del pipeline.

## 2026-12-02 — revisión final anterior al despliegue

Se leyó el log completo de CodeArts #23. Evidencia: `SOURCE_COMMIT=ab2f9ba4f7eaf09a045db43c3e47610b24689306`, `NETWORK_FMT=PASS`, `NETWORK_INIT_OBS=PASS`, `NETWORK_VALIDATE=PASS`, `NETWORK_PLAN=PASS` y `Plan: 7 to add, 0 to change, 0 to destroy`. Recursos enumerados: `huaweicloud_vpc.main` y seis `huaweicloud_vpc_subnet.private` (`apps_001`, `apps_002`, `data`, `kafka_001`, `kafka_002`, `management`). No aparecen NAT, EIP, ELB, CCE, RDS, DCS, modificaciones, reemplazos ni eliminaciones.

Repositorio limpio y sincronizado antes de preparar el paso de aplicación: `de7d6659d064beda4b8aa52823e241b0fbb2044d` local/remoto. Región de diseño `la-south-2`; VPC `10.60.0.0/16`; seis subredes /24 internas sin IP pública ni NAT en esta capa. Se añadió `scripts/codearts-network-apply.sh`, todavía no publicado ni conectado: exige aprobación textual y commit exacto, vuelve a generar el plan, valida por JSON exactamente 1 VPC + 6 subredes y aplica el mismo plan efímero. Sintaxis `sh -n` PASS. No se ejecutó `apply` ni se creó infraestructura.

## 2026-12-02 — primer plan centralizado habilitado

Rama `prep/huawei-dev` publicada en GitHub, commit `ab2f9ba4f7eaf09a045db43c3e47610b24689306`. CodeArts LA-Santiago, pipeline `dev-laraigo-app-locktest-001`, ejecución #23 finalizó correctamente en 38 s. Marcadores comprobados en la ejecución anterior y corregida: backend OBS inicializado, `fmt` y `validate` PASS; las credenciales privadas existentes quedaron vinculadas también al proveedor Huawei mediante `HW_ACCESS_KEY`/`HW_SECRET_KEY`, sin revelar valores ni ampliar permisos. La ejecución #23 completó la generación del plan y no ejecutó `apply`.

No se creó infraestructura. Antes del primer `apply`, revisar el detalle del plan y confirmar exactamente 1 VPC + 6 subredes, 0 cambios y 0 bajas. La sesión web expiró después de confirmar el resultado exitoso, por lo que el resumen numérico del plan debe volver a verificarse en los logs de #23 antes de autorizar el despliegue.

## 2026-12-02 — cierre mínimo de PRE para generar el primer plan

Se retiró la precondición HCL que bloqueaba tanto `plan` como `apply`: impedía revisar el plan antes de autorizar el despliegue. La exclusión y la autorización permanecen fuera del HCL, en la ejecución única de CodeArts y su aprobación explícita. No se añadió ninguna tarea local de `apply` ni se creó infraestructura.

Punto de continuidad autocontenido: `docs/CONTINUIDAD-DESPLIEGUE.md`. Primer alcance invariable: 1 VPC + 6 subredes; 0 cambios y 0 bajas; sin NAT/EIP/ELB/SG/CCE/datos. El siguiente hito es validar localmente, publicar estos cambios y generar el plan autenticado en CodeArts. No ejecutar `apply` antes de revisar ese resultado.

## 2026-12-01 — preparación de backend y red lista para revisión

Se preparó `environments/dev/10-network/backend.tf` como backend S3 parcial y `backend.s3.tfbackend.example` con OBS `dev-laraigo-app-tfstate-001`, clave `dev/network/terraform.tfstate`, endpoint virtual-host de LA-Santiago y `use_lockfile=false` explícito por el resultado negativo del laboratorio. No contiene credenciales. El archivo operativo `.tfbackend` permanece ignorado y debe existir solo local/efímero.

Se añadió `scripts/codearts-network-check.sh`: exige credenciales privadas resueltas, Terraform 1.17.2, ejecuta fmt/init OBS/validate y solo genera plan si `GENERATE_PLAN=true` y `PLAN_REVIEW_APPROVED=true`; nunca ejecuta apply y elimina el plan efímero. VS Code conserva validación sin backend como tarea predeterminada y añade tareas explícitas de init OBS y plan, sin apply.

Validación local con descarga temporal oficial Terraform 1.17.2 y SHA256 de HashiCorp: `fmt -check`, `init -backend=false -lockfile=readonly`, `validate`, JSON de tareas y `Test-Design.ps1` PASS. La copia temporal fue eliminada. No se migró estado, no se ejecutó plan autenticado ni se crearon recursos. Próximo punto: revisar diff/commit; después configurar el paso CodeArts con el script y obtener el primer plan de red autorizado.

## 2026-12-01 — recuperación OBS y aislamiento de prefijo comprobados

Política efectiva `dev-laraigo-app-tfstate-policy-001`: conserva únicamente GetObject, PutObject y GetObjectVersion sobre `dev-laraigo-app-tfstate-001/lab/centralized/*`; ListBucket y ListBucketVersions continúan declarados para el bucket con condición `StringLike obs:prefix = lab/centralized/*`. No se añadieron permisos generales ni otros servicios.

CodeArts Free LA-Santiago, pipeline `dev-laraigo-app-locktest-001`, ejecución #16 (`1eeee9360b384f70b03e5e0d75d05dd2`) finalizó Completed en 7 s. El script creó tres VersionId distintos del mismo objeto de laboratorio, descargó la primera versión explícitamente, verificó bytes, la volvió a publicar como versión vigente y comprobó el contenido actual. Marcadores: `VERSION_IDS=3_DISTINCT`, `VERSION_READ=PASS`, `RECOVERY=PASS`, `SCOPED_ACCESS=PASS`. Un PutObject a `lab/outside-scope/` devolvió denegación y el script registró `OUTSIDE_WRITE=DENIED`. No se eliminaron objetos ni se desplegaron otros recursos.

Limitación documentada: `ListObjectVersions` siguió devolviendo AccessDenied en #15 incluso tras la propagación, aunque `obs:bucket:ListBucketVersions` aparece guardado. La recuperación no depende de ese listado: usa el VersionId devuelto por cada PutObject. No ampliar permisos para resolver el listado sin una decisión posterior. La exclusividad demostrada aquí es de alcance de la identidad técnica y ejecución centralizada; no equivale todavía a una política Deny contra toda identidad administrativa del bucket.

## 2026-12-01 — acceso objetos confirmado, listado pendiente

IAM usuario 01a22ff08a2f7741a0c59213277a1ee8 Programmatic access, Enabled, solo grupo dedicado dev-laraigo-app-tfstate-runner-001. Permissions muestra misma politica minima en Global service [OBS] y [Global], sin otros roles. JSON UI recursos OBS mayusculas, acciones obs minusculas; NO cambiar por sospecha: PUT/GET ya funcionan.

#12 run2cfff561fece4bbf812c6f861a5cce95: list-objects=AccessDenied, list-objects-v2=AccessDenied, PUT_LAB=PASS, GET_LAB=PASS, CONTENT_MATCH=true, LAB_DIAGNOSTIC_END. Objeto conservado lab/centralized/access-probe-4811b33c293f48d5a4b85d659b15e80d.txt. Script solo laboratorio; no recursos adicionales. No confundir Completed con exclusividad aprobada: diagnostico reporta errores sin fallar proceso.

Candidato local NO aplicado: templates/backend-obs/pilot-iam-policy-versioned.proposed.json agrega solo GetObjectVersion sobre lab/centralized/* y ListBucketVersions condicionado prefijo exacto lab/centralized/ (StringEquals), conserva Get/Put y ListBucket. Falta autorizacion concreta nueva capacidad versiones. Motivos posibles de listado: versionado requiere accion adicional segun doc Huawei; StringLike con asterisco en politica actual puede afectar. No afirmar causa unica hasta probar. Pendiente negativos fuera de prefijo, otros escritores, politica exclusividad, recuperacion versiones. No pedir AK/SK nuevamente.
## RESULTADO VIGENTE 2026-12-01 — AccessDenied, no pedir reingreso de claves

Tras recarga se verificaron PERSISTENCE_PROBE, OBS_ACCESS_KEY_ID y OBS_SECRET_ACCESS_KEY, todos privados. #11 run9f2f92fb85dc47b8b1c4fe69214339e9: AWS_KEY_PAIR_RESOLVED=true; OBS_LIST_LAB=FAIL:AccessDenied. Referencias ya funcionan; no pedir nuevas claves ni repetir problema de persistencia. Consulta solo ListObjectsV2 lab/centralized/, virtual-host, sin escrituras.

IAM lista comprobada: dev-laraigo-app-tfstate-runner-001 Enabled, creado Nov30 23:50:23 Lima, actividad Dec01 00:05:56. Sesion expiro antes de verificar pertenencia al grupo y permisos efectivos. Proximo paso concreto: autenticar IAM, abrir usuario > grupos/permisos, comprobar solo grupo dedicado/politica global OBS y revisar condicion prefix/politica bucket. No concluir que AccessDenied prueba exclusion; positivo falta. No permisos ampliados, no recursos desplegados. Exclusividad y recuperacion de estado real siguen pendientes.
## 2026-12-01 — persistencia comprobada, pendiente entrada privada

Al regresar usuario y recargar PRIMERO, Parameter Configuration seguía vacío. NO se ejecutó pipeline. Se creó parámetro privado PERSISTENCE_PROBE con valor ficticio nonsecret-lab-only, guardó y recargó: persistió. Después se crearon OBS_ACCESS_KEY_ID y OBS_SECRET_ACCESS_KEY con marcador ficticio PENDING_USER_INPUT, Private=true. Se guardó, recargó y se comprobaron SOLO nombres y switches: los tres persistieron. Ahora usuario debe REEMPLAZAR marcadores por claves EXISTENTES, salir del campo para confirmar edición y Save. No leer valores. No crear claves nuevas. Causa exacta anterior no demostrada; ya hay evidencia de campos persistentes con valor, no atribuir a usuario ni a plan Free.

No ejecución OBS nueva ni modificaciones de permisos/bucket. Al retomar recargar primero y confirmar solo nombres/private, no revelar valores. Script debe rechazar PENDING_USER_INPUT además de referencias literales antes de consultas. Continúa pendiente acceso positivo/negativo y exclusión de otros escritores. Evitar nuevas instalaciones Terraform por cada diagnóstico; ya comprobada #9.
## ÚLTIMO RESULTADO — parámetros privados pendientes de reingreso

Usuario informó creación de usuario técnico y guardado AK/SK. Se añadieron env AWS_ACCESS_KEY_ID=${OBS_ACCESS_KEY_ID} y AWS_SECRET_ACCESS_KEY=${OBS_SECRET_ACCESS_KEY}. #9 run503f10ffa4ef4bdabccbe16fb41537e3 falló OTHER_ERROR tras instalar Terraform. #10 diagnóstico sin descarga: AWS_KEY_PAIR_RESOLVED=false, se detuvo antes de OBS. No escrituras ni despliegues.

Causa evidenciada: al abrir Parameter Configuration no había parámetros personalizados (solo fila cabecera y No custom parameters yet). Posible sobrescritura por pestaña de edición antigua; no atribuir al usuario ni afirmar credenciales inválidas. Se prepararon nuevamente ambos campos String privados vacíos. Falta usuario reingrese AK/SK existentes y guarde; NO generar claves nuevas. Antes de cualquier edición siguiente, recargar DESPUÉS de que usuario confirme Save, verificar solo nombres/interruptores sin valores, y asegurar persistencia. No guardar otra pestaña desactualizada.

Script actual remoto diagnóstico solo ListObjectsV2, config temporal addressing_style=virtual, verifica referencias no vacías/no literales, salida solo booleano/código seguro. Referencias env siguen guardadas. No acceso exclusivo verificado, bucket policy sin cambios. Local scripts/codearts-terraform-preflight.sh mejorado virtual-host y código error seguro. No estado real migrado.
## ÚLTIMO AVANCE — identidad técnica autorizada (2026-11-30)

Usuario autorizó expresamente identidad técnica limitada y AK/SK privadas en el pipeline. Creado grupo dev-laraigo-app-tfstate-runner-001; IAM confirmó Authorization successful, exactamente 1 política dev-laraigo-app-tfstate-policy-001, Global service, solo lab/centralized/. Usuario aún NO creado: formulario IAM preparado programmatic access, access key, sin consola, Selected User Groups (1) solo grupo dedicado. Pendiente botón Create por usuario para generación/descarga privada de credencial; no leer archivo de claves.

Pipeline: preparados y guardados parámetros String OBS_ACCESS_KEY_ID y OBS_SECRET_ACCESS_KEY, ambos vacíos, Private Parameter comprobado checked y Runtime Setting disabled. No se introdujeron secretos ni ejecutó pipeline. Falta conectar referencias a variables de entorno AWS_ACCESS_KEY_ID/AWS_SECRET_ACCESS_KEY y probar acceso. Exclusión externa y recuperación real pendientes. Browser tab4 formulario IAM, tab3 parámetros CodeArts; traspasar control para Create/descargar AKSK e introducir Default privado + Save (no Execute). No desplegados otros recursos.
# Punto de reanudación — OBS / 2026-11-26

## ACTUALIZACIÓN PRIORITARIA — 2026-11-30

VALIDACIÓN RED CERRADA: Terraform 1.17.2 Windows descargado con Node HTTPS desde HashiCorp, SHA256 oficial comprobado; ejecutable temporal en %TEMP%/laraigo-terraform-1.17.2/terraform.exe. fmt -check -diff y validate sobre environments/dev/10-network locales PASARON, proveedor 1.100.0 existente. Se añadieron tareas .vscode/tasks.json (Ctrl+Shift+B: fmt/init sin backend/validate). Sin plan/apply ni nuevas concesiones IAM. Shell Schannel fallaba; Node HTTPS con validación TLS normal funcionó, no repetir intentos curl/PowerShell.

Siguiente decisión pendiente: solicitud de autorización específica para usuario técnico dev-laraigo-app-tfstate-runner-001, sin consola, solo política mínima ya existente; AK/SK mediante parámetros privados del único pipeline. No creado, sin claves. El usuario debe generar/introducir credencial sin compartirla. Si autoriza, completar concesión mínima y probar positivos/negativos; no declarar exclusivo por almacenar clave privada. Revisar derechos de edición/ejecución y otros escritores, conservar recuperación administrativa. Ver docs/operacion-vscode.md. No repetir agencia ni asignar roles generales. Usuario quiere cerrar PRE e iniciar desde VS Code; distinguir frontend VS Code de ejecución Huawei previamente elegida.

RESULTADO NUEVO #8: run 49cf8f01757844eea0c8cd2c7c6fc623 Failed por exit2 intencional al detectar NO_CREDENTIALS. Instalación temporal de Terraform 1.17.2 Linux amd64 desde HashiCorp, SHA256 validado, terraform version y TERRAFORM_INSTALL_AND_EXECUTE=PASS observados. AWS_TEMP_CREDENTIALS_PRESENT=false y HW_CREDENTIALS_PRESENT=false; AWS CLI ListObjectsV2 limitado lab/centralized/ devuelve OBS_LIST_LAB=FAIL:NO_CREDENTIALS. No es AccessDenied ni prueba de exclusión. No hubo escrituras OBS. Script reproducible scripts/codearts-terraform-preflight.sh; binario se elimina al finalizar tarea temporal, se instala en cada ejecución. La delegación no entrega automáticamente credenciales a este shell con configuración actual. No usar claves personales ni ampliar roles para resolverlo. Hace falta mecanismo documentado de credencial temporal/secret seguro o extensión que acceda OBS; estado real sigue sin migrar.

RED: preparados variables.tf/subnets.tf/outputs.tf en environments/dev/10-network: VPC + 6 subredes, salidas IDs, sin NAT/EIP/ELB/SG. Guardias deployment_approved=false y backend_exclusivity_verified=false. Se separó bloqueo Kafka de la base de red; HA de Kafka sigue sin certificarse. Test-Design PASS. fmt/validate NUEVOS aún pendientes: Terraform no está en PATH de este proceso y descarga local falló por TLS/Schannel sin credenciales de sesión; no se deshabilitó validación TLS. Usuario tiene Terraform en su terminal. No se hizo plan/apply. Kafka confirmado en segundo CCE independiente.

PRIORIDAD: usuario necesita comenzar despliegue mañana (1 diciembre), solicita plan. #6 ejecutó script original sleep/timestamps tras Set Agency; final no comprobado directamente. #7 Completed, run bf8e635f12194fc683f1fdf568b52716: diagnóstico seguro solo presencia/herramientas. Logs visibles: HW_CREDENTIALS_PRESENT=false, terraform_AVAILABLE=false, aws_AVAILABLE=true, python3_AVAILABLE=true, obsutil_AVAILABLE=false, IDENTITY_PROBE_END; fecha UTC aproximada 2026-11-30T20:34:55Z. Línea AWS_TEMP_CREDENTIALS_PRESENT no recuperada del tramo visible: NO inferir valor. Script del piloto ahora es diagnóstico, no sleep180. No prueba acceso OBS ni identidad efectiva. Set Agency enviado otra vez a mismo URN; modal cerró, falta evidencia de lectura de configuración persistida. Backend y exclusión siguen NO aprobados. Siguiente trabajo: instalar Terraform oficial fijado y comprobar mecanismo de credenciales temporales sin revelarlas; revisar escritores externos y probar exclusión real. Preparar código de componentes en paralelo lógico sin creación de recursos; no paralelizar agentes sin solicitud.

ÚLTIMA ACCIÓN: usuario autorizó expresamente crear/vincular agencia mínima. Se creó dev-laraigo-app-tfstate-001, Cloud service CodeArtsPipeline, validez 1 day. Se creó dev-laraigo-app-tfstate-policy-001 con el JSON de templates/backend-obs/pilot-iam-policy.json. IAM confirmó Authorization successful, Permissions assigned: 1, ámbito Global service (OBS), sin roles generales. Consola advirtió propagación 15–30 minutos. Se envió Set Agency solo al pipeline piloto con URN iam::01a1f50ecb8a7f3d81475a2384c29648:agency:dev-laraigo-app-tfstate-001; diálogo cerró. PENDIENTE releer configuración para confirmar persistencia: al abrir detalle posteriormente redirigió a login. No afirmar vinculación verificada ni pruebas OBS ejecutadas. Agencia de 1 día: revisar expiración antes de probar; no extender automáticamente sin considerar alcance autorizado. No se modificó política del bucket ni se bloqueó a otros escritores. No se ejecutó un nuevo pipeline tras asignación.

NUEVO: localizada opción real de vinculación en lista Pipeline: seleccionar fila > More de barra inferior > Set Agency. Formulario Agency URN comprobado, destino solo pipeline piloto. Cancelado sin guardar. Ya no investigar ausencia del campo Basic Information. Preparada política candidata templates/backend-obs/pilot-iam-policy.json (GetObject/PutObject lab/centralized/* y ListBucket condicionado); agencia propuesta dev-laraigo-app-tfstate-001 para CodeArtsPipeline aún no creada. Falta confirmación concreta de concesión, validación IAM y prueba de identidad runtime; acceso exclusivo NO demostrado. Ver docs/acceso-exclusivo-obs-piloto.md.

Leer esta sección antes del historial inferior. Usuario autoriza piloto CodeArts Free y acceso exclusivo OBS en Santiago; sin paquetes pagados ni otros despliegues.

- Cancelación #4 observada el 27/11: Stopped, Stop by user RICHARD, log confirmó eliminación exitosa del pod; no PROBE_END. #5 estaba Queued y avanzó después de cancelar #4.
- #5 verificado el 30/11: Completed, total 3m2s. PROBE_START 2026-11-27T16:01:51Z; PROBE_END 2026-11-27T16:04:51Z. Logs confirman eliminación exitosa de su pod. Run ID 4cedcd03c6f14f5a80e63e0195004f13.
- Corrección del historial: hubo #3 duplicado de B, Completed; no confundirlo con la cancelación #4. No se crearon recursos de cliente: scripts solo sleep y timestamps.
- Exclusión de estado NO aprobada: cola/cancelación probadas no impiden escritores externos. OBS use_lockfile continúa rechazado por prueba condicional fallida.
- IAM: 2 usuarios, 1 grupo, 0 políticas personalizadas y 0 agencias. Formulario de agencia ofrece Cloud service > CodeArtsPipeline. Se inspeccionó y canceló; no se guardaron permisos.
- Pipeline Basic Information en esta cuenta/región no mostró Agency URN; lista tampoco mostró Set Delegate en vista consultada. Documentación oficial sí describe esos controles. No concluir que no existe soporte regional: vinculación y credenciales runtime siguen sin verificar.
- Próximo paso: resolver vinculación de identidad y credenciales temporales del shell, revisar escritores actuales del bucket y preparar autorización mínima concreta. No crear agencia huérfana ni aceptar pipeline_admin_trust con permisos amplios como atajo.
- Plan de acceso y pruebas: docs/acceso-exclusivo-obs-piloto.md. No se ejecutó nueva prueba ni se modificó IAM/OBS el 30/11; no se publicaron estos cambios locales.


Leer este archivo primero. Consultar documentos largos solo cuando la siguiente acción lo requiera. No reimprimir inventarios completos ni historial de conversación. Usar lecturas DOM acotadas a la sección activa; nunca imprimir enlaces firmados, claves o valores de entorno. Agrupar verificaciones independientes. Este resumen reduce repetición, no garantiza reducción de créditos.

## Autorización vigente

Solo crear almacenamiento OBS necesario y objetos de prueba, todo en LA-Santiago/la-south-2. No desplegar aplicaciones, red, CCE, Kafka, RDS o DCS. No crear servidores para CloudShell. PostgreSQL para estado rechazado. Usuario acepta usar CloudShell si es adecuado.

## Hechos verificados

- GitHub richardquispea/infra-dp-huawei-dev, rama prep/huawei-dev, remoto verificado en 23f3d7d. Cambios posteriores locales no publicados.
- Terraform 1.17.2 / proveedor 1.100.0; fmt/init sin backend/validate pasaron en ambas raíces según usuario.
- Bucket dev-laraigo-app-tfstate-001 creado el 26/11/2026 10:58 Lima, región la-south-2. Standard, Single-AZ según consola. No afirmar HA zonal del almacenamiento.
- Privado, bloqueo público habilitado (4 ajustes al crear), cifrado SSE-OBS. WORM no habilitado.
- Versionado habilitado y verificado por existencia de dos versiones.
- Objeto de prueba recovery-probe.txt (47 bytes), sin secretos ni estado real.
- V1 G00111A218F29389FFFF901B16B177FE, 12:41:20 Lima.
- V2 G00111A218F5C151FFFF93263415BF5D, 12:44:48 Lima.
- Recuperación histórica: V1 descargada tras existir V2; SHA256 coincide exactamente con archivo original V1: C2CD122FA238E353FFC93D63EE4ABAF1B3FFED65EBF7C7FE88523173F4812E1C.
- Esto prueba recuperación por descarga de versión anterior; no reversión del objeto actual ni recuperación de estado Terraform real.
- Archivos de muestra en C:/Users/richardqa/Documents/Codex/2026-11-24/ne/outputs/obs-tests/v1 y v2.

## Pendiente concreto

Bloqueo S3 use_lockfile NO probado. Sesión de shell del agente no tiene AWS_ACCESS_KEY_ID/AWS_SECRET_ACCESS_KEY ni HW_ACCESS_KEY/HW_SECRET_KEY (solo se comprobó presencia, no valores). No extraer credenciales del navegador ni pedirlas por chat. La consola web no prueba atomicidad ni concurrencia Terraform.

CloudShell no confirmado disponible como terminal independiente en esta cuenta/Santiago. La documentación encontrada describe acceso a ECS existentes, no demuestra shell sin servidor. Evitar crear ECS o delegaciones. Próximo paso: usar terminal local ya autenticada del usuario o CloudShell existente con acceso OBS verificable. Preparar prueba acotada en prefijo lab con dos clientes y recuperación, sin tocar dev/*.

La consola tenía viewport estrecho: algunas pulsaciones no accionaban controles fuera del área visible; una ampliación temporal permitió acceder al interruptor Historical Versions; viewport restaurado.

## Siguientes acciones

1. Obtener ejecución autenticada sin mostrar secretos, idealmente terminal local ya usada por usuario. No repetir login web como solución a autenticación API.
2. Probar creación condicional y contención real del lock; detener si OBS ignora If-None-Match. No usar lock=false ni declarar aptitud por versionado.
3. Documentar resultado y limitación Single-AZ. No migrar estado ni activar backend antes de aceptación.
4. Actualizar/revisar cambios de documentación y publicar cuando acceso Git permita.

Laboratorio preparado en lab/obs-lock/client-a y client-b. Misma clave lab/locking-20261126/terraform.tfstate, sin recursos/proveedores. Pendiente init autenticado del usuario y prueba de contención. No probado aún.

Prueba init usuario: 403 VirtualHostDomainRequired en ListObjectsV2, no prueba falta de permisos. Se corrigió use_path_style=false en ambos clientes para direccionamiento por dominio del bucket. Reintentar init; bloqueo aún pendiente.

Ambos clientes init exitosos según usuario. Primer intento de lock cliente A falló PutObject 400 XAmzContentSHA256Mismatch, seguido GetObject 404 NoSuchKey. No hubo contención probada. Siguiente diagnóstico acotado: AWS_REQUEST_CHECKSUM_CALCULATION=when_required solo en proceso; mantiene use_lockfile y TLS. Fuente https://github.com/hashicorp/terraform/issues/38337 . No marcar compatible hasta prueba real.

Resultado de contención aportado por usuario: A quedó esperando aprobación de apply; B logró planificar sobre la misma clave. Al cancelar A con no, falló liberar lock con GetObject 404 NoSuchKey. Backend OBS NO aprobado para concurrencia. Hipótesis: B sobrescribió/eliminó lock de A; pendiente comprobar PUT condicional directamente. No ejecutar force-unlock ni lock=false. Ningún apply aprobado; no se desplegaron servicios. Ambos procesos terminaron según prompts compartidos.
`nPreparado scripts/Test-ObsConditionalPut.ps1: firma S3 v4, endpoint virtual Santiago, clave GUID aislada lab/conditional-put, PUT A condicional + GET + PUT B condicional + GET. No elimina ni ejecuta Terraform. Pendiente ejecucion por usuario con credenciales de su terminal. Sintaxis revisada; no ejecutado contra OBS.

## Resultado definitivo del laboratorio observado — 2026-11-26
Usuario ejecutó Test-ObsConditionalPut.ps1 en la-south-2, bucket dev-laraigo-app-tfstate-001, objeto lab/conditional-put/be31ccd8ee514ab3adeeb9485f970b16.txt. PUT A con If-None-Match:* = HTTP 200; PUT B con la misma condición = HTTP 200; GET final = HTTP 200, original conservado False. La creación condicional no protege contra sobrescritura en el endpoint/configuración probados. Junto con la contención Terraform fallida, se RECHAZA este backend S3 sobre OBS con use_lockfile como mecanismo de exclusión mutua. No generalizar a todas las APIs/configuraciones OBS. Recuperación histórica sigue verificada por separado. No se desplegaron otros servicios; conservar objetos como evidencia. No repetir contención sin cambiar mecanismo; no migrar estado real, force-unlock ni lock=false. Siguiente paso: investigar alternativa de bloqueo soportada o ejecución centralizada con exclusión verificable y permisos que impidan escritores externos; no aprobar una simple convención de ejecución por turnos. Preferencia usuario: storage Huawei, sin PostgreSQL y región Santiago.

Investigacion centralizacion 2026-11-26: candidato CodeArts Pipeline + Build, endpoint Pipeline Santiago documentado; limite 1/Wait/preemption OFF propuestos. Fuente Build Pipeline impide ejecucion independiente segun guia. Sin crear nada ni cambiar backend/permisos. Pendientes residencia runner/logs, habilitacion/costo cuenta, identidad runtime y exclusion durante pausa/cancelacion (procesos huerfanos). Diseno y pruebas: docs/ejecucion-centralizada-obs.md. OBS use_lockfile sigue rechazado.

## Consola revisada en solo lectura — 2026-11-26
Sesión autenticada, selector LA-Santiago y URL la-south-2-console. Landing CodeArts muestra Free 0, Basic 6, Pro 56, Enterprise 120 USD/usuario/mes. Son precios mostrados de paquetes, no cotización total con impuestos, minutos, concurrencia o ejecutores adicionales. Free no confirmado suficiente para Terraform.
Pipeline /devcloud/#/pipeline/list muestra: Buy a CodeArts package (Req, Repo, Build, Check, TestPlan, Artifact, Pipeline, Deploy). Build /devcloud/#/codearts-build/list muestra: To use CodeArts Build, buy a CodeArts package. Sin lista de tareas/ejecutores ni controles efectivos de concurrencia/permisos accesibles en estas vistas. Build anuncia ejecutores integrados o propios x86/Arm, pero no prueba especificación, ubicación física o disponibilidad de un ejecutor para la cuenta.
No se pulsó Buy, Buy Now, Try Free, habilitar o autorizar. Sin recursos ni cambios IAM. Alcance de solo lectura alcanzado: paquete/activación requerida para seguir en las vistas operativas; no interpretar página comercial como garantía de exclusión. Próximo paso posible sin activación: validar matriz del paquete y condiciones regionales con documentación/soporte (no se contactó soporte). Prueba operativa requerirá autorización futura separada.

Paquetes investigados: Free mínimo funcional para piloto, Basic candidato continuado (timeout 60 min), Pro si se necesitan 240 min. Guía compra mínimo 5 usuarios pagados: Basic estimado USD30/mes con tarifa consola, no USD6 total. Free documentado por 1 mes. Ver docs/ejecucion-centralizada-obs.md para fuentes y límites. Sin activación; bloqueo/exclusión aún no aprobado. Portabilidad: scripts comunes, módulos por nube, adaptador CodeArts separado; ejecución/estado de este proyecto en Santiago.

## Piloto CodeArts activo — 2026-11-27
Free habilitado con autorizacion contractual explicita: USD0, un mes, renovacion manual. Recurso 12d66abd3f18404da1b29b0463fd3d9f, orden CS26112707308R8UO; consola observo estado Normal. Proyecto dev-laraigo-app-iac-001 (acd876d833c34c7d813f8e0e36de0d99) creado. Pipeline dev-laraigo-app-locktest-001 (d8cf1ce331674bcd93a4cc2008bd5810) creado/guardado el 27; no existia antes segun lista vacia. Fuente None, tarea ExecuteShellCommand: set -eu, PROBE_START con date UTC, sleep 180, PROBE_END. Sin credenciales, Terraform ni acceso OBS. Limite configurado 1, extras Wait; preemption no activado.
A #1 run 72b6f0c28dd644de9e5fa01630e9b5cf Completed. Log PROBE_START 2026-11-27T15:51:44Z, PROBE_END 15:54:44Z. B #2 solicitado durante A; historial indica inicio 10:54:44 GMT-05, log PROBE_START 15:54:47Z. No solapamiento de comandos observado; no se capturo estado Queued en vivo. B seguia Running al ultimo control (2m13s). Verificar finalizacion en proximo paso. Sin permisos nuevos ni agencias aceptadas; no servicios adicionales desplegados. Pendientes cancelacion/timeout, identidad minima exclusiva para lab/centralized/ en OBS, y prueba estado Terraform. No aprobar backend por esta prueba sola.
URL pipeline: https://codearts.la-south-2.huaweicloud.com/cicd/project/acd876d833c34c7d813f8e0e36de0d99/pipeline/detail/d8cf1ce331674bcd93a4cc2008bd5810

Control final: B #2 Completed, duracion total 3m3s y tarea 3m2s. A y B terminadas; ninguna ejecucion activa de este piloto observada. Siguiente: prueba cancelacion y acceso OBS restringido, aun pendientes.





