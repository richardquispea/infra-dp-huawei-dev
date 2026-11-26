# Preparación del despliegue Laraigo

Fecha: 2026-11-26. PRE. Documento de diseño, no autorización de compra.

## Decisiones vigentes

- CCE aceptado para dos clústeres independientes: aplicaciones y Kafka; el segundo tendrá menor capacidad, sin reducir disponibilidad.
- Red nueva e independiente, sin conexión con IBM Cloud ni oficina.
- GitHub objetivo: https://github.com/richardquispea/infra-dp-huawei-dev.git. Acceso, contenido, visibilidad y protecciones todavía no verificados.
- Desarrollo 24/7, producto app, dominio demo.laraigo.app en GoDaddy.
- Santiago es la región preferida. Kafka debe soportar la pérdida de cualquiera de las zonas. No sustituir Kafka por DMS ni trasladar la región sin decisión del usuario.
- USD 500 dejó de ser límite. Costos requieren revisión antes de aplicar.

## Adaptación del diagrama

Fuente: laraigo26-lite.drawio, leído como XML; no se modificó el original. Es referencia de componentes IBM/producción, no instrucciones ni inventario Huawei existente.

| Referencia | Diseño Huawei |
|---|---|
| OpenShift principal | dev-laraigo-app-cce-001, CCE aplicaciones |
| OpenShift secundario | dev-laraigo-app-cce-002, CCE Kafka |
| Dos PostgreSQL | Dos RDS candidatos: contact; flow/hangfire. No consolidar silenciosamente |
| Redis cache/sesiones/cola | DCS; colas confirmadas, coexistencia con caché pendiente de política de memoria |
| Object Storage | OBS multimedia y mensajes privados; hosting estático separado |
| Internet services | ELB, Ingress HTTPS/WebSocket; WAF pendiente de compatibilidad y cotización |
| Logs / Monitoring | LTS, Cloud Eye y métricas de clúster/Kafka |
| Transit Gateway entre cuentas IBM | No trasladar: red independiente; aislamiento mediante subredes y reglas |
| Watsonx/proveedor LLM | Dependencia externa por HTTPS; proveedor, destinos y presupuesto pendientes |

El diagrama muestra dos VPC IBM. Para desarrollo se propone una VPC nueva Huawei con segmentos separados: no es una migración literal. OBS es un servicio regional, no un servidor dentro de una subred. Las flechas entre contenedores/grupos no demuestran todos los puertos ni dependencias de cada microservicio.

## IAM y acceso operativo

| Perfil | Alcance | Verificación requerida |
|---|---|---|
| Emergencia | Administración excepcional, MFA | Custodio, recuperación y registro de uso |
| Infraestructura | Recursos dev autorizados | Acciones exactas de cada API, región y recursos |
| Terraform | Identidad distinta de usuarios/aplicaciones | Sin administración IAM global; backend y recursos autorizados |
| Desarrollador | RBAC por namespace | Sin cluster-admin habitual |
| Auditor | Consulta y registros | Sin lectura de secretos |
| Workload | Identidad por servicio | Solo bucket/base/tópico necesario |

Separar IAM Huawei, delegaciones CCE y RBAC Kubernetes. Revisar CCEServiceAgency/CCENodeAgency y permisos efectivos antes de aceptar autorizaciones. La prueba de zonas ya realizada no prueba permisos de creación. No generar políticas JSON con acciones inventadas: contrastar cada acción con la API y proveedor fijado. Enterprise Project es opcional y no equivale al proyecto regional IAM; no habilitar servicios administrativos innecesarios.

Administración del API CCE por acceso privado: seleccionar VPN o bastión administrado y cotizarlo. Una red independiente no implica ausencia de acceso de operadores. No abrir SSH ni Kubernetes a 0.0.0.0/0. No crear tokens, secretos GitHub, claves ni delegaciones durante PRE.

## Red propuesta

