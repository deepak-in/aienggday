# Hackathon Submission Details

## Track
Track 1: Agentic Software Engineering with Codex

## Repo requirements (README checklist)
- What it does: see README "What it does"
- How to run (exact commands): see README "How to run"
- Demo steps: see README "Demo steps"

## Project write-up (<= 500 chars)
GrypeFix is an agentic SDLC tool that scans a RHEL8 Java 17 microservice image with Grype, auto-upgrades vulnerable libraries and OS packages, rebuilds the image, and rescans to show a clear vulnerability delta. It turns noisy CVE reports into safe, reproducible fixes and a PR-style summary that unblocks releases faster.

## OpenAI usage write-up (<= 500 chars)
Used OpenAI models to design the remediation workflow, generate the auto-fix script logic, and produce the demo instructions and PR-style summary output. The model guided the SDLC automation flow (scan → triage → patch → rebuild → rescan) while keeping the implementation purely open-source.

## Demo video checklist (<= 2 minutes)
1. Show README and commands
2. Run `.\scripts\grypefix.ps1` (before)
3. Run `.\scripts\grypefix.ps1 -ApplyFix` (after)
4. Open `reports\summary.txt`
5. Run `.\scripts\reset.ps1` to reset for repeat demos
