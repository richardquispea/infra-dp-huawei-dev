param([string]$ProjectRoot = (Split-Path $PSScriptRoot -Parent))
$ErrorActionPreference = 'Stop'
$design = Get-Content -LiteralPath (Join-Path $ProjectRoot 'config/dev-design.json') -Raw | ConvertFrom-Json
function Get-Range([string]$Cidr) {
    $parts = $Cidr.Split('/')
    $ip = [System.Net.IPAddress]::Parse($parts[0])
    if ($ip.AddressFamily -ne [System.Net.Sockets.AddressFamily]::InterNetwork) { throw "Solo IPv4: $Cidr" }
    $prefix = [int]$parts[1]
    if ($prefix -lt 0 -or $prefix -gt 32) { throw "Prefijo inválido: $Cidr" }
    $b = $ip.GetAddressBytes()
    $number = [uint64]$b[0]*16777216 + [uint64]$b[1]*65536 + [uint64]$b[2]*256 + [uint64]$b[3]
    $size = [uint64][math]::Pow(2, 32-$prefix)
    if ($number % $size -ne 0) { throw "Dirección no alineada: $Cidr" }
    return @{ Start=$number; End=$number+$size-1 }
}
function Assert-Disjoint($Properties) {
    $items = @($Properties)
    for ($i=0; $i -lt $items.Count; $i++) {
        $a = Get-Range $items[$i].Value
        for ($j=$i+1; $j -lt $items.Count; $j++) {
            $b = Get-Range $items[$j].Value
            if ($a.Start -le $b.End -and $b.Start -le $a.End) { throw "Solapamiento: $($items[$i].Name) / $($items[$j].Name)" }
        }
    }
}
Assert-Disjoint $design.networks.PSObject.Properties
Assert-Disjoint $design.subnets.PSObject.Properties
$vpc = Get-Range $design.networks.vpc
foreach ($subnet in $design.subnets.PSObject.Properties) {
    $range = Get-Range $subnet.Value
    if ($range.Start -lt $vpc.Start -or $range.End -gt $vpc.End) { throw "Subred fuera de VPC: $($subnet.Name)" }
}
if ($design.deployment_approved -or $design.kafka_zone_failure_design_resolved) { throw 'Guardias PRE alteradas: revisar etapa antes de continuar.' }
$inventory = @(Import-Csv (Join-Path $ProjectRoot 'docs/application-inventory.csv'))
if ($inventory.Count -ne 14) { throw 'Inventario distinto de los 14 componentes del diagrama; revisar fuente.' }
Write-Output 'PASS: CIDR alineados, sin solapamientos, subredes contenidas, guardias PRE activas, 14 componentes. No verifica red real ni proveedor Terraform.'
