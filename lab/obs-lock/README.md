# Prueba aislada de bloqueo OBS

Dos directorios con la misma clave remota lab/locking-20261126/terraform.tfstate, workspace default. No contienen recursos ni proveedores. No ejecutar comandos desde la raíz de infraestructura.

Primero: mapear credenciales Huawei a variables AWS del backend S3 únicamente en el proceso, sin imprimir valores. No confundir nombres AWS con uso de servicios AWS. Endpoint exclusivamente Santiago. Si las credenciales son temporales también se necesita el token de sesión. No usar credenciales AWS de otra cuenta.

En cada cliente: terraform fmt -check; terraform init -input=false; terraform validate. Si init falla, detener y analizar error sin deshabilitar lock ni TLS. Init puede crear estado/lock de laboratorio, autorizado por usuario. No ejecutar migrate-state, reconfigure o force-copy por rutina.

Prueba posterior: cliente A ejecuta terraform apply sin auto-approve. Mantenerlo en la confirmación, SIN responder yes. Cliente B, con autenticación equivalente, ejecuta terraform plan -input=false -lock-timeout=10s. Esperado: error explícito de adquisición de lock, no error de permisos/autenticación. Si B logra planificar mientras A mantiene su bloqueo, no aprobar el backend. Cancelar A con no, comprobar liberación y repetir plan en B: debe funcionar. Si A no mantiene una confirmación activa, esa ejecución no sirve como prueba de contención. No activar backend de infraestructura al acabar.

La prueba verifica contención entre clientes Terraform; no acredita HA zonal ni todas las carreras posibles. Mantener evidencias sin claves, URLs firmadas o estados reales. Una falla de permisos no demuestra incompatibilidad OBS. Si queda lock huérfano, revisar propietarios/procesos antes de eliminarlo.

Fuente: https://developer.hashicorp.com/terraform/language/backend/s3
Estado: preparado, NO ejecutado. Validación de las raíces anteriores no valida este laboratorio.
