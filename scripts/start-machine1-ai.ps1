$ErrorActionPreference = "Stop"

$ProjectRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$AiServiceDir = Join-Path $ProjectRoot "ai-service"
$ModelPath = Join-Path $AiServiceDir "models\best.pt"

if (-not (Test-Path $ModelPath)) {
    throw "Missing trained model: $ModelPath"
}

$env:AQUATRADE_INTERNAL_API_KEY = "AquaTrade-AI-Secret-Key-2026"
$env:PYTHONUTF8 = "1"
$env:PYTHONIOENCODING = "utf-8"

chcp 65001 | Out-Null

Write-Host "Starting AquaTrade ai-service on Machine 1..." -ForegroundColor Cyan
Write-Host "AI service URL: http://172.20.10.11:8000"
Write-Host "Model: $ModelPath"
Write-Host ""

Set-Location $AiServiceDir
python api_server.py
