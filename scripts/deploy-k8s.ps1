param([switch]$Reset, [switch]$SoloAccesos, [switch]$Detener)

$ErrorActionPreference = "Stop"
$OutputEncoding = [System.Text.UTF8Encoding]::new($false)
[Console]::OutputEncoding = $OutputEncoding
Set-Location (Join-Path $PSScriptRoot "..")
$ns = "staype"
$frontend = "http://localhost:15173"

function Invoke-Kube {
    & kubectl --context docker-desktop @args
    if ($LASTEXITCODE -ne 0) { throw "Fallo kubectl $($args[0]) $($args[1])" }
}

function Publish-Settings($name, $path, [switch]$Secret) {
    if (!(Test-Path $path)) { throw "Falta $path" }
    if ($Secret) {
        $manifest = Invoke-Kube create secret generic $name "--from-env-file=$path" -n $ns --dry-run=client -o json
    } else {
        $manifest = Invoke-Kube create configmap $name "--from-file=$path" -n $ns --dry-run=client -o json
    }
    $manifest | kubectl --context docker-desktop apply -f -
    if ($LASTEXITCODE -ne 0) { throw "No se pudo configurar $name" }
}

function Start-Deployments([string[]]$names, [switch]$Refresh) {
    foreach ($name in $names) {
        $file = ".\k8s\$name.yaml"
        if (!$Refresh) {
            Invoke-Kube apply -f $file
            continue
        }

        # Un tag por contenido evita que el nodo reutilice una version anterior de :latest.
        $repo = "staype-microservices-$name"
        $id = docker image inspect --format '{{.Id}}' $repo
        if ($LASTEXITCODE -ne 0) { throw "Falta la imagen $repo" }
        $tag = "$repo" + ":local-" + $id.Substring(7,16)
        docker tag $repo $tag
        if ($LASTEXITCODE -ne 0) { throw "No se pudo etiquetar $repo" }
        $yaml = (Get-Content -Raw $file).Replace("$repo" + ":latest", $tag)
        # Aplicar en una sola operacion la imagen y la nueva configuracion.
        $yaml = $yaml.Replace("      labels:", "      annotations:`n        staype.local/deploy: '$runId'`n      labels:")
        $yaml | kubectl --context docker-desktop apply -f -
        if ($LASTEXITCODE -ne 0) { throw "No se pudo aplicar $file" }
    }
    foreach ($name in $names) {
        Invoke-Kube rollout status "deployment/$name" -n $ns --timeout=600s
    }
}

function Open-LocalService($service, $local, $remote, $path) {
    $mapping = "$local" + ":" + $remote
    $forwardArgs = @(
        '--context','docker-desktop','port-forward','--address','127.0.0.1','-n',$ns,"svc/$service",$mapping
    )
    # Un port-forward queda ligado al pod anterior aunque el Service siga existiendo.
    # Renovar solo el proceso que coincide con todos los argumentos del proyecto.
    $expected = $forwardArgs -join ' '
    $listeners = Get-NetTCPConnection -State Listen -LocalPort $local -ErrorAction SilentlyContinue
    foreach ($listener in $listeners) {
        $owner = Get-CimInstance Win32_Process -Filter "ProcessId=$($listener.OwningProcess)"
        if (!$owner) { continue }
        if ($owner.Name -ne 'kubectl.exe' -or !$owner.CommandLine -or
            !$owner.CommandLine.Trim().EndsWith(" $expected")) {
            throw "Puerto $local ocupado por $($owner.Name) (PID $($owner.ProcessId)). Se conserva ese proceso."
        }
        $old = Get-Process -Id $owner.ProcessId -ErrorAction SilentlyContinue
        if ($old -and $old.ProcessName -eq 'kubectl' -and !$old.HasExited) {
            $old.Kill()
            [void]$old.WaitForExit(5000)
        }
    }
    if ($Detener) { return }
    $process = Start-Process kubectl.exe -WindowStyle Hidden -PassThru -ArgumentList $forwardArgs
    for ($i=0; $i -lt 15; $i++) {
        if ($process.HasExited) { break }
        try {
            $response = Invoke-WebRequest -UseBasicParsing -Uri "http://127.0.0.1:$local$path" -TimeoutSec 2
            if ($response.StatusCode -eq 200 -and !$process.HasExited) {
                Write-Host "$service disponible en localhost:$local"
                return
            }
        } catch { Start-Sleep -Seconds 1 }
    }
    throw "No se pudo abrir $service en localhost:$local. Comprueba los pods de $ns."
}

