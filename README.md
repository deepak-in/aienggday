# GrypeFix Demo: Vulnerable Image

This repo builds a **deliberately vulnerable** RHEL8 + Java 17 image so you can test Grype scans and an auto-fix workflow.

## What it does
Builds a container image with intentionally old Java libraries, runs Grype, then optionally applies a Dockerfile fix and rescans.

## How to run
```powershell
# Build + scan (before)
.\scripts\grypefix.ps1

# Apply fix + rebuild + rescan
.\scripts\grypefix.ps1 -ApplyFix

# Reset Dockerfile to vulnerable baseline
.\scripts\reset.ps1

# Generate dependency upgrade plan from Grype JSON
.\scripts\dependency-upgrade.ps1 -ReportPath reports\grype.before.json

# Generate Grype-based fix recommendations
.\scripts\grype-recommendations.ps1 -ReportPath reports\grype.before.json

# Java/Maven dependency upgrade demo (breaking change)
$env:JAVA_HOME="C:\Program Files\Microsoft\jdk-17.0.18.8-hotspot"
$env:PATH="$env:JAVA_HOME\bin;$env:PATH"

cd maven-demo
..\tools\maven\apache-maven-3.9.6\bin\mvn.cmd test
powershell -ExecutionPolicy Bypass -File ..\scripts\java-dependency-upgrade.ps1
..\tools\maven\apache-maven-3.9.6\bin\mvn.cmd test
powershell -ExecutionPolicy Bypass -File ..\scripts\java-dependency-reset.ps1
```

## Demo steps
1. Run `.\scripts\grypefix.ps1` and show the `Before:` severity counts.
2. Run `.\scripts\grypefix.ps1 -ApplyFix` and show the `After:` counts.
3. Open `reports\summary.txt` to show the before/after delta.
4. Run `.\scripts\reset.ps1` to restore the vulnerable baseline for another demo.
5. Run `.\scripts\dependency-upgrade.ps1` to generate `reports\dependency-upgrade.md`.
6. Run `.\scripts\grype-recommendations.ps1` to generate `reports\grype-recommendations.md`.
7. Run the Maven demo in `maven-demo` to show a breaking dependency upgrade and refactor.
8. Run `java-dependency-reset.ps1` to restore the Maven baseline.

## Notes
- Dockerfile is intentionally vulnerable for scan testing.
- Uses open-source Grype and Maven artifacts.
- Grype binary is expected at `tools\grype\grype.exe`.
