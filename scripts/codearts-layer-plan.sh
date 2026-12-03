#!/bin/sh
set -eu
set +x

ROOT="${WORKSPACE:-$(pwd)}"
LAYER="${LAYER:-}"

case "$LAYER" in
  20-data)
    # 2 RDS + 1 DCS + 1 OBS + 1 SG + 1 salida SG + 5 entradas PostgreSQL.
    EXPECTED_CREATE_COUNT=11
    ;;
  30-platform)
    EXPECTED_CREATE_COUNT=12
    ;;
  *)
    echo "LAYER=INVALID"
    exit 2
    ;;
esac

LAYER_DIR="$ROOT/environments/dev/$LAYER"
BACKEND_EXAMPLE="$LAYER_DIR/backend.s3.tfbackend.example"

if [ ! -d "$LAYER_DIR" ] || [ ! -f "$BACKEND_EXAMPLE" ]; then
  echo "LAYER_LAYOUT=FAIL"
  exit 3
fi

if [ "${APPROVED_COMMIT:-}" = "" ]; then
  echo "APPROVED_COMMIT=ABSENT"
  exit 4
fi

actual_commit="$(git -C "$ROOT" rev-parse HEAD)"
if [ "$actual_commit" != "$APPROVED_COMMIT" ]; then
  echo "SOURCE_COMMIT=MISMATCH"
  exit 5
fi
echo "SOURCE_COMMIT=$actual_commit"

if [ "${AWS_ACCESS_KEY_ID:-}" = "" ] || [ "${AWS_SECRET_ACCESS_KEY:-}" = "" ]; then
  echo "OBS_CREDENTIALS=ABSENT"
  exit 6
fi

if [ "${HW_ACCESS_KEY:-}" = "" ] || [ "${HW_SECRET_KEY:-}" = "" ]; then
  echo "HUAWEI_CREDENTIALS=ABSENT"
  exit 7
fi

if ! command -v python3 >/dev/null 2>&1; then
  echo "PYTHON3=ABSENT"
  exit 8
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
  exit 9
fi

cp "$BACKEND_EXAMPLE" "$tmp/layer.tfbackend"
printf '[default]\nregion = la-south-2\ns3 =\n    addressing_style = virtual\n' > "$tmp/aws-config"
export AWS_CONFIG_FILE="$tmp/aws-config"
export AWS_EC2_METADATA_DISABLED=true
export AWS_REQUEST_CHECKSUM_CALCULATION=when_required
export AWS_DEFAULT_REGION=la-south-2

terraform -chdir="$LAYER_DIR" fmt -check -diff
terraform -chdir="$LAYER_DIR" init -reconfigure -input=false -backend-config="$tmp/layer.tfbackend"
terraform -chdir="$LAYER_DIR" validate
terraform -chdir="$LAYER_DIR" plan -input=false -lock=false -out="$tmp/layer.tfplan"
terraform -chdir="$LAYER_DIR" show -json "$tmp/layer.tfplan" > "$tmp/layer.json"

python3 - "$tmp/layer.json" "$EXPECTED_CREATE_COUNT" <<'PY'
import json
import sys

path, expected_text = sys.argv[1:]
expected = int(expected_text)
with open(path, encoding="utf-8") as handle:
    plan = json.load(handle)

counts = {"create": 0, "update": 0, "delete": 0, "replace": 0}
for change in plan.get("resource_changes", []):
    actions = change.get("change", {}).get("actions", [])
    if actions == ["create"]:
        counts["create"] += 1
    elif actions == ["update"]:
        counts["update"] += 1
    elif actions == ["delete"]:
        counts["delete"] += 1
    elif "create" in actions and "delete" in actions:
        counts["replace"] += 1

print(
    "PLAN_SUMMARY="
    f"{counts['create']}_ADD_{counts['update']}_CHANGE_"
    f"{counts['delete']}_DESTROY_{counts['replace']}_REPLACE"
)
if counts != {"create": expected, "update": 0, "delete": 0, "replace": 0}:
    print(f"PLAN_SCOPE=REJECTED_EXPECTED_{expected}_CREATE")
    raise SystemExit(10)
print("PLAN_SCOPE=PASS")
PY

# El detalle legible puede contener valores sensibles marcados; Terraform los
# redacta. El plan binario y JSON permanecen en el directorio efímero.
terraform -chdir="$LAYER_DIR" show -no-color "$tmp/layer.tfplan"
echo "LAYER_PLAN=PASS"
