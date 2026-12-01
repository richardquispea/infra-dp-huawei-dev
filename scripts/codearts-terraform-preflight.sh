#!/bin/sh
set +x
set -eu
export AWS_EC2_METADATA_DISABLED=true
export AWS_REQUEST_CHECKSUM_CALCULATION=when_required
export AWS_DEFAULT_REGION=la-south-2
python3 - <<'PY'
import hashlib, os, pathlib, platform, re, subprocess, tempfile, urllib.request, zipfile
version = '1.17.2'
arch = {'x86_64': 'amd64', 'aarch64': 'arm64'}.get(platform.machine())
if not arch:
    raise SystemExit('Unsupported executor architecture')
filename = f'terraform_{version}_linux_{arch}.zip'
base = f'https://releases.hashicorp.com/terraform/{version}/'
with tempfile.TemporaryDirectory(prefix='terraform-pilot-') as tmp:
    folder = pathlib.Path(tmp)
    config = folder / 'aws-config'
    config.write_text('[default]\nregion = la-south-2\ns3 =\n    addressing_style = virtual\n')
    os.environ['AWS_CONFIG_FILE'] = str(config)
    print('AWS_KEY_PAIR_PRESENT=' + str(all(os.environ.get(k) for k in ('AWS_ACCESS_KEY_ID','AWS_SECRET_ACCESS_KEY'))).lower(), flush=True)
    sums = urllib.request.urlopen(base + f'terraform_{version}_SHA256SUMS', timeout=60).read().decode()
    expected = next(line.split()[0] for line in sums.splitlines() if line.split()[-1] == filename)
    payload = urllib.request.urlopen(base + filename, timeout=120).read()
    if hashlib.sha256(payload).hexdigest() != expected:
        raise SystemExit('Terraform checksum mismatch')
    archive = folder / filename
    archive.write_bytes(payload)
    with zipfile.ZipFile(archive) as z:
        (folder / 'terraform').write_bytes(z.read('terraform'))
    binary = folder / 'terraform'
    binary.chmod(0o700)
    subprocess.run([str(binary), 'version'], check=True)
    print('TERRAFORM_INSTALL_AND_EXECUTE=PASS', flush=True)
    print('AWS_TEMP_CREDENTIALS_PRESENT=' + str(all(os.environ.get(k) for k in ('AWS_ACCESS_KEY_ID','AWS_SECRET_ACCESS_KEY','AWS_SESSION_TOKEN'))).lower(), flush=True)
    print('HW_CREDENTIALS_PRESENT=' + str(all(os.environ.get(k) for k in ('HW_ACCESS_KEY','HW_SECRET_KEY'))).lower(), flush=True)
    result = subprocess.run(['aws','s3api','list-objects-v2','--bucket','dev-laraigo-app-tfstate-001','--prefix','lab/centralized/','--max-keys','1','--endpoint-url','https://obs.la-south-2.myhuaweicloud.com','--region','la-south-2','--query','KeyCount','--output','text'],capture_output=True,text=True,timeout=90)
    if result.returncode == 0:
        print('OBS_LIST_LAB=PASS', flush=True)
    else:
        error = result.stderr.lower()
        category = 'NO_CREDENTIALS' if 'unable to locate credentials' in error else 'ACCESS_DENIED' if 'accessdenied' in error or '403' in error else 'OTHER_ERROR'
        match = re.search(r'An error occurred \(([A-Za-z0-9_.-]+)\)', result.stderr)
        category = match.group(1) if match else category
        print('OBS_LIST_LAB=FAIL:' + category, flush=True)
        raise SystemExit(2)
print('READ_ONLY_PREFLIGHT_END')
PY