if (($Reset -and $SoloAccesos) -or ($Detener -and ($Reset -or $SoloAccesos))) { throw "Opciones incompatibles." }
if (!$SoloAccesos -and !$Detener) {
    $runId = [guid]::NewGuid().ToString()
    Write-Host "Comprobando Docker Desktop y Kubernetes local..."
    docker info --format '{{.ServerVersion}}'
    if ($LASTEXITCODE -ne 0) { throw "Inicia Docker Desktop con contenedores Linux." }
    Invoke-Kube wait --for=condition=Ready nodes --all --timeout=120s
    & "$PSScriptRoot\init-local.ps1"
    docker compose -p staype-microservices build
    if ($LASTEXITCODE -ne 0) { throw "Fallo la construccion de imagenes." }

    if ($Reset) {
        Invoke-Kube delete namespace $ns --ignore-not-found --wait=true
    }
    Invoke-Kube apply -f .\k8s\namespace.yaml
    Publish-Settings staype-local .\.env -Secret
    Publish-Settings booking-mysql-initdb .\database\mysql\booking
    Publish-Settings finance-postgres-initdb .\database\postgres\finance
    Publish-Settings catalog-sql-initdb .\database\sqlserver\catalog
    Publish-Settings catalog-init-script .\database\sqlserver\init
    Publish-Settings config-repo .\config-repo
    foreach ($service in "auth","catalog","booking","finance") {
        Publish-Settings "$service-env" ".\$service-service\.env" -Secret
    }

    Write-Host "Iniciando MySQL, PostgreSQL y SQL Server..."
    Start-Deployments -names @("booking-mysql","finance-postgres","sqlserver")
    Invoke-Kube delete job sqlserver-init -n $ns --ignore-not-found --wait=true
    Invoke-Kube apply -f .\k8s\sqlserver-init.yaml
    try {
        Invoke-Kube wait --for=condition=complete job/sqlserver-init -n $ns --timeout=600s
    } finally {
        Invoke-Kube logs -n $ns job/sqlserver-init
    }

    Write-Host "Iniciando configuracion, registro y microservicios..."
    Start-Deployments -names @("config-service","registry-service") -Refresh
    Start-Deployments -names @("auth-service","catalog-service","booking-service","finance-service") -Refresh
    Start-Deployments -names @("api-gateway","frontend") -Refresh
    Invoke-Kube get 'pods,svc' -n $ns
}
Open-LocalService registry-service 18761 8761 '/services'
Open-LocalService api-gateway 18080 8080 '/health'
Open-LocalService frontend 15173 80 '/'

if ($Detener) {
    # Detener solo los deployments del proyecto y preservar los tres PVC.
    $apps = @('frontend','api-gateway','auth-service','catalog-service','booking-service','finance-service','registry-service','config-service')
    $databases = @('booking-mysql','finance-postgres','sqlserver')
    foreach ($group in @($apps, $databases)) {
        $targets = @($group | ForEach-Object { "deployment/$_" })
        Invoke-Kube scale @targets -n $ns --replicas=0
        $selector = 'app in (' + ($group -join ',') + ')'
        $pods = @(Invoke-Kube get pods -l $selector -n $ns -o name)
        if ($pods.Count) { Invoke-Kube wait --for=delete @pods -n $ns --timeout=180s }
    }
    Write-Host "Staype detenido. Los datos permanecen en los volumenes."
    return
}

$registry = Invoke-RestMethod "http://localhost:18761/services" -TimeoutSec 15
foreach ($service in "auth-service","catalog-service","booking-service","finance-service") {
    if (!$registry.data.$service) { throw "Falta $service en el registro." }
}
$body = @{correo="admin@staype.test";password="DemoLocal2026!"} | ConvertTo-Json
try {
    $login = Invoke-RestMethod "$frontend/api/auth/login" -Method Post -ContentType "application/json" -Body $body -TimeoutSec 20
    if (!$login.token -or $login.usuario.roles -notcontains "ADMIN") { throw "Respuesta de login inesperada." }
    Write-Host "Acceso de prueba correcto por frontend y gateway (ADMIN)."
} catch {
    if ([int]$_.Exception.Response.StatusCode -in 401,403) {
        Write-Warning "Acceso de prueba rechazado. Comprueba si cambiaste la clave del administrador."
    } else { throw }
}
Write-Host "Frontend    $frontend"
Write-Host "Gateway     http://localhost:18080/health"
Write-Host "Registro    http://localhost:18761/services"
