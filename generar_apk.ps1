# Genera el APK release y lo copia a Escritorio\Prueba2\Rosmy_Fabara_A.apk
#   powershell -ExecutionPolicy Bypass -File generar_apk.ps1
$ErrorActionPreference = "Stop"
if (-not (Test-Path env.json) -or (Select-String -Path env.json -Pattern "TU-PROYECTO|TU_CLAVE" -Quiet)) {
  throw "Completa env.json antes de generar el APK."
}
flutter build apk --release --dart-define-from-file=env.json
if ($LASTEXITCODE -ne 0) { throw "No se genero el APK." }

$destino = Join-Path ([Environment]::GetFolderPath("Desktop")) "Prueba2"
New-Item -ItemType Directory -Force $destino | Out-Null
Copy-Item build\app\outputs\flutter-apk\app-release.apk (Join-Path $destino "Rosmy_Fabara_A.apk") -Force
Write-Host "APK guardado en $destino"
