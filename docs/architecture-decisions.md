# Decisiones vigentes — 2026-11-26

Actualización 30/11: usuario confirma Kafka implementado y configurado en el segundo clúster de contenedores (CCE independiente). Esto fija ubicación, no renuncia a supervivencia ante pérdida de una zona. Autorizada preparación de red sin creación de servicios. La red deja de depender de la guardia de Kafka, conserva autorización de despliegue false y agrega guardia backend_exclusivity_verified false.

Etapa PRE. Se permite preparar diseño/código local; no crear recursos, comprar ni modificar permisos o DNS.

- Usuario acepta CCE: dos clústeres independientes, aplicaciones y Kafka. Kafka menor que principal, dimensionamiento pendiente.
- Red independiente: sin integración con IBM ni oficina.
- Repositorio GitHub indicado: https://github.com/richardquispea/infra-dp-huawei-dev.git. Publicación verificada en prep/huawei-dev: commit 23f3d7d coincide con la referencia remota.
- Desarrollo 24/7, producto app, convención ambiente-laraigo-producto-servicio-001.
- Santiago preferida; dos AZ verificadas por preflight. Kafka debe sobrevivir a la pérdida de cualquiera: bloqueo de diseño vigente. No reducir disponibilidad ni trasladar región sin resolución.
- No DMS como reemplazo del Kafka contenedorizado.
- Dominio demo.laraigo.app; GoDaddy. No comprar dominio ni cambiar nameservers.
- USD500 ya no es límite; presupuesto completo pendiente.
- Diagrama laraigo26-lite.drawio es referencia IBM/producción, no inventario desplegado. Contiene14 componentes, dos PostgreSQL, Redis, OBS equivalente, WAF/ELB, logs/monitoreo, LLM externo y segundo clúster Kafka.
- Preservar dos RDS como candidatos hasta validar aplicaciones; no consolidar por ahorro silenciosamente.
- Propuesta de red y capacidad son decisiones preparatorias, no autorización de despliegue.

Documentos principales: preparacion-despliegue.md, application-inventory.csv, costos-y-bloqueos.md y github-preparacion.md. Configuración no secreta: ../config/dev-design.json.

La raíz conserva el preflight original y sus versiones; no se movió estado. environments/dev/10-network contiene solo VPC con guardia PRE; no es una implementación completa. Las demás capas se documentan antes de crear código verificable. Backend remoto, HA, permisos y costos son condiciones anteriores al despliegue.

- Estado y respaldos exclusivamente en Huawei confirmado por usuario. PostgreSQL descartado para estado por decisión del usuario. Propuesta OBS para estado/versiones y backend S3 candidato; bloqueo pendiente de prueba real, ver backend-huawei.md. No se activa ni crea infraestructura.

## Capacidades confirmadas — 2026-12-03

- CCE aplicaciones: capacidad total 8 vCPU/16 GB, distribuida en dos nodos de
  4 vCPU/8 GB, uno por zona.
- CCE Kafka: capacidad total 4 vCPU/8 GB, distribuida en dos nodos de
  2 vCPU/4 GB, uno por zona. Esta capa solo crea el clúster; Kafka se instalará
  posteriormente como carga contenedorizada.
- Dos RDS PostgreSQL 18 Primary/Standby entre `la-south-2a` y `la-south-2b`,
  cada uno con 4 vCPU/8 GB y 200 GB Cloud SSD.
- DCS Redis 6 Master/Standby entre ambas zonas, 1 GB, destinado a colas.
- OBS de archivos privado, cifrado, versionado y Multi-AZ, separado del backend.
- ECS Ubuntu 24.04 o imagen equivalente aprobada, 2 vCPU/4 GB, disco de sistema
  100 GB y EIP; SSH solo desde un CIDR confiable.
- La capacidad solicitada al clúster Kafka no resuelve por sí sola el requisito
  de sobrevivir la pérdida completa de cualquiera de dos zonas. No afirmar esa
  garantía hasta diseñar y probar el quorum y la persistencia en 40-workloads.
