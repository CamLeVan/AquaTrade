$ErrorActionPreference = "Stop"

$ProjectRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$RealtimeServiceDir = Join-Path $ProjectRoot "realtime-service"

$Machine1Ip = "172.20.10.11"
$Machine2Ip = "172.20.10.3"

$env:AQUATRADE_REALTIME_REDIS_ENABLED = "true"
$env:REDIS_HOST = $Machine2Ip
$env:REDIS_PORT = "6379"

$env:AQUATRADE_REALTIME_CORE_ACCESS_ENABLED = "true"
$env:CORE_BACKEND_URL = "http://$Machine2Ip`:8080"
$env:INTERNAL_API_KEY = "AquaTrade-AI-Secret-Key-2026"

Write-Host "Starting AquaTrade realtime-service on Machine 1..." -ForegroundColor Cyan
Write-Host "Machine 1 IP_WINDOWS : $Machine1Ip"
Write-Host "Machine 2 IP_MACOS_A : $Machine2Ip"
Write-Host "Redis host            : $env:REDIS_HOST`:$env:REDIS_PORT"
Write-Host "Core backend URL      : $env:CORE_BACKEND_URL"
Write-Host "WebSocket URL         : ws://$Machine1Ip`:8090/ws"
Write-Host ""

Set-Location $RealtimeServiceDir
mvn spring-boot:run
