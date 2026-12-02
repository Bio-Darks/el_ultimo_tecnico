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
# Run completa sin UI: 3 días, 6 encargos, rutas, victoria/derrota y borrado del guardado
& $env:GODOT_BIN --headless --path . -s scripts/smoke_run.gd

# Los tres minijuegos 2D de fallback
& $env:GODOT_BIN --headless --path . -s scripts/smoke_minigames.gd

# Los cuatro minijuegos 3D con precisión extra (ruta + causa secundaria)
& $env:GODOT_BIN --headless --path . -s scripts/smoke_minigames_3d.gd

# Los cuatro casos nuevos (altavoz, cámara, botón y soldadura)
& $env:GODOT_BIN --headless --path . -s scripts/smoke_new_faults.gd

# Foto, apagón y susurro forzados durante una reparación
& $env:GODOT_BIN --headless --path . -s scripts/smoke_horror.gd

# Flujo de UI con botones reales: menú, diagnóstico, ruta, reparación 3D, entrega y evento
& $env:GODOT_BIN --headless --path . -s scripts/smoke_ui.gd

# Clic real proyecto del mundo 3D al SubViewport del CRT
& $env:GODOT_BIN --headless --path . -s scripts/smoke_crt_input.gd

# Guardar/reanudar en el cierre de día
& $env:GODOT_BIN --headless --path . -s scripts/smoke_resume.gd

# Captura del prototipo 3D aislado
& $env:GODOT_BIN --path . -s scripts/capture_3d.gd

# Capturas visuales del juego completo (requiere ventana; guarda en screenshots/)
& $env:GODOT_BIN --path . -s scripts/capture_screens.gd
```

Los scripts de humo no sustituyen a las pruebas de `tests/`: son comprobaciones
de integración para detectar regresiones de flujo y de UI. En la v0.4,
`smoke_ui` ejercita la ruta 3D real de reparación; `smoke_crt_input` verifica
la proyección del ratón al monitor; `smoke_minigames` conserva la cobertura de
los minijuegos 2D de fallback.
