# Checklist PRE — 2026-11-26

## Completado
- [x] Herramientas y preflight de lectura originales: evidencia compartida por usuario, no repetida hoy.
- [x] CCE, red independiente y GitHub confirmados por usuario.
- [x] Diagrama leído; inventario14 componentes y dos RDS identificado.
- [x] Documentación IAM/red/servicios/secretos/operación preparada.
- [x] Diseño IP local verificado con Test-Design.ps1.
- [x] Borrador VPC con guardia PRE y versiones fijadas preparado.
- [x] Presupuesto anterior corregido por dos controles CCE y dos RDS, sin límite USD500.

## Pendiente antes de despliegue
- [ ] Resolver Kafka y CCE ante pérdida de cualquier zona; mantener requisito del usuario.
- [ ] RTO/RPO, carga, tamaños y costos completos.
- [x] Terraform nuevo: fmt/init sin backend/validate exitosos en ambas raíces, según salida compartida por usuario.
- [x] Publicación inicial verificada por coincidencia de commit local/remoto (23f3d7d).
- [ ] Verificar visibilidad, protección de ramas y flujo de PR para cambios posteriores.
- [ ] Backend remoto con bloqueo, cifrado y recuperación probado.
- [ ] Permisos por servicio, delegaciones y acceso administrativo privado.
- [ ] Implementar y validar subredes, rutas, reglas, NAT, ELB y demás capas.
- [ ] Compatibilidad CCE/operador Kafka/storage/versiones y cuotas.
- [ ] Imágenes, puertos, dependencias, extensiones DB y librería Redis.
- [ ] DNS/certificados y secretos cuando exista destino.
- [ ] Plan revisado y autorización explícita para desplegar.

## Después de despliegue autorizado
- [ ] Conectividad positiva/negativa, TLS y roles.
- [ ] Backup y restauración, persistencia y failover controlados.
- [ ] Alertas con destinatarios reales, logs sin secretos y costos observados.

No se ejecutaron apply/destroy/import ni compras, asignación de permisos, cambios DNS. La publicación del código fue autorizada expresamente; consultar docs/github-preparacion.md.
