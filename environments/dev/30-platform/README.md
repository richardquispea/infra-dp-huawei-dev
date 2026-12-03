# Plataforma de desarrollo

Esta raíz administra dos CCE Standard privados y la VM con EIP:

- aplicaciones: dos nodos de 4 vCPU/8 GB, uno por AZ;
- Kafka: dos nodos de 2 vCPU/4 GB, uno por AZ;
- VM: Ubuntu 24.04 o imagen equivalente aprobada, 2 vCPU/4 GB, disco de
  100 GB y EIP.

Los tamaños son capacidad total por clúster. Kafka no se instala en esta capa;
sus manifiestos se gestionarán posteriormente en `40-workloads`.

Los flavors, imagen, par SSH y CIDR de administración deben verificarse antes
del plan. La API de Kubernetes queda privada. No se exportan kubeconfig,
certificados ni claves en outputs o inventarios versionados.
