# El Último Técnico

Roguelite de reparación de equipos en **3D PS1 / terror analógico**. Eres el último técnico independiente de un barrio que aprendió a sustituir en vez de reparar. El taller está en un edificio que se apaga, la lluvia no para y los encargos no siempre son lo que parecen.

## Estado

**MVP 3D jugable — v0.2.0.** La run completa de 3 días funciona: encargos, diagnóstico, piezas, reparación, entrega, cierre de día, tienda, eventos, guardado y desbloqueo persistente.

Es un MVP consciente: el mundo, el banco y el teléfono son 3D procedurales, pero la UI sigue siendo un overlay CRT 2D y los minijuegos actuales son overlays 2D. Las tres limitaciones conocidas están registradas en el roadmap:

1. La mezcla 3D/2D se siente pegada; faltan animaciones y una UI diegética.
2. Los síntomas delatan la avería casi al 100%; el diagnóstico necesita ambigüedad y pruebas reales.
3. Falta feedback y recompensa a corto plazo ("dopamina").

El prototipo 2D anterior se conserva en la rama **`prototype/2d-manual`**.

## Concepto

Cada partida es una semana de trabajo. Recibes encargos, diagnosticas con información incompleta, compras piezas y reparas. El reloj avanza por acción; el alquiler vence al final. Si la caja queda en negativo o la reputación llega a cero, el taller cierra.

- **Bucle**: ticket → diagnóstico → presupuesto/pieza → reparación → entrega → noche.
- **Run**: 3 días, 8 casos posibles, 2-3 encargos por día.
- **Fallo**: caja negativa al cerrar o reputación a 0.
- **Meta**: al ganar se desbloquea el limpiador ultrasónico para la siguiente run.
- **Estética**: PS1/PSX, texturas generadas de 64 px, dithering, niebla, CRT/VHS, taller low-poly.

## Características del MVP

- Habitación 3D procedural: banco, CRT, teléfono, herramientas, lámpara, cables, carteles y luces con parpadeo.
- Cámara fija en primera persona sobre el banco.
- Postproceso PS1: pixelado, cuantización de color, dithering, scanlines, ruido y viñeta.
- UI CRT con tipografía monoespaciada y terminal.
- 4 averías: pantalla, batería, puerto de carga y oxidación.
- 8 casos con clientes ficticios, presupuesto, dificultad y notas.
- 3 herramientas de tienda + 1 desbloqueo meta.
- 3 eventos de noche.
- Guardado JSON con reanudación, incluso en el cierre de día.
- 32 pruebas de core/contenido y scripts de humo para run, minijuegos, UI y guardado.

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

- Ratón: apuntar y pulsar botones.
- La cámara está fija en el banco; no hay movimiento libre.
- En los minijuegos actuales (overlay 2D): clic, mantener y arrastrar.
- `Esc` no se usa para pausar todavía; el guardado es automático tras cada acción importante.

## Pruebas y calidad

```powershell
./scripts/setup-tools.ps1   # una vez
./scripts/format.ps1
./scripts/lint.ps1
./scripts/test.ps1
```

El comando de pruebas usa **gdUnit4 6.2.3** en headless. Hay además scripts de humo en `scripts/`:

- `smoke_run.gd`: run completa de 3 días sin UI.
- `smoke_minigames.gd`: los tres minijuegos 2D actuales.
- `smoke_ui.gd`: flujo principal pulsando botones reales.
- `smoke_resume.gd`: guardar/reanudar en cierre de día.
- `capture_3d.gd` y `capture_screens.gd`: capturas de desarrollo.

## Estructura

```
src/core/       Lógica pura: run, economía, diagnóstico, reparación
src/entities/   Modelos de contenido y ContentDB
src/config/     Datos de contenido y balance
src/systems/    GameSession, guardado y SFX
scenes/3d/      Mundo procedural, texturas y shaders PS1
scenes/screens/ Menú, taller, cierre de día y fin de run (CRT)
scenes/main.gd  Escena 3D + capas de UI y postproceso
tests/          gdUnit4
scripts/        Ejecución, lint, formato, pruebas y capturas
docs/           Arquitectura, gameplay y ADR
```

## Limitaciones conocidas y siguiente paso

La v0.3 se centra en que el taller se sienta como un juego y no como un formulario sobre un fondo 3D:

- **UI diegética y animación**: terminal CRT dentro del mundo, transiciones de cámara, arranque del monitor, texto que se escribe, parpadeos, teléfono que gira/levanta y herramientas que se mueven.
- **Minijuegos 3D**: despegar, atornillar y limpiar directamente sobre el teléfono, con partículas, sonido y feedback físico.
- **Diagnóstico profundo**: síntomas ambiguos y solapados, lecturas de multímetro, pruebas probabilísticas, causas secundarias y clientes que no dicen toda la verdad.
- **Dopamina**: bonus por reparación perfecta, propinas, reseñas, rachas, sellos, caja registradora, partículas y revelación de desbloqueos.

Estas mejoras están en el [ROADMAP](ROADMAP.md) y pendientes de priorizar.

## Documentación

- [Roadmap](ROADMAP.md)
- [Arquitectura](docs/architecture.md)
- [Gameplay](docs/gameplay.md)
- [Decisiones (ADR)](docs/decisions/)
- [Créditos](assets/CREDITS.md)

## Licencia

La licencia del código está pendiente de decidir. No hay assets externos de arte ni audio: las texturas, la geometría y los SFX son procedurales. La UI usa una fuente del sistema (`Consolas`/`Courier New`); para distribuir el juego habrá que empaquetar una fuente OFL. Godot, gdUnit4 y gdtoolkit conservan sus licencias; se registran en [assets/CREDITS.md](assets/CREDITS.md).
