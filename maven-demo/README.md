# Maven Dependency Upgrade Demo

This module demonstrates a **breaking dependency upgrade** that requires code refactoring.

## Baseline (old dependency)
- `org.apache.httpcomponents:httpclient:4.5.13`
- Uses `org.apache.http.*` imports (HttpClient 4.x)

## Target (new dependency)
- `org.apache.httpcomponents.client5:httpclient5:5.2.1`
- Requires package changes to `org.apache.hc.*`

## How to test
```powershell
$env:JAVA_HOME="C:\Program Files\Microsoft\jdk-17.0.18.8-hotspot"
$env:PATH="$env:JAVA_HOME\bin;$env:PATH"

cd maven-demo

# baseline compile/test
..\tools\maven\apache-maven-3.9.6\bin\mvn.cmd test

# apply upgrade + refactor
powershell -ExecutionPolicy Bypass -File ..\scripts\java-dependency-upgrade.ps1
..\tools\maven\apache-maven-3.9.6\bin\mvn.cmd test

# reset to baseline
powershell -ExecutionPolicy Bypass -File ..\scripts\java-dependency-reset.ps1
```
