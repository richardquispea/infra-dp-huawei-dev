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
