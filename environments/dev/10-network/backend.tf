terraform {
  # Configuración parcial. Los valores no secretos se entregan mediante
  # -backend-config desde el único pipeline autorizado de CodeArts.
  backend "s3" {}
}
