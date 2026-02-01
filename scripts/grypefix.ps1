param(
  [string]$Image = "vuln-java17:demo",
  [string]$DockerfilePath = "Dockerfile",
  [string]$GrypePath = ".\\tools\\grype\\grype.exe",
  [string]$ReportsDir = "reports",
  [switch]$ApplyFix
)

function Require-Tool([string]$Path, [string]$Name) {
  if (-not (Test-Path $Path)) {
    throw "$Name not found at $Path"
  }
}

function Build-Image([string]$Tag, [string]$Dockerfile) {
  Write-Host "Building image $Tag..."
  docker build -t $Tag -f $Dockerfile .
  if ($LASTEXITCODE -ne 0) { throw "docker build failed" }
}

function Run-Grype([string]$Tag, [string]$OutFile, [string]$Grype) {
  Write-Host "Scanning image $Tag..."
  & $Grype $Tag -o json | Set-Content -Encoding utf8 $OutFile
  if ($LASTEXITCODE -ne 0) { throw "grype scan failed" }
}

function Summarize-Grype([string]$JsonPath) {
  $data = Get-Content -Raw $JsonPath | ConvertFrom-Json
  $severities = @()
  foreach ($m in $data.matches) {
    if ($m.vulnerability.severity) { $severities += $m.vulnerability.severity }
  }
  if ($severities.Count -eq 0) {
    return "No vulnerabilities found."
  }
  $groups = $severities | Group-Object | Sort-Object Name
  return ($groups | ForEach-Object { "{0}={1}" -f $_.Name, $_.Count }) -join ", "
}

function Apply-FixToDockerfile([string]$Path) {
  $content = Get-Content -Raw $Path
  if ($content -match "microdnf update -y") {
    Write-Host "microdnf update already present."
  } else {
    $content = $content -replace "microdnf install -y curl", "microdnf update -y && microdnf install -y curl"
  }

  $replacements = @(
    @{ Old = "log4j-core-2.14.1"; New = "log4j-core-2.17.2" },
    @{ Old = "log4j-core/2.14.1/"; New = "log4j-core/2.17.2/" },
    @{ Old = "log4j-api-2.14.1"; New = "log4j-api-2.17.2" },
    @{ Old = "log4j-api/2.14.1/"; New = "log4j-api/2.17.2/" },
    @{ Old = "commons-collections-3.2.1"; New = "commons-collections-3.2.2" },
    @{ Old = "commons-collections/3.2.1/"; New = "commons-collections/3.2.2/" },
    @{ Old = "jackson-databind-2.9.9"; New = "jackson-databind-2.15.4" },
    @{ Old = "jackson-databind/2.9.9/"; New = "jackson-databind/2.15.4/" }
  )

  foreach ($r in $replacements) {
    if ($content -notmatch [regex]::Escape($r.Old)) {
      Write-Host "Warning: $($r.Old) not found in Dockerfile."
    }
    $content = $content -replace [regex]::Escape($r.Old), $r.New
  }

  Set-Content -Encoding utf8 $Path $content
}

Require-Tool $GrypePath "Grype"
New-Item -ItemType Directory -Force $ReportsDir | Out-Null

$before = Join-Path $ReportsDir "grype.before.json"
$after  = Join-Path $ReportsDir "grype.after.json"
$summary = Join-Path $ReportsDir "summary.txt"

Build-Image $Image $DockerfilePath
Run-Grype $Image $before $GrypePath
$beforeSummary = Summarize-Grype $before
Write-Host "Before: $beforeSummary"

if ($ApplyFix) {
  Copy-Item $DockerfilePath "$DockerfilePath.bak" -Force
  Apply-FixToDockerfile $DockerfilePath
  Build-Image $Image $DockerfilePath
  Run-Grype $Image $after $GrypePath
  $afterSummary = Summarize-Grype $after
  Write-Host "After: $afterSummary"

  @(
    "Before: $beforeSummary",
    "After:  $afterSummary",
    "Dockerfile backup: $DockerfilePath.bak"
  ) | Set-Content -Encoding utf8 $summary
  Write-Host "Wrote $summary"
}
