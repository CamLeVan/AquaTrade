$ErrorActionPreference = "Continue"

$Machine1Ip = "172.20.10.11"
$Machine2Ip = "172.20.10.3"

Write-Host "AquaTrade AI - Machine 1 LAN check" -ForegroundColor Cyan
Write-Host "Machine 1 IP_WINDOWS : $Machine1Ip"
Write-Host "Machine 2 IP_MACOS_A : $Machine2Ip"
Write-Host ""

Write-Host "Local network adapters:" -ForegroundColor Yellow
ipconfig

Write-Host ""
Write-Host "Checking Machine 2 core-backend on port 8080..." -ForegroundColor Yellow
Test-NetConnection $Machine2Ip -Port 8080

Write-Host ""
Write-Host "Checking Machine 2 Redis on port 6379..." -ForegroundColor Yellow
Test-NetConnection $Machine2Ip -Port 6379

Write-Host ""
Write-Host "Expected local services after startup:" -ForegroundColor Yellow
Write-Host "- ai-service        http://$Machine1Ip`:8000"
Write-Host "- realtime-service  ws://$Machine1Ip`:8090/ws"
Write-Host "- frontend Seller   http://$Machine2Ip`:3000"
