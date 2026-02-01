param(
  [string]$ReportPath = "reports\\grype.before.json",
  [string]$OutPath = "reports\\grype-recommendations.md"
)

if (-not (Test-Path $ReportPath)) {
  throw "Report not found: $ReportPath"
}

$data = Get-Content -Raw $ReportPath | ConvertFrom-Json

$findings = @()
foreach ($m in $data.matches) {
  $pkg = $m.artifact
  $vuln = $m.vulnerability
  if (-not $pkg -or -not $vuln) { continue }

  $fixVersions = @()
  if ($vuln.fix -and $vuln.fix.versions) {
    $fixVersions = $vuln.fix.versions
  }

  $findings += [pscustomobject]@{
    Package = $pkg.name
    Current = $pkg.version
    Type = $pkg.type
    Vulnerability = $vuln.id
    Severity = $vuln.severity
    FixVersions = ($fixVersions -join ", ")
  }
}

$summary = $findings | Group-Object Package, Current, Type |
  ForEach-Object {
    $items = $_.Group
    [pscustomobject]@{
      Package = $items[0].Package
      Current = $items[0].Current
      Type = $items[0].Type
      MaxSeverity = ($items | Select-Object -ExpandProperty Severity | Sort-Object -Descending | Select-Object -First 1)
      FixVersions = ($items | Select-Object -ExpandProperty FixVersions | Where-Object { $_ -ne "" } | Select-Object -Unique) -join ", "
      Vulnerabilities = ($items | Select-Object -ExpandProperty Vulnerability | Select-Object -Unique) -join ", "
    }
  } | Sort-Object MaxSeverity, Package

$md = @()
$md += "# Grype Fix Recommendations"
$md += ""
$md += "Source report: $ReportPath"
$md += ""
$md += "| Package | Current | Type | Max Severity | Fix Versions | Vulnerabilities |"
$md += "|---|---|---|---|---|---|"
foreach ($r in $summary) {
  $md += "| $($r.Package) | $($r.Current) | $($r.Type) | $($r.MaxSeverity) | $($r.FixVersions) | $($r.Vulnerabilities) |"
}

$md | Set-Content -Encoding utf8 $OutPath
Write-Host "Wrote $OutPath"
