# Plataforma de desarrollo

Esta raíz administra dos CCE Standard privados y la VM con EIP:

- aplicaciones: dos nodos de 4 vCPU/8 GB, uno por AZ;
- Kafka: dos nodos de 2 vCPU/4 GB, uno por AZ;
- VM: Ubuntu 24.04 o imagen equivalente aprobada, 2 vCPU/4 GB, disco de
  100 GB y EIP.

Los tamaños son capacidad total por clúster. Kafka no se instala en esta capa;
sus manifiestos se gestionarán posteriormente en `40-workloads`.

El plano de control usa `cce.s2.small`: tres nodos de control y hasta 50 nodos
de trabajo. `cce.s1.small` queda descartado porque tiene un solo nodo de control
y no cumple el requisito de alta disponibilidad. Los flavors de workers,
imagen, par SSH y CIDR de administración deben verificarse antes del plan. La
API de Kubernetes queda privada. No se exportan kubeconfig, certificados ni
claves en outputs o inventarios versionados.

Dos workers, uno por zona, permiten distribuir réplicas de aplicaciones, pero
no bastan para garantizar el cuórum de Kafka tras perder cualquiera de las dos
zonas. La tolerancia real de Kafka requiere al menos tres brokers/controladores
distribuidos y una decisión adicional de capacidad/topología.
