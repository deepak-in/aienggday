param(
  [string]$ReportPath = "reports\\grype.before.json",
  [string]$OutPath = "reports\\dependency-upgrade.md"
)

if (-not (Test-Path $ReportPath)) {
  throw "Report not found: $ReportPath"
}

$data = Get-Content -Raw $ReportPath | ConvertFrom-Json

$rows = @()
foreach ($m in $data.matches) {
  $pkg = $m.artifact
  $vuln = $m.vulnerability
  if (-not $pkg -or -not $vuln) { continue }

  $fixes = @()
  if ($vuln.fix -and $vuln.fix.versions) {
    $fixes = $vuln.fix.versions
  }

  $rows += [pscustomobject]@{
    Package = $pkg.name
    Current = $pkg.version
    Type = $pkg.type
    Vulnerability = $vuln.id
    Severity = $vuln.severity
    FixVersions = ($fixes -join ", ")
  }
}

$grouped = $rows | Sort-Object Package, Vulnerability

$total = $grouped.Count
$withFix = ($grouped | Where-Object { $_.FixVersions -ne "" }).Count

$md = @()
$md += "# Dependency Upgrade Plan"
$md += ""
$md += "Source report: $ReportPath"
$md += ""
$md += "Total findings: $total"
$md += "Findings with fixes: $withFix"
$md += ""
$md += "| Package | Current | Type | Vulnerability | Severity | Fix Versions |"
$md += "|---|---|---|---|---|---|"
foreach ($r in $grouped) {
  $md += "| $($r.Package) | $($r.Current) | $($r.Type) | $($r.Vulnerability) | $($r.Severity) | $($r.FixVersions) |"
}

$md | Set-Content -Encoding utf8 $OutPath
Write-Host "Wrote $OutPath"
