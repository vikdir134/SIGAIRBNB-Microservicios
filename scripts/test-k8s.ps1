param([string]$BaseUrl = 'http://localhost:15173')

$ErrorActionPreference = 'Stop'
foreach ($path in 'auth/test','publicaciones','reservas/test','recibos/test') {
    $url = "$BaseUrl/api/$path"
    $response = Invoke-WebRequest -UseBasicParsing -Uri $url -TimeoutSec 20
    if ($response.StatusCode -ne 200 -or $response.Content -match '<!doctype') {
        throw "Respuesta inesperada en $url"
    }
    Write-Host "HTTP $($response.StatusCode) GET /api/$path"
}

foreach ($role in 'ADMIN','CLIENTE','SECRETARIO') {
    $email = "$($role.ToLowerInvariant())@staype.test"
    $body = @{correo=$email; password='DemoLocal2026!'} | ConvertTo-Json
    $response = Invoke-WebRequest -UseBasicParsing -Uri "$BaseUrl/api/auth/login" -Method Post -ContentType 'application/json' -Body $body -TimeoutSec 20
    $login = $response.Content | ConvertFrom-Json
    if (!$login.token -or $login.usuario.correo -ne $email -or $login.usuario.roles -notcontains $role) {
        throw "Respuesta incorrecta para $role"
    }
    Write-Host "HTTP $($response.StatusCode) POST /api/auth/login - $role"
}
