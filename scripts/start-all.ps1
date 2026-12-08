# Starts the whole CRM stack and waits for each piece.
# Usage: .\scripts\start-all.ps1 [-Dev] [-SkipAI]
#   -Dev     run the frontend as the Vite dev server instead of the production build
#   -SkipAI  do not start ai_service (saves ~1 GB of RAM; AI features then do not work)
param([switch]$Dev, [switch]$SkipAI)
docker compose -f "$PSScriptRoot\docker-compose.infra.yml" up -d 2>$null | Out-Null
do { Start-Sleep 2 } while ((docker inspect -f '{{.State.Health.Status}}' crm-postgres) -ne 'healthy')
Write-Host 'infra: crm-postgres (5434) and crm-redis (6380) ready'

# First run: the volume is empty, so fill it (clone from Vacademy if it is running, else fresh).
$hasUsers = docker exec crm-postgres psql -U postgres -d auth_service -tAc "select to_regclass('public.users') is not null"
if ($hasUsers -ne 't') {
    $vac = docker inspect -f '{{.State.Running}}' vac-postgres 2>$null
    if ($vac -eq 'true') { & "$PSScriptRoot\reset-db.ps1" } else { & "$PSScriptRoot\reset-db.ps1" -Fresh }
}

$logs = "$PSScriptRoot\logs"
New-Item -ItemType Directory -Force $logs | Out-Null
Get-ChildItem $logs -Filter *.log -EA 0 | Remove-Item -EA 0
# ai_service needs ~3 minutes to boot and nothing from the Java services, so it boots alongside them.
if (-not $SkipAI) { & "$PSScriptRoot\start-ai.ps1" | Out-Null }
foreach ($s in 'auth_service','admin_core_service','media_service','notification_service','community_service') {
    & "$PSScriptRoot\start-backend.ps1" -Services $s | Out-Null
    $t = 0
    do {
        Start-Sleep 5; $t += 5
        $l = (Select-String "$logs\$s.log" -Pattern 'Started \w+ in|Application run failed' -EA 0 | Select-Object -Last 1).Line
    } while (-not $l -and $t -lt 300)
    $state = if ($l -match 'Started') { 'UP' } elseif ($l) { 'FAILED' } else { 'TIMEOUT' }
    Write-Host ("{0,-22} {1} ({2}s)" -f $s, $state, $t)
}
if (-not $SkipAI) {
    $t = 0
    do {
        $l = (Select-String "$logs\ai_service.err.log", "$logs\ai_service.log" -Pattern 'Application startup complete|Traceback' -EA 0 | Select-Object -Last 1).Line
        if (-not $l) { Start-Sleep 5; $t += 5 }
    } while (-not $l -and $t -lt 240)
    $state = if ($l -match 'complete') { 'UP' } elseif ($l) { 'FAILED (see logs\ai_service.err.log)' } else { 'still starting' }
    Write-Host ("{0,-22} {1}" -f 'ai_service', $state)
}
& "$PSScriptRoot\start-frontend.ps1" -Dev:$Dev
Write-Host 'Shiksha Nation CRM: http://localhost:5174'
