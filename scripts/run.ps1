param(
    [string]$Godot = ""
)

$ErrorActionPreference = "Stop"
. "$PSScriptRoot\_godot.ps1"
$godot = Resolve-Godot -Explicit $Godot
$root = Split-Path -Parent $PSScriptRoot

& $godot --path $root
exit $LASTEXITCODE
