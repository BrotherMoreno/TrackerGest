# Genera la build web lista para GitHub Pages en la carpeta docs\
#   powershell -ExecutionPolicy Bypass -File scripts\build_web.ps1 -Repo yape-tracker
param([string]$Repo = "yape-tracker")
$ErrorActionPreference = "Stop"
Set-Location (Split-Path $PSScriptRoot -Parent)
flutter build web --release --base-href "/$Repo/"
if (Test-Path docs) { Remove-Item docs -Recurse -Force }
Copy-Item build\web docs -Recurse
New-Item docs\.nojekyll -ItemType File -Force | Out-Null
Write-Host "Build lista en docs\ . Súbela a GitHub (Settings > Pages > Deploy from branch > /docs)." -ForegroundColor Green
