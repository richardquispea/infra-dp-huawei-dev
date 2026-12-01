# Solo objetos de laboratorio; no ejecuta Terraform ni elimina objetos.
$ErrorActionPreference = 'Stop'
if (-not $env:AWS_ACCESS_KEY_ID -or -not $env:AWS_SECRET_ACCESS_KEY) {
    throw 'Faltan AWS_ACCESS_KEY_ID/AWS_SECRET_ACCESS_KEY en esta terminal. No compartas las claves.'
}
Add-Type -AssemblyName System.Net.Http
$region = 'la-south-2'
$bucket = 'dev-laraigo-app-tfstate-001'
$objectKey = 'lab/conditional-put/' + [guid]::NewGuid().ToString('N') + '.txt'
$obsHost = "$bucket.obs.$region.myhuaweicloud.com"
$utf8 = [System.Text.Encoding]::UTF8
function Get-Hex([byte[]]$Bytes) {
    return ([BitConverter]::ToString($Bytes)).Replace('-', '').ToLowerInvariant()
}
function Get-Sha([byte[]]$Bytes) {
    $sha = [System.Security.Cryptography.SHA256]::Create()
    try { return Get-Hex ($sha.ComputeHash($Bytes)) } finally { $sha.Dispose() }
}
function Get-Mac([byte[]]$KeyBytes, [string]$Text) {
    $mac = New-Object System.Security.Cryptography.HMACSHA256
    $mac.Key = $KeyBytes
    try { return ,($mac.ComputeHash($utf8.GetBytes($Text))) } finally { $mac.Dispose() }
}
$handler = New-Object System.Net.Http.HttpClientHandler
$handler.AllowAutoRedirect = $false
$client = New-Object System.Net.Http.HttpClient($handler)
$client.Timeout = [TimeSpan]::FromSeconds(30)
function Invoke-Probe([string]$Method, [string]$Body = '', [bool]$Conditional = $false) {
    $now = [DateTime]::UtcNow
    $stamp = $now.ToString('yyyyMMddTHHmmssZ')
    $day = $now.ToString('yyyyMMdd')
    $bytes = $utf8.GetBytes($Body)
    $hash = Get-Sha $bytes
    $headers = [ordered]@{}
    $headers['host'] = $obsHost
    if ($Conditional) { $headers['if-none-match'] = '*' }
    $headers['x-amz-content-sha256'] = $hash
    $headers['x-amz-date'] = $stamp
    if ($env:AWS_SESSION_TOKEN) { $headers['x-amz-security-token'] = $env:AWS_SESSION_TOKEN }
    $signedHeaders = $headers.Keys -join ';'
    $canonicalHeaders = ($headers.Keys | ForEach-Object { "${_}:$($headers[$_])`n" }) -join ''
    $canonical = "$Method`n/$objectKey`n`n$canonicalHeaders`n$signedHeaders`n$hash"
    $scope = "$day/$region/s3/aws4_request"
    $toSign = "AWS4-HMAC-SHA256`n$stamp`n$scope`n$(Get-Sha ($utf8.GetBytes($canonical)))"
    $dateKey = Get-Mac ($utf8.GetBytes('AWS4' + $env:AWS_SECRET_ACCESS_KEY)) $day
    $regionKey = Get-Mac $dateKey $region
    $serviceKey = Get-Mac $regionKey 's3'
    $signingKey = Get-Mac $serviceKey 'aws4_request'
    $signature = Get-Hex (Get-Mac $signingKey $toSign)
    $auth = "AWS4-HMAC-SHA256 Credential=$($env:AWS_ACCESS_KEY_ID)/$scope, SignedHeaders=$signedHeaders, Signature=$signature"
    $request = New-Object System.Net.Http.HttpRequestMessage([System.Net.Http.HttpMethod]::new($Method), "https://$obsHost/$objectKey")
    foreach ($name in $headers.Keys) { [void]$request.Headers.TryAddWithoutValidation($name, $headers[$name]) }
    [void]$request.Headers.TryAddWithoutValidation('Authorization', $auth)
    if ($Method -eq 'PUT') { $request.Content = [System.Net.Http.ByteArrayContent]::new($bytes) }
    $response = $null
    try {
        $response = $client.SendAsync($request).GetAwaiter().GetResult()
        $text = $response.Content.ReadAsStringAsync().GetAwaiter().GetResult()
        $errorCode = ''
        if ($text -match '<Code>([^<]+)</Code>') { $errorCode = $Matches[1] }
        return [pscustomobject]@{ Status = [int]$response.StatusCode; Body = $text; Code = $errorCode }
    } finally {
        if ($response) { $response.Dispose() }
        $request.Dispose()
    }
}
try {
    Write-Output "Region: $region | Bucket: $bucket | Objeto: $objectKey"
    $first = Invoke-Probe 'PUT' 'probe-A' $true
    Write-Output "PUT A condicional: HTTP $($first.Status) $($first.Code)"
    if ($first.Status -ne 200) { throw 'Primer PUT no aceptado; prueba inconclusa. No se intentara sobrescribir.' }
    $before = Invoke-Probe 'GET'
    if ($before.Status -ne 200 -or $before.Body -cne 'probe-A') { throw 'No se confirmo contenido A; prueba inconclusa.' }
    $second = Invoke-Probe 'PUT' 'probe-B' $true
    Write-Output "PUT B condicional: HTTP $($second.Status) $($second.Code)"
    $after = Invoke-Probe 'GET'
    $preserved = $after.Status -eq 200 -and $after.Body -ceq 'probe-A'
    Write-Output "GET final: HTTP $($after.Status) | Original conservado: $preserved"
    if ($second.Status -eq 412 -and $preserved) {
        Write-Output 'RESULTADO: condicion secuencial respetada. Falta validar concurrencia Terraform; backend aun NO aprobado.'
    } elseif ($second.Status -ge 200 -and $second.Status -lt 300) {
        Write-Output 'RESULTADO: FALLO. OBS acepto el segundo PUT condicional sobre un objeto existente; no usar este mecanismo como bloqueo.'
    } else {
        Write-Output 'RESULTADO: INCONCLUSO. Revisar codigos antes de continuar.'
    }
    Write-Output 'Se conserva el objeto de laboratorio y sus versiones como evidencia; no se elimino nada.'
} finally { $client.Dispose(); $handler.Dispose() }
