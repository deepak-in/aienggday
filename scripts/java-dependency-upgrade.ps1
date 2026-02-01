param(
  [string]$ProjectDir = "maven-demo",
  [string]$PomPath = "pom.xml"
)

if (-not (Test-Path $ProjectDir)) {
  # Fallback to current directory if caller is already inside the project
  $ProjectDir = "."
}

$projectRoot = Resolve-Path $ProjectDir
$pomFullPath = if ([System.IO.Path]::IsPathRooted($PomPath)) { $PomPath } else { Join-Path $projectRoot $PomPath }

if (-not (Test-Path $pomFullPath)) {
  throw "POM not found: $pomFullPath"
}

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$pom = Get-Content -Raw $pomFullPath

# Replace httpclient 4.x with httpclient5
$pom = $pom -replace "org\\.apache\\.httpcomponents</groupId>\\s*<artifactId>httpclient</artifactId>\\s*<version>4\\.5\\.13</version>",
  "org.apache.httpcomponents.client5</groupId>`n      <artifactId>httpclient5</artifactId>`n      <version>5.2.1</version>"

if (-not (Test-Path "$pomFullPath.bak")) {
  Copy-Item $pomFullPath "$pomFullPath.bak" -Force
}
[System.IO.File]::WriteAllText((Resolve-Path $pomFullPath), $pom, $utf8NoBom)

# Refactor Java imports from httpclient 4.x to 5.x
$srcFiles = Get-ChildItem -Path (Join-Path $projectRoot "src") -Recurse -Filter *.java
foreach ($file in $srcFiles) {
  $content = Get-Content -Raw $file.FullName
  $content = $content -replace "org\\.apache\\.http\\.client\\.methods\\.HttpGet", "org.apache.hc.client5.http.classic.methods.HttpGet"
  $content = $content -replace "org\\.apache\\.http\\.impl\\.client\\.CloseableHttpClient", "org.apache.hc.client5.http.impl.classic.CloseableHttpClient"
  $content = $content -replace "org\\.apache\\.http\\.impl\\.client\\.HttpClients", "org.apache.hc.client5.http.impl.classic.HttpClients"
  if (-not (Test-Path "$($file.FullName).bak")) {
    Copy-Item $file.FullName "$($file.FullName).bak" -Force
  }
  [System.IO.File]::WriteAllText($file.FullName, $content, $utf8NoBom)
}

Write-Host "Upgraded dependency to httpclient5 and refactored imports."
