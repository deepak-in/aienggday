# Grypefix Reference

## Files and locations
- Dockerfile: `Dockerfile`
- Backup: `Dockerfile.bak` (created on first `-ApplyFix`)
- Reports: `reports\grype.before.json`, `reports\grype.after.json`, `reports\summary.txt`
- Grype binary: `tools\grype\grype.exe`

## Script flags
`scripts\grypefix.ps1` parameters:
- `-Image` image tag (default: `vuln-java17:demo`)
- `-DockerfilePath` Dockerfile path (default: `Dockerfile`)
- `-GrypePath` Grype binary path (default: `.\tools\grype\grype.exe`)
- `-ReportsDir` reports directory (default: `reports`)
- `-ApplyFix` apply Dockerfile fixes, rebuild, and rescan

`scripts\reset.ps1` parameters:
- `-DockerfilePath` Dockerfile path (default: `Dockerfile`)

`scripts\dependency-upgrade.ps1` parameters:
- `-ReportPath` Grype JSON report (default: `reports\grype.before.json`)
- `-OutPath` Markdown output (default: `reports\dependency-upgrade.md`)

`scripts\grype-recommendations.ps1` parameters:
- `-ReportPath` Grype JSON report (default: `reports\grype.before.json`)
- `-OutPath` Markdown output (default: `reports\grype-recommendations.md`)

## Fix behavior
- Adds `microdnf update -y` before `microdnf install -y curl`
- Updates Maven Central URLs and JAR versions for:
  - `log4j-core` → 2.17.2
  - `log4j-api` → 2.17.2
  - `commons-collections` → 3.2.2
  - `jackson-databind` → 2.15.4

## Troubleshooting
- If PowerShell blocks scripts, run:
  `powershell -ExecutionPolicy Bypass -File .\scripts\grypefix.ps1`
- If Grype is missing, re-install into `tools\grype\`.
