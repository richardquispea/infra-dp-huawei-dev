# GitHub y validación

Repositorio: https://github.com/richardquispea/infra-dp-huawei-dev.git.
Rama de preparación: prep/huawei-dev. El remoto estaba vacío al consultar antes de publicar. El usuario autorizó expresamente revisar y publicar los archivos, sin desplegar recursos. No se cambia la visibilidad ni configuración del repositorio.

## Verificación de Terraform

El usuario compartió resultados satisfactorios para ambas raíces (raíz y environments/dev/10-network):
- terraform fmt -check
- terraform init -backend=false -input=false -lockfile=readonly
- terraform validate

Proveedor huaweicloud/huaweicloud 1.100.0 instalado conforme al lockfile. Esta evidencia procede de la terminal del usuario. No se ejecutó plan ni apply como parte de esta validación. PowerShell bloqueó el script por su política de ejecución; los comandos se ejecutaron directamente sin cambiarla.

## Revisión previa a publicación

Se excluyen .terraform, estados, planes, archivos de variables locales, claves y credenciales. Se conservan ambos .terraform.lock.hcl para reproducibilidad. Se revisa la lista exacta del índice y se buscan patrones de secretos sin imprimir coincidencias. Este análisis no garantiza detectar todo secreto arbitrario.

El código solo contiene preflight de lectura y VPC preparatoria con guardias PRE activas. No hay workflow de despliegue. El diagrama original no se publica. La identidad del commit local del agente se registra como Codex <codex@localhost>, sin cambiar la configuración global de Git.

La publicación debe confirmarse comparando el commit local con la referencia remota. No se considera publicada por tener un commit local. No usar push --force.
