# El Último Técnico

Roguelite de reparación de equipos en **3D PS1 / terror analógico**. Eres el último técnico independiente de un barrio que aprendió a sustituir en vez de reparar. El taller está en un edificio que se apaga, la lluvia no para y los encargos no siempre son lo que parecen.

## Estado

**v0.3.0 jugable.** Run completa de 3 días con:

- Mundo 3D procedural: taller, banco, teléfono, CRT, herramientas y luces.
- **Tres minijuegos 3D** sobre el teléfono: despegar pantalla, tornillos/conector y limpiar placa.
- **Diagnóstico por evidencias**: síntomas solapados y lecturas de pruebas, no respuestas directas.
- Clientes exigentes y **reclamaciones** si entregas sin evidencia suficiente.
- **Propinas, rachas, reseñas, sellos y animaciones de recompensa**.
- Guardado con migración de la versión 1 del esquema.

La UI sigue siendo un overlay CRT con transiciones y foco de cámara; todavía no es una pantalla 3D interactiva completa. El arte 3D es procedural y está en pulido. Android no se ha probado.

El prototipo 2D anterior se conserva en la rama **`prototype/2d-manual`**.

## Concepto

Cada partida es una semana de trabajo. Recibes encargos, diagnosticas con información incompleta, compras piezas y reparas. El reloj avanza por acción; el alquiler vence al final. Si la caja queda en negativo o la reputación llega a cero, el taller cierra.

- **Bucle**: ticket → lecturas → hipótesis → pieza → reparación 3D → entrega/reseña → noche.
- **Run**: 3 días, 8 casos, 2-3 encargos por día.
- **Fallo**: caja negativa al cerrar o reputación a 0.
- **Meta**: al ganar se desbloquea el limpiador ultrasónico.
- **Estética**: PS1/PSX, texturas generadas de 64 px, dithering, niebla, CRT/VHS, taller low-poly.

## Diagnóstico

Los síntomas se solapan: “no carga” puede ser batería, puerto u oxidación; “se apaga” puede ser batería, puerto o placa. Las pruebas devuelven **datos** (voltajes, continuidad, consumo, temperatura, respuesta táctil) y el jugador decide.

- **Inspección visual**: 10 min.
- **Multímetro**: 25 min (10 con la herramienta).
- **Sustitución**: 30 min + $18; aísla el módulo y da evidencia completa.
- **Evidencia completa**: visual + multímetro, o sustitución.
- **Cliente exigente**: si entregas sin evidencia completa, hay reclamación: pago al 65%, sin propina y reseña mala.
- Fallar una hipótesis cuesta 20 min y 3 de reputación.

## Recompensas

- **Reparación perfecta** (≥90): propina base de $8.
- **Racha**: +$2 por entrega previa, hasta +$10.
- **Reseña** de 1 a 5 estrellas según perfección, puntualidad, calidad, fiabilidad, reputación y reclamación.
- La racha se rompe al fallar, abandonar, reclamar o cerrar el día con un encargo abierto.
- Sellos “PERFECTO”, “RACHA xN”, “PROPINA +$X” y “RECLAMACIÓN”, texto flotante, flashes, glitch y contador de caja animado.
- Resumen diario con caja, propinas, perfectas, racha y mejor reparación.

## Requisitos

- **Godot 4.7.2 stable**.
- Windows para la verificación actual (escritorio primero).
- **Python 3.12** solo para lint/formato (`gdtoolkit`).
- Android queda para una fase posterior; no se ha probado en móvil.

## Cómo ejecutar

```powershell
$env:GODOT_BIN = "C:\Users\manue\Downloads\Godot_v4.7.2-stable_win64_console.exe"
./scripts/run.ps1
```

También puedes abrir `project.godot` con Godot 4.7.2.

## Controles

- Ratón: apuntar, pulsar y arrastrar.
- Cámara fija en el banco; las transiciones de cámara las controla el juego.
- En los minijuegos 3D: mantener y arrastrar sobre el teléfono.
- La HUD muestra tiempo, progreso, daño y calor.
- El guardado es automático tras cada acción importante.

## Pruebas y calidad

```powershell
./scripts/setup-tools.ps1   # una vez
./scripts/format.ps1
./scripts/lint.ps1
./scripts/test.ps1
```

- **48 pruebas** de core/contenido con gdUnit4 6.2.3 en headless.
- Scripts de humo en `scripts/`: run completa, minijuegos, UI, reanudación y capturas.
- El flujo de UI se prueba pulsando botones reales y ejecutando la ruta 3D de reparación.

## Estructura

```
src/core/       Lógica pura: run, economía, diagnóstico, reparación, recompensas
src/entities/   Modelos de contenido y ContentDB
src/config/     Datos de contenido y balance
src/systems/    GameSession, guardado y SFX
scenes/3d/      Mundo procedural, texturas, shaders y minijuegos 3D
scenes/screens/ Menú, taller, cierre de día y final (CRT)
scenes/main.gd  Escena 3D + capas de UI, feedback y postproceso
tests/          gdUnit4
scripts/        Ejecución, lint, formato, pruebas y capturas
docs/           Arquitectura, gameplay y ADR
```

## Limitaciones conocidas

- La UI sigue siendo un overlay CRT: las transiciones y el foco de cámara ayudan, pero no es una terminal 3D interactiva completa.
- El arte 3D es procedural y todavía tiene aristas: modelos y animaciones se siguen puliendo.
- Algunos rótulos/objetivos 3D pueden competir con la HUD; se está ajustando.
- Android no verificado.
- La UI usa una fuente del sistema; para distribuir hay que empaquetar una OFL.
- No hay causa secundaria oculta completa: la reclamación por evidencia incompleta cubre parte de esa tensión.

## Documentación

- [Roadmap](ROADMAP.md)
- [Arquitectura](docs/architecture.md)
- [Gameplay](docs/gameplay.md)
- [Decisiones (ADR)](docs/decisions/)
- [Créditos](assets/CREDITS.md)

## Licencia

La licencia del código está pendiente de decidir. No hay assets externos de arte ni audio: geometría, texturas y SFX son procedurales. La UI usa una fuente del sistema (`Consolas`/`Courier New`); para distribuir habrá que empaquetar una fuente OFL. Godot, gdUnit4 y gdtoolkit conservan sus licencias; se registran en [assets/CREDITS.md](assets/CREDITS.md).
