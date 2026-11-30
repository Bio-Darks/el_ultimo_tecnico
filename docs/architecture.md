# Arquitectura — El Último Técnico

## 1. Visión general

Juego 3D con cámara fija en primera persona, estética PS1 y terminal CRT. Godot 4.7.2, GDScript y renderer GL Compatibility. La lógica está separada de la presentación: `src/core` se prueba sin abrir una ventana y el mundo 3D consume el estado de la run.

La v0.3 es jugable de principio a fin: run de 3 días, minijuegos 3D, diagnóstico por evidencias, reclamaciones y recompensas. La UI sigue siendo un overlay CRT con foco de cámara, no una terminal 3D interactiva completa; es la deuda principal de la v0.4.

## 2. Capas

| Capa | Responsabilidad | Depende de |
|---|---|---|
| `src/core` | Reglas puras: run, tiempo, economía, reputación, diagnóstico, reparación, recompensas | `src/entities`, utilidades |
| `src/entities` | Modelos de contenido y `ContentDB` | `RefCounted` |
| `src/systems` | `GameSession`, `SaveService`, `Sfx` (autoloads) | core, entities, Godot |
| `scenes/3d` | Mundo procedural, texturas, shaders, minijuegos 3D | Godot 3D |
| `scenes/screens` | Menú, taller, cierre de día y final (CRT) | systems, core, entities |
| `scenes/components` | Tema CRT, HUD de minijuego, feedback | screens/3D |
| `scenes/main.gd` | Escena 3D + capas de postproceso, UI y feedback | 3D + screens |
| `tests` | gdUnit4 y validación de contenido | core, entities |
| `src/config` | Datos de contenido y balance | — |

### Núcleo

- `RunState`: días, reloj, caja, reputación, cola, caso activo, racha, perfectas, propinas, reseñas, guardado.
- `Diagnosis`: pruebas, lecturas crudas, confianza, evidencia completa.
- `Repair`: dificultad, herramientas, resultado, fiabilidad y `perfect`.
- `Rewards`: propinas, rachas, estrellas, reclamaciones y frases de reseña.
- `Economy`: costes, ingresos, alquiler, gastos y quiebra.
- `CaseSelector`: reparto determinista.
- `ContentDB`: modelos de dispositivo, averías, piezas, clientes, casos, herramientas y eventos.
- `GameSession`: orquesta la run, guarda y emite señales (`state_changed`, `celebration`, `review_ready`, `minigame_requested`).
- `SaveService`: JSON versionado, escritura atómica y migración v1→v2.

## 3. Escena 3D

`scenes/main.tscn` es un `Node3D` con `scenes/main.gd`:

```
Main (Node3D)
├── BenchWorld (Node3D)          # mundo/muebles/teléfono/CRT/luces
├── Camera3D                     # fija; tweens de foco
├── PostFX (CanvasLayer 10)      # ps1_post.gdshader
├── UI (CanvasLayer 20)
│   ├── ScreenHost               # menú / taller / cierre / final
│   ├── MinigameHud              # HUD 3D
│   ├── FeedbackLayer            # sellos, flashes, glitch
│   └── Toast
└── CRT (CanvasLayer 30)         # scanlines/vignette
```

- **BenchWorld** (`scenes/3d/bench_world.gd`) construye la habitación, el banco, el teléfono, el CRT, las herramientas y las luces; expone `set_case`, `focus_bench`, `focus_phone`, `focus_crt`, `start_minigame`, `stop_minigame`, `minigame_finished`, `play_repair_success` y `play_delivery_feedback`.
- **RoomBuilder / PropKit / ToolBenchBuilder**: geometría y props procedurales; nada de assets externos.
- **CRTDisplay**: pantalla 3D con scanlines, estática y contenido de terminal.
- **ProcTextures**: texturas de 64×64 generadas con `Image`/`ImageTexture`.
- **Shaders**: `ps1_material` (vertex snapping, nearest), `ps1_post` (pixelado/dithering/scanlines/viñeta), `crt_overlay`, `crt_terminal`, `rain_window`, `target_pulse`.

### Minijuegos 3D

`scenes/3d/minigames/`:

- `RepairMinigame3D`: base con `setup`, `start`, `get_status` y `finished(score, detail)`.
- `HeatPry3D`: calor, púa, zona verde, daño, humo y pantalla que se levanta.
- `ScrewsConnector3D`: tornillos, tornillo atascado, tapa y conector.
- `Cleaning3D`: placa, cepillo, corrosión y chip frágil.

El integrador oculta la pantalla de taller, muestra la `MinigameHud`, llama a `GameSession.finish_repair(score)` al terminar y restaura el banco. El fallback 2D se conserva solo como red de seguridad.

