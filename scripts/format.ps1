param(
    [switch]$Check
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$gdformat = Join-Path $root ".venv\Scripts\gdformat.exe"

if (-not (Test-Path $gdformat)) {
    throw "No se encontró gdformat. Ejecuta primero scripts\setup-tools.ps1."
}

Push-Location $root
try {
    if ($Check) {
        & $gdformat --check src tests scenes scripts
    }
    else {
        & $gdformat src tests scenes scripts
    }
    exit $LASTEXITCODE
}
finally {
    Pop-Location
}
