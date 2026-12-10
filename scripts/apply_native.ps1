# Instala en android\ : lector de notificaciones, receptor de "Compartir" y reglas R8 (idempotente).
$ErrorActionPreference = "Stop"
Set-Location (Split-Path $PSScriptRoot -Parent)
$manifest = "android\app\src\main\AndroidManifest.xml"
if (-not (Test-Path $manifest)) {
  Write-Host "No existe android\. Corre scripts\setup.ps1 primero." -ForegroundColor Yellow
  exit 0
}
$dest = "android\app\src\main\java\com\yapetracker\notif"
New-Item -ItemType Directory -Force $dest | Out-Null
Copy-Item native\android\*.java $dest -Force
Copy-Item native\android\proguard-rules.pro android\app\proguard-rules.pro -Force
Copy-Item native\android\res\* android\app\src\main\res\ -Recurse -Force

$xml = Get-Content $manifest -Raw
foreach ($pair in @(@("YapeNotificationService","service_snippet.xml"), @("ShareReceiverActivity","share_snippet.xml"))) {
  if ($xml -notmatch $pair[0]) {
    $snippet = Get-Content ("native\android\" + $pair[1]) -Raw
    $xml = $xml -replace "</application>", ($snippet + "`n    </application>")
  }
}
$xml = [regex]::Replace($xml, '(<application[^>]*?android:label=")[^"]*(")', '${1}TrackerGest${2}')
Set-Content $manifest $xml -NoNewline -Encoding UTF8

# Referenciar proguard-rules.pro en el build de release (si aun no esta)
$bg = Get-ChildItem android\app -Filter "build.gradle*" | Select-Object -First 1
if ($bg) {
  $c = Get-Content $bg.FullName -Raw
  if ($c -match 'proguard-android\.txt') {
    $c = $c -replace 'proguard-android\.txt', 'proguard-android-optimize.txt'
    Set-Content $bg.FullName $c -NoNewline -Encoding UTF8
  }
  if ($c -notmatch 'proguard-rules\.pro') {
    if ($bg.Name -like '*.kts') { $line = 'proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")' }
    else { $line = "proguardFiles getDefaultProguardFile('proguard-android-optimize.txt'), 'proguard-rules.pro'" }
    $re = New-Object System.Text.RegularExpressions.Regex('(?m)^([ \t]*)(signingConfig[ \t=].*?)(\r?)$')
    $c = $re.Replace($c, { param($m) $m.Groups[1].Value + $m.Groups[2].Value + $m.Groups[3].Value + "`n" + $m.Groups[1].Value + $line + $m.Groups[3].Value }, 1)
    Set-Content $bg.FullName $c -NoNewline -Encoding UTF8
  }
}
Write-Host "Nativo instalado: notificaciones de Yape + Compartir + icono + nombre TrackerGest + reglas R8." -ForegroundColor Green
