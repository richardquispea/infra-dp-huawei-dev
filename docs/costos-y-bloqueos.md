# Costos y bloqueos — 2026-11-26

USD, antes de impuestos; evidencia de consola de sesiones anteriores, no ofertas contractuales ni reserva de capacidad. No existe límite duro USD 500. Revalidar antes de compras. Las cifras por hora se proyectan con 744 h y no son equivalentes a tarifas de contratación mensual.

| Elemento observado | Precio | Alcance |
|---|---:|---|
| Redis 1 GB Master/Standby | 0.034/h = 25.30/744h | Capacidad según usuario; precio de instancia completa |
| RDS PostgreSQL 2 vCPU/4 GB, HA, 100 GB | 0.178/h = 132.43/744h | Una instancia; diagrama muestra DOS |
| ECS c6 4 vCPU/8 GiB, sistema40 + runtime100 SSD | 0.1702/h = 126.63/744h | Candidato nodo, compatibilidad CCE pendiente |
| ECS c6 4 vCPU/16 GiB, mismos discos | 0.1902/h = 141.51/744h | Candidato Kafka; no incluye PVC Kafka |
| SSD general100 GiB adicional | 0.013/h = 9.67/744h | Incremento observado en configurador |
| CCE Standard3 masters, 50 nodos máximo | 172.80/mes | Un control plane; 50 es límite, no nodos comprados |

Si se mantienen los tamaños anteriores para comparar: 2 nodos apps, 3 nodos Kafka, 3 PVC100, DOS controles CCE, DOS RDS y Redis: 1342.56 USD como subtotal orientativo (744h para consumo y mensual para CCE). No es recomendación de capacidad ni cumple todavía HA zonal. Antes se presupuestó un solo control CCE y un RDS; aquel total quedó obsoleto. Falta ELB por listeners, WAF, NAT, EIP/salida, OBS, SWR, VPN/bastión, logs, métricas, backups, DNS/TLS facturables, impuestos y capacidad adicional para 14 componentes. Principal debe dimensionarse mayor que secundario conforme al usuario; 2 nodos pequeños frente a3 mayores es solo escenario histórico, NO propuesta aprobada.

Alternativas DMS se revisaron pero NO forman parte del diseño aceptado: Santiago una zona small3 brokers100GB =267/mes o0.522/h; São Paulo3 zonas,2u4g.cluster3 brokers100GB =570.84/mes o1.131/h. No reemplazar el CCE Kafka por DMS.

Bloqueos de diseño: Santiago tiene dos AZ observadas y no resuelve un único quorum que soporte pérdida de cualquiera; backend sin seleccionar; tamaños finales sin métricas; dos RDS por validar con aplicaciones; publicación GitHub sin acceso/verificación; DNS sin destino. Ninguno autoriza reducir redundancia ni cambiar región silenciosamente.
