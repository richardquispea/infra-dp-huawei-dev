# Operación desde Visual Studio Code

Abrir la carpeta infra-dp-huawei-dev. Ctrl+Shift+B ejecuta formato, inicialización sin backend y validación de red, con Terraform disponible en el PATH de VS Code. No ejecuta plan ni apply; no requiere cambiar la política de PowerShell.

El 30/11 se verificaron los archivos locales exactos de red con Terraform 1.17.2 y proveedor 1.100.0 ya instalado: fmt -check -diff y validate terminaron correctamente. Test-Design verificó rangos sin solapamientos. No equivalen a un plan autenticado ni a disponibilidad de recursos.

## Condiciones anteriores al despliegue

1. Mantener una sola ruta de escritura: CodeArts con la identidad técnica limitada. La ejecución #16 verificó escritura, lectura de versión, recuperación y denegación fuera del prefijo. No ejecutar `apply` desde VS Code.
2. Backend OBS parcial preparado por raíz. Antes del primer plan remoto, copiar la configuración de ejemplo a un archivo efímero `.tfbackend`, comprobar el objeto de estado y realizar una restauración ensayada del estado real cuando exista.
3. Revisar plan autenticado de red (expectativa: 1 VPC y 6 subredes, no resultado medido), costes y acceso operativo. Mantener las guardias false hasta ese momento.
4. VS Code edita, valida sin backend y supervisa CodeArts. El plan/aplicación autoritativos se ejecutan en CodeArts; no combinar con `apply` local sobre el mismo estado.

## Tareas disponibles

- `Terraform red: validar`: formato, init sin backend y validate; tarea predeterminada y segura en PRE.
- `Terraform red: inicializar backend OBS`: requiere crear localmente `backend.s3.tfbackend` desde el ejemplo y credenciales ya cargadas en la terminal. No crea infraestructura.
- `Terraform red: plan revisable`: solo lectura de configuración/estado, sin lock nativo. Usar únicamente cuando CodeArts no esté ejecutando y para diagnóstico; el plan autoritativo debe generarse en CodeArts.

Nunca crear una tarea `apply` en VS Code mientras la exclusión dependa de CodeArts.

No crear planes en Git ni pegar claves en comandos, documentos o chats. Los parámetros privados de CodeArts se almacenan cifrados, pero quienes editan el script pueden usar sus credenciales: restringir permisos de edición y ejecución también es parte de la exclusividad.

Fuente de parámetros privados: https://support.huaweicloud.com/intl/en-us/usermanual-pipeline/pipeline_01_0003.html
