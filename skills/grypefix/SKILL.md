---
name: grypefix
description: "Scan container images with Grype, triage OS vs app vulnerabilities, and apply safe Dockerfile fixes for RHEL8 + Java 17 images. Use when you need an automated scan → fix → rescan workflow, especially in repos with Dockerfiles and Grype reports."
---

# Grypefix

## Overview

Run an end-to-end Grype remediation workflow: build an image, scan it, apply safe Dockerfile fixes, rebuild, and rescan.
Use this skill for demoable SDLC automation around container vulnerability remediation.

## Workflow Decision Tree

1. **Need a quick scan only** → run `.\scripts\grypefix.ps1`
2. **Need scan + auto-fix + rescan** → run `.\scripts\grypefix.ps1 -ApplyFix`
3. **Need to reset to the vulnerable baseline** → run `.\scripts\reset.ps1`

## Step-by-step Workflow

1. **Build & scan (baseline)**  
   - Build image from `Dockerfile`
   - Scan with Grype and record `reports\grype.before.json`
   - Print severity summary
2. **Apply fixes (optional)**  
   - Add `microdnf update -y` to mitigate OS CVEs
   - Upgrade known vulnerable Java libraries in the Dockerfile URLs
3. **Rebuild & rescan**  
   - Write `reports\grype.after.json`
   - Write `reports\summary.txt`
4. **Reset**  
   - Restore `Dockerfile` from `Dockerfile.bak` for a clean demo run

## Commands (Quick Start)

```powershell
# Baseline scan
.\scripts\grypefix.ps1

# Apply fixes + rescan
.\scripts\grypefix.ps1 -ApplyFix

# Reset to vulnerable baseline
.\scripts\reset.ps1
```

## Notes

If you need detailed flags or file locations, read `references\grypefix-reference.md`.
