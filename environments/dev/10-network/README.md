# Raíz network — PRE

Base preparada: una VPC y seis subredes desde config/dev-design.json (aplicaciones x2, Kafka x2, datos y gestión). Sin NAT, EIP, ELB, reglas de seguridad ni cargas. No constituye conectividad operativa completa. Las subredes no equivalen a aislamiento ni disponibilidad zonal.

La precondition impide plan/apply mientras deployment_approved y backend_exclusivity_verified no estén aprobados; ambos siguen false. Kafka se valida en su propia capa y no bloquea la preparación de la base de red. No se ha autorizado ningún apply. Esta guardia no sustituye controles de acceso.

Antes de desplegar: verificar backend, validar proveedor 1.100.0, revisar plan de 1 VPC + 6 subredes sin bajas/reemplazos (expectativa, no plan obtenido), confirmar DNS regional y direccionamiento, y definir acceso operativo y reglas con los servicios consumidores. Mantener prevent_destroy. CCE secundario independiente reservado para Kafka; decidir quorum/fallos zonales antes de desplegar Kafka.

No desplegar con backend local. El backend parcial OBS está preparado en `backend.tf`; su configuración no secreta se deriva de `backend.s3.tfbackend.example`. El archivo operativo `backend.s3.tfbackend` es local/efímero y está excluido de Git. OBS no se usa como lock nativo: `use_lockfile=false` refleja el resultado negativo del laboratorio. La exclusión depende del único pipeline CodeArts y de impedir `apply` desde VS Code u otros escritores.

La tarea predeterminada de VS Code continúa siendo validación sin backend. Las tareas de backend y plan son explícitas y no ejecutan `apply`. No usar la tarea de plan hasta contar con credenciales en la terminal, archivo local de backend y aprobación de revisión. Proveedor y Terraform están fijados; no hay credenciales en HCL.