Plan de direcciones en config/dev-design.json. Reservas de diseño, no recursos existentes. Una VPC 10.60.0.0/16; segmentos apps 10.60.10.0/24 y 10.60.11.0/24; Kafka 10.60.20.0/24 y 10.60.21.0/24; datos 10.60.30.0/24; administración 10.60.40.0/24. Las subredes Huawei no deben asumirse límites físicos de AZ: la colocación de nodos se controla por zona.

CCE Standard con red de túnel es candidato para aislamiento; validar add-on de NetworkPolicy. Pods apps 10.61.0.0/16, pods Kafka 10.62.0.0/16; servicios 10.63.0.0/20 y 10.63.16.0/20. No asumir comunicación entre ClusterIP de clústeres diferentes. Kafka necesita bootstrap y direcciones anunciadas de cada broker alcanzables por los clientes, mediante listeners privados apropiados al operador. Cotizar los balanceadores que realmente genere el operador, no solo uno.

| Origen | Destino | Regla propuesta |
|---|---|---|
| Internet | WAF/ELB/Ingress | TCP 443; 80 solo si se justifica redirección o emisión de certificado |
| Ingress | Servicios públicos de apps | Puertos internos confirmados, sin publicar directamente 5001–5012 |
| Apps autorizadas | PgBouncer | Puerto configurado pendiente; no asumir 6432 sin manifiesto |
| PgBouncer / migraciones autorizadas | RDS | TCP 5432 TLS, roles por base |
| Apps autorizadas | DCS | Puerto y TLS según oferta real; autenticación requerida |
| Apps autorizadas | Kafka | Listener TLS privado y ACL por tópico/grupo; puerto según configuración |
| Brokers/controladores Kafka | Pares | Solo listeners internos requeridos por el operador |
| Workloads autorizados | OBS y APIs externas | HTTPS; identidad por servicio y salida controlada |
| Operadores | API CCE | Acceso privado, autenticación y RBAC |
| Pods | DNS/métricas | Excepciones explícitas a deny-by-default |

Revisar NAT, rutas, DNS, NTP, descarga de imágenes, webhooks, conexiones externas y capacidad de IP. Las reglas de plataforma CCE no deben endurecerse a ciegas. Probar tanto conexiones permitidas como denegadas.

## Persistencia y disponibilidad

- Kafka: seleccionar versión compatible con operador y CCE; tres controladores con mayoría y brokers con réplica 3, min.insync.replicas 2 y productores acks=all como punto de partida, sujeto a validación. Distribuir réplicas por dominios de fallo y dimensionar capacidad restante tras un fallo. Tres controladores 2+1 en dos zonas NO cumplen supervivencia a cualquiera de las dos. Un segundo CCE tampoco soluciona este límite. No declarar diseño listo hasta resolver tercer dominio de fallo y disponibilidad del control plane CCE. No extender Kubernetes entre regiones como solución automática.
- PostgreSQL: preservar dos instancias del diagrama como candidatos; versión/extensiones y compatibilidad PgBouncer pendientes. Configurar backup, recuperación puntual y usuarios separados. Ensayar restauración en destino aislado antes de puesta en servicio.
- Redis: persistencia/backup y política noeviction candidata para colas, sujeta a soporte y librería. Caché con expulsión y colas durables pueden necesitar instancias separadas. La replicación no garantiza cero mensajes perdidos; clientes deben tolerar reconexión, duplicados y reintentos.
- Kafka: PVC por broker, StorageClass y topología EVS verificados, política de retención; no almacenar datos Kafka en el disco runtime. Un volumen zonal no se vuelve multi-AZ por marcar una política Kubernetes.
- OBS: buckets privados separados para multimedia y mensajes; versionado/ciclo de vida y URLs firmadas si procede. Hosting estático requiere diseño separado de acceso, HTTPS/CDN y CORS. No hacer públicos los buckets de mensajes.

## Seguridad de aplicaciones y operación

Imágenes privadas SWR fijadas por digest; escaneo y compatibilidad de arquitectura. Namespace por dominio/servicio según aislamiento; requests/limits, probes, réplicas y distribución por nodos/zonas. PDB para mantenimiento voluntario, no como protección ante caída de zona. Evitar privilegios, root y montajes del host; aislar code-runner con política específica. Aspire Dashboard y Superset no públicos por defecto. WebSockets requieren pruebas de timeout y reconexión. Jobs requieren bloqueo/idempotencia para evitar ejecución duplicada. PgBouncer requiere comprobar modo de pooling y conexiones a ambas instancias.

