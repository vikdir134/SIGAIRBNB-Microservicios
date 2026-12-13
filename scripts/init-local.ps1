# Credenciales por instalacion. Conservar .env junto con los volumenes.
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$file = Join-Path $root '.env'
if (!(Test-Path $file)) {
    $rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
    try {
        $settings = foreach ($key in 'GATEWAY_SECRET','JWT_SECRET','MYSQL_ROOT_PASSWORD','MYSQL_PASSWORD','MSSQL_SA_PASSWORD','POSTGRES_PASSWORD','AUTH_DB_PASSWORD') {
            $bytes = New-Object byte[] 24
            $rng.GetBytes($bytes)
            $key + '=Aa7!' + [BitConverter]::ToString($bytes).Replace('-', '')
        }
        [IO.File]::WriteAllLines($file, [string[]]$settings, [Text.UTF8Encoding]::new($false))
    } finally { $rng.Dispose() }
}
foreach ($service in 'auth','catalog','booking','finance') {
    $envPath = Join-Path $root "$service-service\.env"
    if (!(Test-Path $envPath)) { Copy-Item -LiteralPath "$envPath.example" -Destination $envPath }
}
