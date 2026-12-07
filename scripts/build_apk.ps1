# Genera el APK en dist\yape_tracker.apk  (doble clic en CREAR_APK.bat)
$ErrorActionPreference = "Continue"
Set-Location (Split-Path $PSScriptRoot -Parent)
& "$PSScriptRoot\setup.ps1"
Write-Host "== Compilando APK (la primera vez tarda varios minutos) ==" -ForegroundColor Magenta
flutter build apk --release *>&1 | Tee-Object -FilePath build_apk.log
$apk = "build\app\outputs\flutter-apk\app-release.apk"
if (($LASTEXITCODE -ne 0) -or -not (Test-Path $apk)) {
  Write-Host ""
  Write-Host "La build fallo. Pasame el archivo build_apk.log (o las ultimas 40 lineas)." -ForegroundColor Red
  exit 1
}
New-Item dist -ItemType Directory -Force | Out-Null
Copy-Item $apk dist\yape_tracker.apk -Force
Write-Host "APK listo: dist\yape_tracker.apk" -ForegroundColor Green