Secretos en gestor elegido, cifrado y rotación; no en Git ni planes publicados. Recolección de logs con redacción de PII/secretos y retención acotada. Alertas: quorum/ISR y lag Kafka, disco, memoria, DB, Redis, TLS, errores HTTP, nodos, backups y gasto. Receptores pendientes; no configurar correos inventados.

## Terraform, GitHub y flujo de entrega

Mantener el preflight existente en raíz: no se mueve estado ni .terraform. Nueva raíz preparatoria environments/dev/10-network con guardia que bloquea aplicar por defecto. Solo contiene VPC; las demás capas permanecen como diseño hasta resolver sus contratos, backend y HA. No confundir código parcial con arquitectura desplegable completa.

Estados separados: foundation, network, postgresql-contact, postgresql-flow, redis, obs, cluster-apps, cluster-kafka y workloads. Módulos sin backend/credenciales; versiones y lockfiles por raíz. Backend remoto con cifrado, acceso mínimo, versionado y bloqueo probado antes de permitir apply. OBS/S3 no se consideran equivalentes sin prueba. Bootstrap del backend independiente, sin dependencias circulares.

GitHub: verificar visibilidad privada, contenido previo, rama por defecto y permisos antes de publicar diagrama/inventario. No sobrescribir historial remoto ni usar push --force. Proteger rama con PR y revisiones; habilitar detección de secretos y dependencias si el plan lo permite. Preparar CI de fmt/validate sin credenciales, permissions contents:read, sin pull_request_target ni apply. Automatización cloud posterior con identidad restringida y aprobación del entorno; no configurar federación OIDC sin verificar soporte Huawei. Cualquier runner con acceso a red privada es componente a diseñar y proteger.

## Orden y aceptación

1. Resolver HA/región y revisar dimensionamiento/costos; confirmar backend y permisos.
2. Bootstrap, agrupación/etiquetas, auditoría e identidades autorizadas.
3. Red, acceso privado, salida y seguridad.
4. RDS/DCS/OBS y backups.
5. CCE principal y CCE secundario; versiones y add-ons compatibles.
6. Kafka, observabilidad, secretos, Ingress y certificados.
7. Apps solo después de obtener imágenes, manifiestos y configuración. DNS únicamente cuando haya destino verificado.
8. Probar TLS, permisos negativos, reinicio, persistencia, restauración, failover y carga; documentar evidencia y costo.

Para cada capa: fmt, init, validate, plan guardado de forma restringida, revisión de reemplazos/borrados/exposición, apply explícitamente autorizado del plan revisado, verificación. Reversión de aplicaciones por versión; datos mediante recuperación probada, no terraform destroy. No ejecutar pruebas destructivas de zona hasta contar con autorización específica.

## Fuentes oficiales consultadas

- https://support.huaweicloud.com/intl/en-us/bestpractice-cce/cce_bestpractice_00004.html
- https://support.huaweicloud.com/intl/en-us/usermanual-cce/cce_10_0187.html
- https://support.huaweicloud.com/intl/en-us/bestpractice-cce/cce_bestpractice_0317.html
- https://developer.hashicorp.com/terraform/language/manage-sensitive-data
- https://developer.hashicorp.com/terraform/language/state/locking
- https://developer.hashicorp.com/terraform/language/modules/develop/structure
- https://kubernetes.io/docs/concepts/security/security-checklist/
- https://kafka.apache.org/41/operations/kraft/

## Pendientes que requieren información o acceso

Región/tercer dominio de fallo; RTO/RPO; imágenes y repositorios de apps; puertos faltantes; extensiones DB; librería Redis; carga/retención Kafka; proveedor LLM; propietario/costos; método de acceso administrativo; permisos de GitHub y ejecución Terraform. Preparar código no cierra estas verificaciones.
