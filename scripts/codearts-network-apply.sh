#!/bin/sh
set -eu
set +x

# Este script solo debe ejecutarse en el pipeline centralizado de CodeArts.
# Genera y valida un plan nuevo, y aplica exactamente ese archivo guardado.
ROOT="${WORKSPACE:-$(pwd)}"
NETWORK_DIR="$ROOT/environments/dev/10-network"
BACKEND_EXAMPLE="$NETWORK_DIR/backend.s3.tfbackend.example"

export AWS_EC2_METADATA_DISABLED=true
export AWS_REQUEST_CHECKSUM_CALCULATION=when_required
export AWS_DEFAULT_REGION=la-south-2

if [ "${NETWORK_APPLY_APPROVED:-}" != "APPLY-DEV-NETWORK" ]; then
  echo "NETWORK_APPLY=BLOCKED_APPROVAL"
  exit 20
fi

if [ "${EXPECTED_SOURCE_COMMIT:-}" = "" ]; then
  echo "SOURCE_COMMIT=ABSENT"
  exit 21
fi

actual_commit="$(git -C "$ROOT" rev-parse HEAD)"
if [ "$actual_commit" != "$EXPECTED_SOURCE_COMMIT" ]; then
  echo "SOURCE_COMMIT=UNEXPECTED"
  exit 22
fi
echo "SOURCE_COMMIT=$actual_commit"

if [ "${AWS_ACCESS_KEY_ID:-}" = "" ] || [ "${AWS_SECRET_ACCESS_KEY:-}" = "" ] || \
   [ "${HW_ACCESS_KEY:-}" = "" ] || [ "${HW_SECRET_KEY:-}" = "" ]; then
  echo "CREDENTIALS=ABSENT"
  exit 23
fi

if ! command -v terraform >/dev/null 2>&1; then
  echo "TERRAFORM=ABSENT"
  exit 24
fi

actual_version="$(terraform version -json | python3 -c 'import json,sys; print(json.load(sys.stdin)["terraform_version"])')"
if [ "$actual_version" != "1.17.2" ]; then
  echo "TERRAFORM_VERSION=UNEXPECTED"
  exit 25
fi

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT INT TERM
cp "$BACKEND_EXAMPLE" "$tmp/network.tfbackend"
printf '[default]\nregion = la-south-2\ns3 =\n    addressing_style = virtual\n' > "$tmp/aws-config"
export AWS_CONFIG_FILE="$tmp/aws-config"

terraform -chdir="$NETWORK_DIR" fmt -check -diff
terraform -chdir="$NETWORK_DIR" init -reconfigure -input=false -backend-config="$tmp/network.tfbackend"
terraform -chdir="$NETWORK_DIR" validate
terraform -chdir="$NETWORK_DIR" plan -input=false -lock=false -out="$tmp/network.tfplan"
terraform -chdir="$NETWORK_DIR" show -json "$tmp/network.tfplan" > "$tmp/network-plan.json"

python3 - "$tmp/network-plan.json" <<'PY'
import json
import sys

with open(sys.argv[1], encoding="utf-8") as stream:
    plan = json.load(stream)

changes = plan.get("resource_changes", [])
creates = [item for item in changes if item.get("change", {}).get("actions") == ["create"]]
other = [item for item in changes if item.get("change", {}).get("actions") != ["create"]]
types = {}
for item in creates:
    types[item.get("type")] = types.get(item.get("type"), 0) + 1

expected = {"huaweicloud_vpc": 1, "huaweicloud_vpc_subnet": 6}
if len(creates) != 7 or other or types != expected:
    print("NETWORK_SCOPE=UNEXPECTED")
    print(f"CREATE_COUNT={len(creates)}")
    print(f"OTHER_CHANGE_COUNT={len(other)}")
    raise SystemExit(26)

print("NETWORK_SCOPE=APPROVED_1_VPC_6_SUBNETS")
print("PLAN_SUMMARY=7_ADD_0_CHANGE_0_DESTROY")
PY

terraform -chdir="$NETWORK_DIR" show -no-color "$tmp/network.tfplan"
terraform -chdir="$NETWORK_DIR" apply -input=false -lock=false -auto-approve "$tmp/network.tfplan"
echo "NETWORK_APPLY=PASS"
