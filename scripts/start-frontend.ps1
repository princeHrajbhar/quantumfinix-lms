# Starts the CRM frontend on http://localhost:5174 in the background.
#   .\scripts\start-frontend.ps1        Serve the production build (fast page loads, ~100 MB RAM).
#                                      Builds it first if frontend\dist is missing.
#   .\scripts\start-frontend.ps1 -Dev   Vite dev server with live reload for code changes
#                                      (first page load takes a minute or more; uses ~3-4 GB RAM).
# Both proxy /auth-service, /admin-core-service, ... to the CRM services (see vite.config.ts).
param([switch]$Dev)
$frontend = Join-Path (Split-Path $PSScriptRoot -Parent) 'frontend'
$logs = "$PSScriptRoot\logs"; New-Item -ItemType Directory -Force $logs | Out-Null
$pidFile = "$logs\frontend.pid"
if ((Test-Path $pidFile) -and (Get-Process -Id (Get-Content $pidFile -Raw).Trim() -ErrorAction SilentlyContinue)) {
    Write-Host "frontend already running (pid $((Get-Content $pidFile -Raw).Trim()))"; return
}
if (-not (Test-Path "$frontend\node_modules\vite\bin\vite.js")) {
    throw 'frontend dependencies missing: cd frontend; npx pnpm@10.11.1 install --frozen-lockfile'
}
if (-not $Dev -and -not (Test-Path "$frontend\dist\index.html")) {
    Write-Host 'No production build yet - building it now (several minutes)...'
    & "$PSScriptRoot\build-frontend.ps1"
}
$mode = if ($Dev) { @() } else { @('preview') }
$p = Start-Process -FilePath 'node.exe' -ArgumentList (@('node_modules\vite\bin\vite.js') + $mode) -WorkingDirectory $frontend `
    -RedirectStandardOutput "$logs\frontend.log" -RedirectStandardError "$logs\frontend.err.log" -WindowStyle Hidden -PassThru
Set-Content $pidFile $p.Id
$label = if ($Dev) { 'dev server' } else { 'production build' }
Write-Host "started frontend ($label, pid $($p.Id))  ->  http://localhost:5174"
