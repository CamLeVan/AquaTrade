param(
    [Parameter(Mandatory = $true)]
    [ValidateSet('core', 'realtime', 'ai', 'web')]
    [string]$Service
)

$ErrorActionPreference = 'Stop'
$ProjectRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$env:REDIS_HOST = 'localhost'
$env:REDIS_PORT = '6379'
$env:APP_BASEURL = 'http://localhost:8080'
$env:AI_SERVICE_URL = 'http://localhost:8000/ai/v1/jobs'
$env:CORE_BACKEND_URL = 'http://localhost:8080'
if (-not $env:INTERNAL_API_KEY) {
    $env:INTERNAL_API_KEY = 'AquaTrade-AI-Secret-Key-2026'
}
$env:AQUATRADE_INTERNAL_API_KEY = $env:INTERNAL_API_KEY

switch ($Service) {
    'core' {
        $env:AQUATRADE_REALTIME_PUBLISH_ENABLED = 'true'
        Set-Location (Join-Path $ProjectRoot 'core-backend')
        & mvn spring-boot:run
    }
    'realtime' {
        $env:AQUATRADE_REALTIME_REDIS_ENABLED = 'true'
        $env:AQUATRADE_REALTIME_CORE_ACCESS_ENABLED = 'true'
        Set-Location (Join-Path $ProjectRoot 'realtime-service')
        & mvn spring-boot:run
    }
    'ai' {
        Set-Location (Join-Path $ProjectRoot 'ai-service')
        if (-not (Test-Path 'models/best.pt')) { throw 'Missing ai-service/models/best.pt' }
        $env:PYTHONUTF8 = '1'
        $env:PYTHONIOENCODING = 'utf-8'
        if (Test-Path '.venv/Scripts/python.exe') {
            & ./.venv/Scripts/python.exe api_server.py
        } else {
            & python api_server.py
        }
    }
    'web' {
        $env:REACT_APP_API_URL = 'http://localhost:8080/api/v1'
        $env:REACT_APP_REALTIME_WS_URL = 'ws://localhost:8090/ws'
        $env:REACT_APP_REALTIME_SOCKJS_URL = 'http://localhost:8090/ws-sockjs'
        $env:REACT_APP_REALTIME_USE_SOCKJS = 'false'
        Set-Location (Join-Path $ProjectRoot 'AquaFront')
        & npm start
    }
}
if ($LASTEXITCODE -ne 0) { throw "Service $Service exited with code $LASTEXITCODE" }
