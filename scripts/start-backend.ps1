# Starts the CRM's Spring Boot services in the background; logs go to scripts\logs.
# Usage: .\scripts\start-backend.ps1 [-Services auth_service,admin_core_service]
param([string[]]$Services = @('auth_service','admin_core_service','media_service','notification_service','community_service'))
$backend = Join-Path (Split-Path $PSScriptRoot -Parent) 'backend'
. "$PSScriptRoot\env.ps1"
$logs = "$PSScriptRoot\logs"; New-Item -ItemType Directory -Force $logs | Out-Null
$ports = @{ auth_service=9071; admin_core_service=9072; community_service=9073; media_service=9075; notification_service=9076 }

foreach ($s in $Services) {
    $jar = Get-ChildItem "$backend\$s\target" -Filter *.jar -EA 0 | Where-Object { $_.Name -notmatch 'original|sources' } | Select-Object -First 1
    if (-not $jar) { Write-Warning "$s : no jar, run .\scripts\build-backend.ps1 first"; continue }
    # community_service's DiagnosticsService only tolerates IOException from Config.fromCluster(); with
    # these set it gets past the port parse, fails on the missing service-account file, and disables K8s features.
    if ($s -eq 'community_service') { $env:KUBERNETES_SERVICE_HOST = 'localhost'; $env:KUBERNETES_SERVICE_PORT = '6443' }
    else { Remove-Item Env:KUBERNETES_SERVICE_HOST, Env:KUBERNETES_SERVICE_PORT -EA 0 }
    $p = Start-Process -FilePath "$env:JAVA_HOME\bin\java.exe" `
        -ArgumentList '-Xms128m','-Xmx640m','-DSENTRY_DSN=','-Duser.timezone=Asia/Kolkata','-jar',$jar.FullName,"--server.port=$($ports[$s])" `
        -RedirectStandardOutput "$logs\$s.log" -RedirectStandardError "$logs\$s.err.log" -WindowStyle Hidden -PassThru
    Set-Content "$logs\$s.pid" $p.Id
    Write-Host ("started {0,-22} pid {1,-7} port {2}" -f $s, $p.Id, $ports[$s])
    Start-Sleep -Seconds 3
}
