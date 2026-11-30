$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$venv = Join-Path $root ".venv"

py -3.12 -m venv $venv
if ($LASTEXITCODE -ne 0) {
    throw "No se pudo crear el entorno virtual con Python 3.12."
}

& (Join-Path $venv "Scripts\python.exe") -m pip install --upgrade pip
& (Join-Path $venv "Scripts\python.exe") -m pip install "gdtoolkit==4.5.0"

Write-Host "Herramientas instaladas en $venv"
exit $LASTEXITCODE
