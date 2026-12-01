#!/bin/sh
set -eu
set +x

ROOT="${WORKSPACE:-$(pwd)}"
NETWORK_DIR="$ROOT/environments/dev/10-network"
BACKEND_EXAMPLE="$NETWORK_DIR/backend.s3.tfbackend.example"

export AWS_EC2_METADATA_DISABLED=true
export AWS_REQUEST_CHECKSUM_CALCULATION=when_required
export AWS_DEFAULT_REGION=la-south-2

if [ ! -d "$NETWORK_DIR" ] || [ ! -f "$BACKEND_EXAMPLE" ]; then
  echo "NETWORK_LAYOUT=FAIL"
  exit 2
fi

if [ "${AWS_ACCESS_KEY_ID:-}" = "" ] || [ "${AWS_SECRET_ACCESS_KEY:-}" = "" ]; then
  echo "OBS_CREDENTIALS=ABSENT"
  exit 3
fi

if ! command -v terraform >/dev/null 2>&1; then
  echo "TERRAFORM=ABSENT"
  echo "Ejecutar primero el paso de instalación verificada de Terraform 1.17.2."
  exit 4
fi

actual_version="$(terraform version -json | python3 -c 'import json,sys; print(json.load(sys.stdin)["terraform_version"])')"
if [ "$actual_version" != "1.17.2" ]; then
  echo "TERRAFORM_VERSION=UNEXPECTED"
  exit 5
fi

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT INT TERM
cp "$BACKEND_EXAMPLE" "$tmp/network.tfbackend"
printf '[default]\nregion = la-south-2\ns3 =\n    addressing_style = virtual\n' > "$tmp/aws-config"
export AWS_CONFIG_FILE="$tmp/aws-config"

terraform -chdir="$NETWORK_DIR" fmt -check -diff
terraform -chdir="$NETWORK_DIR" init -reconfigure -input=false -backend-config="$tmp/network.tfbackend"
terraform -chdir="$NETWORK_DIR" validate

echo "NETWORK_FMT=PASS"
echo "NETWORK_INIT_OBS=PASS"
echo "NETWORK_VALIDATE=PASS"

if [ "${GENERATE_PLAN:-false}" != "true" ]; then
  echo "NETWORK_PLAN=SKIPPED"
  exit 0
fi

if [ "${PLAN_REVIEW_APPROVED:-false}" != "true" ]; then
  echo "NETWORK_PLAN=BLOCKED_APPROVAL"
  exit 6
fi

# El plan se guarda solo en el espacio efímero del ejecutor y nunca se publica.
terraform -chdir="$NETWORK_DIR" plan \
  -input=false \
  -lock=false \
  -out="$tmp/network.tfplan"
terraform -chdir="$NETWORK_DIR" show -no-color "$tmp/network.tfplan"
echo "NETWORK_PLAN=PASS"

