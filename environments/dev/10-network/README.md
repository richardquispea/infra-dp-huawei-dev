# Raíz network — PRE

Código parcial: una VPC, sin subredes, reglas, rutas, NAT ni ELB. Lee config/dev-design.json desde la raíz del proyecto. Su precondition impide plan/apply mientras la aprobación y el diseño HA sigan pendientes; fmt/validate no requieren habilitarlos. Esta guardia no sustituye controles de acceso.

No desplegar con backend local. Resolver backend remoto y bloqueo, planificar resto de la red y revisar costos primero. La raíz del repositorio sigue siendo el preflight de lectura original. No ejecutar apply desde ninguna carpeta en PRE. Proveedor y Terraform fijados, sin credenciales en HCL. Lockfile copiado de la versión ya fijada del preflight; validar instalación antes de usar.
