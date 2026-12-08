# Builds the CRM frontend into frontend\dist (production bundle served by start-frontend.ps1).
# Takes several minutes and up to ~6 GB of RAM; stop the dev server first if it is running.
$frontend = Join-Path (Split-Path $PSScriptRoot -Parent) 'frontend'
Push-Location $frontend
$env:NODE_OPTIONS = '--max-old-space-size=8192'
node node_modules\vite\bin\vite.js build
$code = $LASTEXITCODE
Remove-Item Env:NODE_OPTIONS -EA 0
Pop-Location
if ($code) { throw 'frontend build failed' }
Write-Host 'Frontend built into frontend\dist.'
