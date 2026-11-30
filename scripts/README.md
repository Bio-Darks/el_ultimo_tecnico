# Scripts de desarrollo

Automatización local de El Último Técnico. No forman parte del juego exportado.

## Requisitos

- Godot **4.7.2 stable**.
- Python **3.12** para `gdtoolkit` (solo lint y formato).
- PowerShell 5.1 o superior.

## Configurar Godot

```powershell
$env:GODOT_BIN = "C:\Users\manue\Downloads\Godot_v4.7.2-stable_win64_console.exe"
```

También funciona si `godot` está en el `PATH` o si pasas `-Godot` a los scripts.

## Comandos

```powershell
# Instalar gdtoolkit 4.5.0 en .venv
./scripts/setup-tools.ps1

# Ejecutar el juego
./scripts/run.ps1

# Pruebas de gdUnit4 (headless)
./scripts/test.ps1

# Linter y formateador
./scripts/lint.ps1
./scripts/format.ps1
./scripts/format.ps1 -Check
```

## Pruebas de humo y capturas

Estos scripts son herramientas de desarrollo. Escriben en `user://` y algunos
generan capturas en `screenshots/` (ignorada por Git).

```powershell
# Run completa sin UI: 3 días, 6 encargos, victoria/derrota y borrado del guardado
& $env:GODOT_BIN --headless --path . -s scripts/smoke_run.gd

# Los tres minijuegos con entrada simulada
& $env:GODOT_BIN --headless --path . -s scripts/smoke_minigames.gd

# Flujo de UI con botones reales: menú, diagnóstico, reparación, entrega y evento
& $env:GODOT_BIN --headless --path . -s scripts/smoke_ui.gd

# Guardar/reanudar en el cierre de día
& $env:GODOT_BIN --headless --path . -s scripts/smoke_resume.gd

# Captura del prototipo 3D aislado
& $env:GODOT_BIN --path . -s scripts/capture_3d.gd

# Capturas visuales del juego completo (requiere ventana; guarda en screenshots/)
& $env:GODOT_BIN --path . -s scripts/capture_screens.gd
```

Los scripts de humo no sustituyen a las pruebas de `tests/`: son comprobaciones
de integración para detectar regresiones de flujo y de UI. En el MVP 3D, los
minijuegos que ejercita `smoke_ui` siguen siendo los overlays 2D actuales; se
actualizarán cuando los minijuegos pasen al banco 3D.
