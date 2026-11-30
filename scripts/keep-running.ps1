$ErrorActionPreference = "Continue"
$Root = "D:\Projects\server-deployment-learning\server-deployment-learning"
$Node = "D:\Installed Programms\node.exe"
$Log = Join-Path $Root "server-supervisor.log"
$ClientEntry = Join-Path $Root "client\node_modules\vite\bin\vite.js"
$ApiEntry = Join-Path $Root "server\src\index.js"

function Write-Log([string]$Message) {
  Add-Content -Path $Log -Value "$(Get-Date -Format o) $Message"
}

function Test-Http([string]$Url) {
  try {
    $response = Invoke-WebRequest -UseBasicParsing -Uri $Url -TimeoutSec 3
    return ($response.StatusCode -ge 200 -and $response.StatusCode -lt 500)
  } catch { return $false }
}

while ($true) {
  if (-not (Test-Http "http://127.0.0.1:5173/")) {
    if (Test-Path $ClientEntry) {
      Start-Process -FilePath $Node -ArgumentList @($ClientEntry, "--host", "0.0.0.0") -WorkingDirectory (Join-Path $Root "client") -WindowStyle Hidden
      Write-Log "Started Vite frontend because health check failed."
    } else { Write-Log "Cannot start frontend: Vite entry not found." }
  }

  if (-not (Test-Http "http://127.0.0.1:5000/api/health")) {
    if (Test-Path $ApiEntry) {
      Start-Process -FilePath $Node -ArgumentList @($ApiEntry) -WorkingDirectory (Join-Path $Root "server") -WindowStyle Hidden
      Write-Log "Started API because health check failed."
    } else { Write-Log "Cannot start API: server entry not found." }
  }

  Start-Sleep -Seconds 30
}