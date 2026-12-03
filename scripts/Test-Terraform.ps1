param([string]$TerraformPath = 'terraform')
$ErrorActionPreference = 'Stop'
$project = Split-Path $PSScriptRoot -Parent
$roots = @(
    $project,
    (Join-Path $project 'environments/dev/10-network'),
    (Join-Path $project 'environments/dev/20-data'),
    (Join-Path $project 'environments/dev/30-platform')
) | Where-Object { Test-Path -LiteralPath $_ }

foreach ($root in $roots) {
    Push-Location $root
    try {
        & $TerraformPath fmt -check
        if ($LASTEXITCODE -ne 0) { throw "fmt falló: $root" }
        & $TerraformPath init -backend=false -input=false -lockfile=readonly
        if ($LASTEXITCODE -ne 0) { throw "init falló: $root" }
        & $TerraformPath validate
        if ($LASTEXITCODE -ne 0) { throw "validate falló: $root" }
    } finally { Pop-Location }
}
# No plan, apply, import ni destroy. Init descarga el proveedor fijado.
