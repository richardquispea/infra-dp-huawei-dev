# Raíz network — lista para plan

Base preparada: una VPC y seis subredes desde config/dev-design.json (aplicaciones x2, Kafka x2, datos y gestión). Sin NAT, EIP, ELB, reglas de seguridad ni cargas. No constituye conectividad operativa completa. Las subredes no equivalen a aislamiento ni disponibilidad zonal.

Terraform permite generar el plan antes de autorizar su aplicación. La autorización se controla en CodeArts: el paso de plan nunca ejecuta `apply` y el paso de despliegue exige aprobación explícita sobre el plan revisado. Kafka se valida en su propia capa y no bloquea la base de red. No se ha autorizado ningún `apply` en este documento.

Antes de desplegar: verificar backend, validar proveedor 1.100.0, revisar plan de 1 VPC + 6 subredes sin bajas/reemplazos (expectativa, no plan obtenido), confirmar DNS regional y direccionamiento, y definir acceso operativo y reglas con los servicios consumidores. Mantener prevent_destroy. CCE secundario independiente reservado para Kafka; decidir quorum/fallos zonales antes de desplegar Kafka.

No desplegar con backend local. El backend parcial OBS está preparado en `backend.tf`; su configuración no secreta se deriva de `backend.s3.tfbackend.example`. El archivo operativo `backend.s3.tfbackend` es local/efímero y está excluido de Git. OBS no se usa como lock nativo: `use_lockfile=false` refleja el resultado negativo del laboratorio. La exclusión depende del único pipeline CodeArts y de impedir `apply` desde VS Code u otros escritores.

La tarea predeterminada de VS Code continúa siendo validación sin backend. Las tareas de backend y plan son explícitas y no ejecutan `apply`. El plan autoritativo debe ejecutarse en CodeArts con la identidad técnica limitada. Proveedor y Terraform están fijados; no hay credenciales en HCL.
