param(
  [string]$DockerfilePath = "Dockerfile"
)

if (-not (Test-Path "$DockerfilePath.bak")) {
  throw "Backup not found: $DockerfilePath.bak"
}

Copy-Item "$DockerfilePath.bak" $DockerfilePath -Force
Write-Host "Restored $DockerfilePath from $DockerfilePath.bak"
