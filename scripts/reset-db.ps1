# WIPES the CRM database (crm-postgres only) and rebuilds it.
#
#   .\scripts\reset-db.ps1          Clone auth/admin_core/notification/media/assessment from the Vacademy local
#                                   database (container vac-postgres). Same users, passwords, institute
#                                   and leads as Vacademy. Vacademy is only read (pg_dump), never changed.
#   .\scripts\reset-db.ps1 -Fresh   Build an empty database from the baselines + seed data instead.
#                                   Then create your institute/admin from the /signup page.
param([switch]$Fresh)
$ErrorActionPreference = 'Continue'
$root    = Split-Path $PSScriptRoot -Parent
$compose = "$PSScriptRoot\docker-compose.infra.yml"
# assessment_service holds community_service's tables (its datasource is ASSESSMENT_SERVICE_DB_URL).
$dbs     = 'auth_service','admin_core_service','notification_service','media_service','assessment_service'

if (-not $Fresh) {
    $src = docker inspect -f '{{.State.Running}}' vac-postgres 2>$null
    if ($src -ne 'true') {
        throw "vac-postgres is not running. Start the Vacademy infra first, or use -Fresh for an empty database."
    }
}

docker compose -f $compose down -v
docker compose -f $compose up -d
do { Start-Sleep 3 } while ((docker inspect -f '{{.State.Health.Status}}' crm-postgres) -ne 'healthy')

if (-not $Fresh) {
    foreach ($db in $dbs) {
        Write-Host "cloning $db from vac-postgres ..."
        # cmd.exe pipes bytes untouched; PowerShell 5.1 would re-encode the binary dump.
        cmd /c "docker exec vac-postgres pg_dump -U postgres -Fc --no-owner --no-privileges -d $db | docker exec -i crm-postgres pg_restore -U postgres -d $db --no-owner --no-privileges --exit-on-error"
        if ($LASTEXITCODE) { throw "clone failed for $db" }
    }
    $users = docker exec crm-postgres psql -U postgres -d auth_service -tAc "select count(*) from users"
    Write-Host "Database ready (cloned from Vacademy, $users users)."
    return
}

docker cp "$root\database\baseline\." crm-postgres:/tmp/baseline/
docker cp "$root\database\post_installation_data.sql" crm-postgres:/tmp/post.sql
docker cp "$root\database\seed-auth.sql" crm-postgres:/tmp/seed-auth.sql
docker cp "$root\database\seed-admin-core.sql" crm-postgres:/tmp/seed-admin-core.sql
foreach ($db in $dbs) {
    docker exec crm-postgres psql -U postgres -v ON_ERROR_STOP=1 -d $db -q -f "/tmp/baseline/$db.sql" | Out-Null
    if ($LASTEXITCODE) { throw "baseline failed for $db" }
}
docker exec crm-postgres psql -U postgres -v ON_ERROR_STOP=1 -d auth_service -q -f /tmp/seed-auth.sql
# The baseline marks V9 as applied without its rows, so replay it for the superadmin row
docker cp "$root\backend\auth_service\src\main\resources\db\migration\V9__Create_super_admin_user.sql" crm-postgres:/tmp/seed-superadmin.sql
docker exec crm-postgres psql -U postgres -v ON_ERROR_STOP=1 -d auth_service -q -f /tmp/seed-superadmin.sql
docker exec crm-postgres psql -U postgres -v ON_ERROR_STOP=1 -d admin_core_service -q -f /tmp/seed-admin-core.sql
# community_service has no client_secret_key table, so that one block reports an error and is skipped.
docker exec crm-postgres psql -U postgres -q -f /tmp/post.sql | Out-Null
Write-Host 'Database ready (fresh). Sign up at http://localhost:5174/signup to create your institute.'
