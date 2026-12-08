# Starts ai_service (Python/FastAPI) on :9077 under /ai-service, against the CRM database and services.
# First time:  .\scripts\setup-ai.ps1   (creates backend\ai_service\.venv-win and installs requirements)
# AI features need a real OPENROUTER_API_KEY / GEMINI_API_KEY in env.ps1; without them the service
# still runs (credits, settings, lists) but AI generation calls fail.
$backend = Join-Path (Split-Path $PSScriptRoot -Parent) 'backend'
. "$PSScriptRoot\env.ps1"
$logs = "$PSScriptRoot\logs"; New-Item -ItemType Directory -Force $logs | Out-Null
$py = "$backend\ai_service\.venv-win\Scripts\python.exe"
if (-not (Test-Path $py)) { Write-Warning 'ai_service venv missing: run .\scripts\setup-ai.ps1'; return }

$env:APP_ENV    = 'local'
$env:PYTHONPATH = $backend          # so "import ai_service" resolves
$env:DB_HOST = 'localhost'; $env:DB_PORT = '5434'; $env:DB_NAME = 'admin_core_service'
$env:AI_SERVICE_BASE_URL         = 'http://localhost:9077/ai-service'
$env:AI_SERVICE_PUBLIC_URL       = 'http://localhost:9077/ai-service'
# ai_service names this one AUTH_SERVICE_BASE_URL (the Java services use AUTH_SERVER_BASE_URL)
$env:AUTH_SERVICE_BASE_URL       = 'http://localhost:9071'
$env:ASSESSMENT_SERVICE_BASE_URL = 'http://localhost:9074'
$env:NOTIFICATION_SERVICE_BASE_URL = 'http://localhost:9076'
$env:ADMIN_DASHBOARD_URL         = 'http://localhost:5174'

$p = Start-Process -FilePath $py `
    -ArgumentList '-m','uvicorn','ai_service.main:app','--host','127.0.0.1','--port','9077','--timeout-keep-alive','1200' `
    -WorkingDirectory "$backend\ai_service" -RedirectStandardOutput "$logs\ai_service.log" -RedirectStandardError "$logs\ai_service.err.log" `
    -WindowStyle Hidden -PassThru
Set-Content "$logs\ai_service.pid" $p.Id
Write-Host "started ai_service           pid $($p.Id) port 9077"
