$ErrorActionPreference = 'Stop'
$port = 8088
$url = "http://localhost:$port/"
$projectRoot = Split-Path -Parent $PSScriptRoot

function Test-PortfolioServer {
  try {
    $response = Invoke-WebRequest -Uri $url -TimeoutSec 2 -UseBasicParsing
    return $response.StatusCode -eq 200
  } catch {
    return $false
  }
}

if (-not (Test-PortfolioServer)) {
  $python = (Get-Command python.exe -ErrorAction Stop).Source
  # Start-Process joins ArgumentList items into one command line, so quote the
  # project path explicitly because this workspace path contains spaces.
  $serverArgs = "-m http.server $port --bind 127.0.0.1 --directory `"$projectRoot`""
  Start-Process -FilePath $python -ArgumentList $serverArgs -WorkingDirectory $projectRoot -WindowStyle Hidden

  $ready = $false
  for ($attempt = 0; $attempt -lt 30; $attempt++) {
    Start-Sleep -Milliseconds 300
    if (Test-PortfolioServer) {
      $ready = $true
      break
    }
  }

  if (-not $ready) {
    throw "Portfolio server did not start on port $port. Check whether another process is using the port and that Python is installed."
  }
}

Start-Process $url
