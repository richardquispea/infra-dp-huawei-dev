# Continuidad del despliegue de Laraigo

Este archivo es el punto único de reanudación si se interrumpe la sesión. No pegar credenciales, códigos, planes ni estados en Git o en el chat.

## Estado confirmado

- Región: LA-Santiago (`la-south-2`).
- Rama de trabajo: `prep/huawei-dev`.
- Terraform: `1.17.2`; proveedor Huawei Cloud: `1.100.0`.
- Backend: OBS `dev-laraigo-app-tfstate-001`, clave `dev/network/terraform.tfstate`, versionado habilitado.
- OBS no ofrece bloqueo S3 compatible en la prueba realizada. La exclusión depende de una única ejecución en CodeArts y de no ejecutar `apply` localmente.
- Primer alcance: una VPC y seis subredes. No incluye NAT, EIP, ELB, reglas de seguridad, CCE, Redis, PostgreSQL ni cargas.
- El estado inicial válido ya existe en OBS. Recuperación por `VersionId` fue comprobada en laboratorio.
- Commit preparado y publicado: `ab2f9ba4f7eaf09a045db43c3e47610b24689306`.
- CodeArts ejecución #23: completada en 38 s; autenticación del proveedor, backend OBS, formato, validación y generación del plan operativos. No ejecutó `apply`.

## Reanudación segura desde VS Code

1. Abrir `C:\Users\richardqa\Documents\Codex\infra-dp-huawei-dev`.
2. Confirmar que la rama y el árbol estén limpios:

   ```powershell
   git status --short --branch
   ```

3. Ejecutar la tarea `Terraform red: validar` con `Ctrl+Shift+B`. Debe completar formato, inicialización sin backend y validación.
4. No ejecutar `terraform apply`, `-lock=false` ni crear un backend local alternativo.
5. El plan autoritativo se genera en CodeArts con `scripts/codearts-network-check.sh`. La ejecución #23 ya confirmó que el enlace privado de credenciales funciona. Mantener:
   - `GENERATE_PLAN=true`
   - `PLAN_REVIEW_APPROVED=true`
   - credenciales OBS ya almacenadas como parámetros privados.
6. Aceptar el plan solo si muestra exactamente `1 to add` para la VPC y `6 to add` para subredes, `0 to change` y `0 to destroy`. Revisar también que no haya reemplazos, recursos públicos, NAT, EIP o servicios adicionales.
7. Guardar la evidencia textual del resumen del plan, sin publicar el archivo binario del plan. El script elimina el plan efímero.
8. Detenerse antes de `apply` y solicitar aprobación explícita indicando alcance, costo esperado y reversión.

## Último punto antes del despliegue

1. Iniciar sesión en Huawei y abrir CodeArts > `dev-laraigo-app-iac-001` > pipeline `dev-laraigo-app-locktest-001` > ejecución #23.
2. Abrir `ExecuteShellCommand` y comprobar el resumen final del plan: 7 altas totales (1 VPC y 6 subredes), 0 cambios, 0 bajas.
3. Si coincide, conservar el log como evidencia y solicitar aprobación explícita para crear solo esos siete recursos.
4. El futuro paso de `apply` debe estar separado del paso de plan, fijado al mismo commit y ejecutarse una sola vez en CodeArts. No ejecutar el `apply` desde VS Code porque OBS no proporciona el bloqueo validado.

El ejecutable preparado para ese paso es `scripts/codearts-network-apply.sh`. Permanece bloqueado salvo que reciba simultáneamente `NETWORK_APPLY_APPROVED=APPLY-DEV-NETWORK` y `EXPECTED_SOURCE_COMMIT` igual al commit clonado. Antes de aplicar, inspecciona el plan JSON y exige exactamente 1 VPC y 6 subredes, sin actualizaciones, reemplazos ni eliminaciones. Genera y aplica el mismo archivo de plan efímero. Preparar este archivo no autoriza ejecutarlo.

## Orden después de la red

1. Seguridad y salida controlada de red.
2. Datos privados: PostgreSQL Primary/Standby, Redis Master/Standby y OBS de archivos.
3. CCE principal para aplicaciones.
4. CCE secundario para Kafka, con diseño que sobreviva a la pérdida completa de una zona.
5. Entrada HTTPS, certificado, `demo.laraigo.app`, monitoreo, respaldo y pruebas de recuperación.

## Aplicación de datos autorizada — 2026-12-04

El usuario autorizó iniciar el despliegue completo. Para `20-data`, ejecutar
exclusivamente `scripts/codearts-data-apply.sh` en CodeArts con el commit
publicado exacto. El script solo continúa con 11 altas: 2 RDS, 1 DCS, 1 OBS,
1 grupo de seguridad y 6 reglas; rechaza cualquier cambio, baja o reemplazo y
aplica el mismo plan efímero. Requiere `DATA_APPLY_APPROVED=APPLY-DEV-DATA`,
`EXPECTED_SOURCE_COMMIT` y los secretos privados ya definidos. La plataforma
permanece bloqueada hasta reemplazar flavors, imagen, par SSH y CIDR confiable
por valores reales de Santiago.

## Criterio de parada

Detenerse si hay errores de permisos, cambios/destrucciones inesperados, una región distinta de `la-south-2`, estado local, credenciales visibles, ejecución concurrente o un costo no revisado. No resolver un 403 ampliando permisos generales.
