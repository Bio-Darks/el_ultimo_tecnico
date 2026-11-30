$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$gdlint = Join-Path $root ".venv\Scripts\gdlint.exe"

if (-not (Test-Path $gdlint)) {
    throw "No se encontró gdlint. Ejecuta primero scripts\setup-tools.ps1."
}

Push-Location $root
try {
    & $gdlint src tests scenes scripts
    exit $LASTEXITCODE
}
finally {
    Pop-Location
}
