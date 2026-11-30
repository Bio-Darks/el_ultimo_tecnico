param(
    [string]$Godot = ""
)

$ErrorActionPreference = "Stop"
. "$PSScriptRoot\_godot.ps1"
$godot = Resolve-Godot -Explicit $Godot
$root = Split-Path -Parent $PSScriptRoot

Push-Location $root
try {
    & $godot --headless --path . -s addons/gdUnit4/bin/GdUnitCmdTool.gd -a tests --ignoreHeadlessMode
    exit $LASTEXITCODE
}
finally {
    Pop-Location
}
