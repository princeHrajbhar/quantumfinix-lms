# Stops the CRM processes started by these scripts; add -Infra to also stop crm-postgres/crm-redis.
param([switch]$Infra)
$logs = "$PSScriptRoot\logs"
Get-ChildItem $logs -Filter *.pid -EA 0 | ForEach-Object {
    $id = [int](Get-Content $_.FullName)
    taskkill /PID $id /T /F 2>$null | Out-Null
    Remove-Item $_.FullName
    Write-Host "stopped $($_.BaseName)"
}
if ($Infra) { docker compose -f "$PSScriptRoot\docker-compose.infra.yml" down }
