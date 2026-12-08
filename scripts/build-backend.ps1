# Builds common_service (installed to ~/.m2) and then every CRM Spring Boot service jar.
# Usage: .\scripts\build-backend.ps1 [-Services admin_core_service]
param([string[]]$Services = @('auth_service','admin_core_service','notification_service','media_service','community_service'))
$ErrorActionPreference = 'Stop'
$backend = Join-Path (Split-Path $PSScriptRoot -Parent) 'backend'
. "$PSScriptRoot\env.ps1"

Write-Host '== building common_service'
Push-Location "$backend\common_service"
mvn -B -q clean install -DskipTests
if ($LASTEXITCODE) { Pop-Location; throw 'common_service build failed' }
Pop-Location

foreach ($s in $Services) {
    Write-Host "== building $s"
    Push-Location "$backend\$s"
    mvn -B -q clean package -DskipTests '-Dsentry.skip=true'
    if ($LASTEXITCODE) { Pop-Location; throw "$s build failed" }
    Pop-Location
}
Write-Host 'All CRM backend services built.'
