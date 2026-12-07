# Instalación del proyecto en Windows (PowerShell). Ejecutar desde cualquier carpeta:
#   powershell -ExecutionPolicy Bypass -File scripts\setup.ps1
$ErrorActionPreference = "Stop"
Set-Location (Split-Path $PSScriptRoot -Parent)
Write-Host "== Yape Tracker: instalación ==" -ForegroundColor Magenta

if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
  Write-Host "Flutter no está instalado o no está en el PATH. Lee REQUISITOS.md" -ForegroundColor Red
  exit 1
}

if (-not (Test-Path android) -or -not (Test-Path web)) {
  flutter create --platforms=android,web --project-name yape_tracker .
}
Remove-Item test\widget_test.dart -ErrorAction SilentlyContinue   # test de ejemplo que trae flutter create

# ML Kit (OCR) necesita minSdk 23 en Android
$g = Get-ChildItem android\app -Filter "build.gradle*" | Select-Object -First 1
if ($g) {
  (Get-Content $g.FullName) -replace 'minSdk(Version)?\s*=?\s*flutter\.minSdkVersion', 'minSdk = 23' | Set-Content $g.FullName
}

& "$PSScriptRoot\apply_native.ps1"
flutter pub get
flutter test
Write-Host ""
Write-Host "Listo. Ver en Chrome:  powershell -File scripts\run_web.ps1" -ForegroundColor Green
Write-Host "Ver en tu teléfono:    flutter run   (con el teléfono conectado por USB)" -ForegroundColor Green
