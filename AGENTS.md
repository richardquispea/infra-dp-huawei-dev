# Instrucciones del proyecto

- Para organizar o diseñar infraestructura de este proyecto, leer `.agents/skills/laraigo-huawei-iac/SKILL.md` y `docs/architecture-decisions.md`. Las decisiones explícitas posteriores del usuario prevalecen.

- Responder y documentar en español.
- Trabajar por etapas en este orden: preparación, diseño, código, plan, despliegue y verificación.
- La etapa actual es preparación (PRE). Avanzar a despliegue solo con indicación explícita.
- Durante PRE, no ejecutar `terraform apply`, `terraform destroy`, `terraform import` ni otros comandos que modifiquen infraestructura.
- No leer, mostrar ni guardar credenciales en archivos del proyecto, mensajes o registros.
- Mantener los secretos, el estado de Terraform y los planes guardados fuera de Git.
- Antes de cualquier despliegue, revisar el plan, los posibles reemplazos o eliminaciones y los costos estimados.
- Documentar las verificaciones realizadas y distinguirlas de los pasos pendientes.

- Al retomar, leer primero docs/RESUMEN-OPERATIVO.md. Evitar relecturas completas si ya se conocen las instrucciones y no cambiaron. Capturar solo evidencia nueva y actualizar el resumen.
