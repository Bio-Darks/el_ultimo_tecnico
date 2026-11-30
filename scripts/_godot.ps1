function Resolve-Godot {
    param([string]$Explicit = "")

    if ($Explicit) {
        return $Explicit
    }
    if ($env:GODOT_BIN) {
        return $env:GODOT_BIN
    }
    foreach ($name in @("godot", "godot4")) {
        $command = Get-Command $name -ErrorAction SilentlyContinue
        if ($command) {
            return $command.Source
        }
    }
    throw "Godot no encontrado. Define GODOT_BIN con la ruta a Godot 4.7.2 (por ejemplo, C:\ruta\Godot_v4.7.2-stable_win64_console.exe)."
}
