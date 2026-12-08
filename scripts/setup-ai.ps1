# One-time: creates backend\ai_service\.venv-win with Python 3.12 and installs its packages (several minutes).
# Installs requirements.lock.txt: the exact package versions of Vacademy's working ai_service environment,
# minus mediapipe. requirements.txt pins mediapipe==0.10.14, which PyPI no longer offers for Python 3.12 on
# Windows; it is imported lazily by the video-reel features only, which the CRM does not use.
$ai = Join-Path (Split-Path $PSScriptRoot -Parent) 'backend\ai_service'
$py = "$env:LOCALAPPDATA\Programs\Python\Python312\python.exe"
if (-not (Test-Path $py)) { $py = (Get-Command python -EA Stop).Source }
& $py -m venv "$ai\.venv-win"
& "$ai\.venv-win\Scripts\python.exe" -m pip install --disable-pip-version-check -r "$ai\requirements.lock.txt"
if ($LASTEXITCODE) { throw 'pip install failed' }
Write-Host 'ai_service environment ready.'
