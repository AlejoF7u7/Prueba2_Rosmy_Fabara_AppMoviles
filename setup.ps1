# Prepara el proyecto en Windows. Se ejecuta una vez, dentro de la carpeta:
#   powershell -ExecutionPolicy Bypass -File setup.ps1
$ErrorActionPreference = "Stop"
function Paso($nombre, $accion) {
  Write-Host "==> $nombre"
  & $accion
  if ($LASTEXITCODE -ne 0) { throw "Fallo en: $nombre" }
}

# Genera lo que falta de android/. No reemplaza los archivos que ya existen.
Paso "flutter create" { flutter create --org com.refugio --project-name vigiaandes --platforms android . }
Paso "flutter pub get" { flutter pub get }

if (-not (Test-Path env.json)) {
  Copy-Item env.example.json env.json
  Write-Host "Se creo env.json: pon ahi la URL y la clave publica de Supabase."
}

Paso "flutter analyze" { flutter analyze --no-fatal-infos }
Paso "flutter test" { flutter test }
Write-Host "Listo. Para ejecutar: flutter run --dart-define-from-file=env.json"
