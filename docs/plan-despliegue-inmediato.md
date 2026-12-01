# Plan para iniciar despliegues — 30 noviembre 2026

Objetivo: habilitar inicio por etapas el 1 de diciembre, sujeto a cierre de pruebas y revisión de planes/costos. No prometer plataforma completa antes de resolver bloqueos.

1. Base de automatización: piloto central CodeArts e identidad técnica comprobados. Recuperación por VersionId y rechazo fuera del prefijo pasaron en #16. Backend parcial OBS preparado con `use_lockfile=false`; la exclusión depende del único escritor CodeArts, no de lock S3. Pendiente incorporar el script de red al pipeline y restringir formalmente editores/ejecutores antes del primer apply.
2. Repositorio: inventariar implementación existente y completar raíces/módulos por ambiente y servicio, lockfiles, variables no secretas, documentación, IAM mínimo y revisión Git sin estados/planes/credenciales. Mantener código común separado de adaptadores Huawei.
3. Primer despliegue: código de VPC y seis subredes validado. Generar en CodeArts el plan autenticado, comprobar exactamente 1 VPC + 6 subredes, sin bajas/reemplazos, y revisar costo/reversión antes de autorizar apply. Reglas, NAT, EIP y ELB no forman parte de este primer plan.
4. Datos: Redis Master/Standby y PostgreSQL Primary/Standby entre zonas, OBS de archivos privado, respaldos y pruebas de conexión. Confirmar capacidades, número de RDS y precios pendientes antes de aplicar.
5. Plataforma: CCE principal con nodos/discos y distribución adecuados para aplicaciones. CCE secundario para Kafka separado; diseño de quorum que sobreviva a pérdida de cualquiera de las zonas sigue pendiente y no se certifica con réplica 2+1 en dos zonas.
6. Exposición y operación: entrada HTTPS, demo.laraigo.app en GoDaddy, certificados, monitoreo, alertas, respaldos y pruebas de fallo/recuperación. Aplicaciones/repo se incorporan después según alcance acordado.

Restricciones vigentes: Santiago, piloto CodeArts Free, ningún paquete pagado. La creación de componentes productivos del ambiente dev requiere revisar su plan concreto; la urgencia no equivale a aceptar un costo desconocido ni degradar HA. No crear servicios adicionales para solucionar el backend sin autorización.