## 4. UI CRT y feedback

- `UiTheme`: fósforo verde, paneles semitransparentes, tipografía monoespaciada.
- `GameScreen`: HUD superior, ticket/cola, lecturas, tablero de hipótesis, piezas, acciones, pistas y teléfono 3D al fondo.
- `DayEndScreen`: resumen del día (caja, propinas, perfectas, racha, mejor reparación), evento y tienda.
- `RunEndScreen`: final, estadísticas y celebración del desbloqueo.
- `FeedbackLayer`: sellos “PERFECTO”, “RACHA xN”, “PROPINA +$X”, “RECLAMACIÓN”, texto flotante, flash, glitch y screen shake de UI.
- `MinigameHud`: tiempo, progreso, daño y calor; no captura el ratón.
- La cámara hace transiciones al CRT al empezar el día y al banco/teléfono al reparar.

## 5. Diagnóstico

- Síntomas solapados (no cargar, apagarse, fallos raros).
- `FaultModel.test_data` contiene un resumen neutro y `readings` (voltaje, continuidad, consumo, temperatura, táctil).
- `Diagnosis.clue_for` devuelve el resumen; `readings_for` las lecturas; `evidence_complete` exige visual+multímetro o sustitución.
- La sustitución es concluyente: 30 min + $18.
- Clientes exigentes: sin evidencia completa, pago al 65%, sin propina y reseña ≤2 estrellas.
- La UI muestra evidencia y un tablero de hipótesis, no la respuesta.

## 6. Recompensas

- `Repair.outcome` añade `perfect` desde 90.
- `Rewards` calcula propina, racha, estrellas, pago y reclamación.
- `RunState` persiste `streak`, `perfect_repairs`, `tips_earned`, `last_review` y `day_stats`.
- `GameSession` emite `celebration` y `review_ready`.
- Resumen diario y final muestran las métricas.

## 7. Guardado

- `user://run.json` y `user://meta.json`.
- Esquema **2**; el wrapper y la run aceptan versión 1 y migran con defaults.
- Escritura atómica con `.tmp` y rename.
- Guardado tras cada acción importante y al cerrar el día.
- Reanudación en cierre de día: `continue_run` emite `day_ended`.
- El guardado de la run se borra al terminar; el meta persiste.

## 8. Pruebas

- **48 pruebas** de core/contenido con gdUnit4 6.2.3.
- `smoke_run.gd`: run completa de 3 días con recompensas.
- `smoke_ui.gd`: flujo de UI con botones reales y ruta 3D.
- `smoke_minigames.gd`: minijuegos (2D de fallback).
- `smoke_resume.gd`: guardado/reanudación.
- `capture_3d.gd`, `capture_screens.gd`: capturas.
- `scripts/test.ps1` ejecuta la suite.

## 9. Estructura

```
1_el_ultimo_tecnico/
├── project.godot
├── src/
│   ├── core/
│   ├── systems/
│   ├── entities/
│   └── config/
├── scenes/
│   ├── 3d/
│   │   ├── bench_world.gd
│   │   ├── room_builder.gd
│   │   ├── prop_kit.gd
│   │   ├── tool_bench_builder.gd
│   │   ├── crt_display.gd
│   │   ├── proc_textures.gd
│   │   ├── minigames/
│   │   └── shaders/
│   ├── screens/
│   ├── components/
│   ├── minigames/        # fallback 2D
│   └── main.gd
├── assets/
├── tests/
├── scripts/
└── docs/
```

## 10. Riesgos y deuda

- **UI no completamente diegética**: overlay CRT con cámara, no terminal 3D interactiva. v0.4.
- **Arte 3D en pulido**: rótulos/objetivos y saturación; se están ajustando.
- **Causas secundarias**: la reclamación por evidencia cubre parte, pero no hay averías secundarias reales.
- **Android**: no probado.
- **Fuente**: sistema; empaquetar OFL antes de distribuir.
- **Legibilidad CRT**: se ajusta con contraste/tamaños.

## 11. Decisiones relacionadas

- [ADR 0001 — Motor y stack](decisions/0001-motor-y-stack.md)
- [ADR 0002 — Estructura de run y guardado](decisions/0002-estructura-de-run-y-guardado.md)
- [ADR 0003 — Estética de manual de servicio](decisions/0003-estetica-y-pipeline-de-arte.md) (reemplazada)
- [ADR 0004 — Pivote a 3D PS1](decisions/0004-pivote-3d-ps1.md)
- [ADR 0005 — Diagnóstico por evidencias y recompensas](decisions/0005-diagnostico-y-recompensas.md)
