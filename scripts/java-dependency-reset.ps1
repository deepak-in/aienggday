param(
  [string]$ProjectDir = "maven-demo"
)

$projectRoot = Resolve-Path $ProjectDir

$bakFiles = Get-ChildItem -Path $projectRoot -Recurse -Filter *.bak
if ($bakFiles.Count -eq 0) {
  throw "No .bak files found under $projectRoot. Run java-dependency-upgrade.ps1 first."
}

foreach ($bak in $bakFiles) {
  $target = $bak.FullName.Substring(0, $bak.FullName.Length - 4)
  Copy-Item $bak.FullName $target -Force
}

Write-Host "Restored Maven demo files from .bak backups."
