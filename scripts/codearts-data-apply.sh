#!/bin/sh
set -eu
set +x

# Ejecución exclusiva en CodeArts. Genera un plan nuevo, valida su alcance y
# aplica exactamente el mismo archivo binario si todos los controles pasan.
ROOT="${WORKSPACE:-$(pwd)}"
DATA_DIR="$ROOT/environments/dev/20-data"
BACKEND_EXAMPLE="$DATA_DIR/backend.s3.tfbackend.example"

export AWS_EC2_METADATA_DISABLED=true
export AWS_REQUEST_CHECKSUM_CALCULATION=when_required
export AWS_DEFAULT_REGION=la-south-2

if [ "${DATA_APPLY_APPROVED:-}" != "APPLY-DEV-DATA" ]; then
  echo "DATA_APPLY=BLOCKED_APPROVAL"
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

if [ "${TF_VAR_postgres_passwords:-}" = "" ] || [ "${TF_VAR_redis_password:-}" = "" ]; then
  echo "DATA_SECRETS=ABSENT"
  exit 24
fi

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT INT TERM

if ! command -v terraform >/dev/null 2>&1; then
  python3 - "$tmp" <<'PY'
import hashlib
import pathlib
import platform
import sys
import urllib.request
import zipfile

destination = pathlib.Path(sys.argv[1]) / "bin"
destination.mkdir()
version = "1.17.2"
architecture = {"x86_64": "amd64", "aarch64": "arm64"}.get(platform.machine())
if not architecture:
    raise SystemExit("TERRAFORM_ARCH=UNSUPPORTED")
filename = f"terraform_{version}_linux_{architecture}.zip"
base = f"https://releases.hashicorp.com/terraform/{version}/"
sums = urllib.request.urlopen(base + f"terraform_{version}_SHA256SUMS", timeout=60).read().decode()
expected = next(line.split()[0] for line in sums.splitlines() if line.split()[-1] == filename)
payload = urllib.request.urlopen(base + filename, timeout=120).read()
if hashlib.sha256(payload).hexdigest() != expected:
    raise SystemExit("TERRAFORM_CHECKSUM=MISMATCH")
archive = destination / filename
archive.write_bytes(payload)
with zipfile.ZipFile(archive) as bundle:
    binary = destination / "terraform"
    binary.write_bytes(bundle.read("terraform"))
binary.chmod(0o700)
print("TERRAFORM_INSTALL=VERIFIED")
PY
  PATH="$tmp/bin:$PATH"
  export PATH
fi

actual_version="$(terraform version -json | python3 -c 'import json,sys; print(json.load(sys.stdin)["terraform_version"])')"
if [ "$actual_version" != "1.17.2" ]; then
  echo "TERRAFORM_VERSION=UNEXPECTED"
  exit 26
fi

cp "$BACKEND_EXAMPLE" "$tmp/data.tfbackend"
printf '[default]\nregion = la-south-2\ns3 =\n    addressing_style = virtual\n' > "$tmp/aws-config"
export AWS_CONFIG_FILE="$tmp/aws-config"

terraform -chdir="$DATA_DIR" fmt -check -diff
terraform -chdir="$DATA_DIR" init -reconfigure -input=false -backend-config="$tmp/data.tfbackend"
terraform -chdir="$DATA_DIR" validate
terraform -chdir="$DATA_DIR" plan -input=false -lock=false -out="$tmp/data.tfplan"
terraform -chdir="$DATA_DIR" show -json "$tmp/data.tfplan" > "$tmp/data-plan.json"

python3 - "$tmp/data-plan.json" <<'PY'
import json
import sys

with open(sys.argv[1], encoding="utf-8") as stream:
    plan = json.load(stream)

changes = plan.get("resource_changes", [])
creates = [item for item in changes if item.get("change", {}).get("actions") == ["create"]]
other = [item for item in changes if item.get("change", {}).get("actions") != ["create"]]
types = {}
for item in creates:
    resource_type = item.get("type")
    types[resource_type] = types.get(resource_type, 0) + 1

expected = {
    "huaweicloud_rds_instance": 2,
    "huaweicloud_dcs_instance": 1,
    "huaweicloud_obs_bucket": 1,
    "huaweicloud_networking_secgroup": 1,
    "huaweicloud_networking_secgroup_rule": 6,
}

if len(creates) != 11 or other or types != expected:
    print("DATA_SCOPE=UNEXPECTED")
    print(f"CREATE_COUNT={len(creates)}")
    print(f"OTHER_CHANGE_COUNT={len(other)}")
    raise SystemExit(27)

print("DATA_SCOPE=APPROVED_2_RDS_1_DCS_1_OBS_1_SG_6_RULES")
print("PLAN_SUMMARY=11_ADD_0_CHANGE_0_DESTROY_0_REPLACE")
PY

terraform -chdir="$DATA_DIR" show -no-color "$tmp/data.tfplan"
terraform -chdir="$DATA_DIR" apply -input=false -lock=false -auto-approve "$tmp/data.tfplan"
echo "DATA_APPLY=PASS"
