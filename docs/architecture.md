# Arquitectura — El Último Técnico

## 1. Visión general

Juego 3D con cámara fija en primera persona, estética PS1 y terminal CRT. Godot 4.7.2, GDScript y renderer GL Compatibility. La lógica está separada de la presentación: `src/core` se prueba sin abrir una ventana y el mundo 3D consume el estado de la run.

La v0.4.1 es jugable de principio a fin: run de 3 días, plan de reparación con rutas y causas secundarias, reparaciones contextuales, clientes procedurales con cara y horror por tensión, campaña de 4 semanas, 8 eventos y menú CRT interactivo. La pantalla de gestión del taller sigue siendo un overlay CRT; llevarla entera al monitor es la deuda principal de la v0.5.

## 2. Capas

| Capa | Responsabilidad | Depende de |
|---|---|---|
| `src/core` | Reglas puras: run, tiempo, economía, reputación, diagnóstico, reparación, plan, paciencia, campaña y recompensas | `src/entities`, utilidades |
| `src/entities` | Modelos de contenido, rutas, complicaciones y `ContentDB` | `RefCounted` |
| `src/systems` | `GameSession`, `SaveService`, `Sfx` (autoloads) | core, entities, Godot |
| `scenes/3d` | Mundo procedural, texturas, shaders, minijuegos 3D | Godot 3D |
| `scenes/screens` | Terminal CRT, taller, cierre de día y final | systems, core, entities |
| `scenes/components` | Tema CRT, HUD de minijuego, feedback | screens/3D |
| `scenes/main.gd` | Escena 3D + capas de postproceso, UI, feedback e input del CRT | 3D + screens |
| `tests` | gdUnit4 y validación de contenido | core, entities |
| `src/config` | Datos de contenido y balance | — |

### Núcleo

- `RunState`: días, reloj, caja, reputación, cola, caso activo, racha, perfectas, propinas, reseñas, paciencia, ruta, causa secundaria, semana, upgrades y guardado.
- `Diagnosis`: pruebas, lecturas crudas, confianza, evidencia completa.
- `RepairPlan`: rutas disponibles, probabilidad de causa secundaria, dificultad/precisión/tiempo/riesgo resultantes.
- `Patience`: paciencia inicial, desgaste por acción y arquetipo, estados de ánimo.
- `Repair`: dificultad base, herramientas, resultado, fiabilidad efectiva y `perfect`.
- `Rewards`: propinas, rachas, estrellas, reclamaciones, paciencia y frases de reseña.
- `Campaign`: contratos, nota S/A/B/C, Fama, hitos y desbloqueos.
- `ClientLooks` (config) y `ClientPresence` (core): perfiles visuales y tensión/horror de los clientes.
- `Economy`: costes, ingresos, alquiler semanal, gastos y quiebra.
- `CaseSelector`: reparto determinista.
- `ContentDB`: modelos de dispositivo, averías, piezas, clientes, casos, herramientas, rutas, complicaciones y eventos.
- `GameSession`: orquesta la run, la campaña, guarda y emite señales (`state_changed`, `celebration`, `review_ready`, `minigame_requested`).
- `SaveService`: JSON versionado, escritura atómica y migración v1/v2→v3.

## 3. Escena 3D

`scenes/main.tscn` es un `Node3D` con `scenes/main.gd`:

```
Main (Node3D)
├── BenchWorld (Node3D)          # mundo/muebles/teléfono/CRT/luces/cliente
├── Camera3D                     # fija; tweens de foco
├── PostFX (CanvasLayer 10)      # ps1_post.gdshader
├── UI (CanvasLayer 20)
│   ├── ScreenHost               # taller / cierre / final
│   ├── MinigameHud              # HUD 3D
│   ├── FeedbackLayer            # sellos, flashes, glitch
│   └── Toast
└── CRT (CanvasLayer 30)         # scanlines/vignette
```

- **BenchWorld** (`scenes/3d/bench_world.gd`) construye la habitación, el banco, el teléfono, el CRT, las herramientas, el cliente que espera y las luces; expone `set_case`, `set_upgrades`, `set_waiting_client`, `set_client_tension`, `play_client_arrival`, `play_client_bark`, `play_client_horror`, `focus_bench`, `focus_phone`, `focus_crt`, `focus_client_beat`, `focus_client_face`, `start_minigame`, `stop_minigame`, `minigame_finished`, `play_repair_success` y `play_delivery_feedback`.
- **RoomBuilder / PropKit / ToolBenchBuilder**: geometría y props procedurales; nada de assets externos.
- **CRTDisplay**: pantalla 3D con scanlines, estática, contenido de terminal y host del `SubViewport` interactivo. Expone `screen_mesh`, `screen_uv_from_screen`, `push_pointer` y `show_terminal_ui`.
- **ProcTextures**: texturas de 64×64 generadas con `Image`/`ImageTexture`, más el atlas facial de 128×128 de los clientes.
- **Shaders**: `ps1_material` (vertex snapping, nearest), `ps1_post` (pixelado/dithering/scanlines/viñeta), `crt_overlay`, `crt_terminal`, `rain_window`, `target_pulse`.

### Minijuegos 3D

`scenes/3d/minigames/`:

- `RepairMinigame3D`: base con `setup(difficulty, tool_bonus, modifiers)`, `start`, `get_status` y `finished(score, detail)`.
- `HeatPry3D`: calor, púa, zona verde, daño, humo y pantalla que se levanta.
- `ScrewsConnector3D`: tornillos, tornillo atascado, tapa y conector.
- `Cleaning3D`: placa, cepillo, corrosión y chip frágil.
- `SolderJoint3D`: pads, estaño, calor, componente frágil y resoldadura.

`ScrewsConnector3D` construye el módulo de la avería (batería, puerto, cámara, botón o altavoz) y cambia la etiqueta del flex. `ClientBody`/`ClientFace` construyen el cliente procedural con cara texturizada; `ClientActor` camina, deja el dispositivo, espera y se marcha. `BenchWorld` lo orquesta con las cámaras `client_beat`/`client_face`, el horror por tensión y los sustos de reparación.

Los clientes viven en una **capa de render propia** (`CLIENT_LAYER_BIT`) y tienen luces dedicadas (clave, relleno y contorno). Los focos del taller excluyen esa capa para que la cara no se queme con la lámpara del banco; una sombra de contacto procedural los ancla al suelo.

La ruta y la causa secundaria añaden `precision`, que estrecha la zona verde, reduce el radio del cepillo o exige más tornillos/tiempo. El integrador oculta la pantalla de taller, muestra la `MinigameHud`, llama a `GameSession.finish_repair(score)` al terminar y restaura el banco. El fallback 2D se conserva como red de seguridad.

## 4. UI CRT y feedback

- `UiTheme`: fósforo verde, paneles semitransparentes, tipografía monoespaciada.
- `CrtMenu`: menú real dentro del `SubViewport` del monitor: nueva partida, continuar, ayuda, campaña, Fama, contrato y próximo hito.
- `CrtDisplay`: el `SubViewport` (1280×960) se proyecta sobre el quad del monitor con shader de scanlines/curvatura. `screen_uv_from_screen` convierte un clic del mundo 3D en coordenadas del viewport; `push_pointer` reenvía el evento al `SubViewport`. La UI lógica se escala 2× para conservar tamaño y ganar nitidez.
- `Main._set_terminal_postprocess`: al enfocar el terminal sube `virtual_resolution` a 1280×720 y baja dither/scanlines; al volver al taller restaura el look PS1.
- `Main._unhandled_input`: cuando el terminal está activo, proyecta ratón/teclado al monitor y marca el evento como consumido.
- `GameScreen`: HUD superior, ticket/cola, paciencia, lecturas, tablero de hipótesis, ruta, pieza, causa secundaria y acciones.
- `DayEndScreen`: resumen del día, evento con efectos, campaña y tienda.
- `RunEndScreen`: final, nota S/A/B/C, Fama, próximo hito y celebración.
- `FeedbackLayer`: sellos “PERFECTO”, “RACHA xN”, “PROPINA +$X”, “RECLAMACIÓN”, texto flotante, flash, glitch y screen shake de UI.
- `MinigameHud`: tiempo, progreso, daño, calor y ruta/causa; no captura el ratón.
- La cámara hace transiciones al CRT al empezar el día y al banco/teléfono al reparar. La cámara del CRT se acerca al monitor para que el terminal llene la vista.

## 5. Diagnóstico y plan

- Síntomas solapados (no cargar, apagarse, fallos raros).
- `FaultModel.test_data` contiene un resumen neutro y `readings` (voltaje, continuidad, consumo, temperatura, táctil).
- `Diagnosis.clue_for` devuelve el resumen; `readings_for` las lecturas; `evidence_complete` exige visual+multímetro o sustitución.
- La sustitución es concluyente: 30 min + $18.
- Clientes exigentes: sin evidencia completa, pago al 65%, sin propina y reseña ≤2 estrellas.
- La UI muestra evidencia y un tablero de hipótesis, no la respuesta.
- Tras el diagnóstico, `RepairPlan` decide rutas y causa secundaria; `Patience` mide el desgaste del cliente.

## 6. Recompensas y campaña

- `Repair.outcome` añade `perfect` desde 85 y aplica el riesgo de la ruta/causa a la fiabilidad efectiva.
- `Rewards` calcula propina, racha, estrellas, pago, paciencia y reclamación.
- `RunState` persiste `streak`, `perfect_repairs`, `tips_earned`, `last_review`, `day_stats`, `claims`, `week`, `upgrades`, `contract_id` y el estado del plan.
- `Campaign` calcula la nota S/A/B/C, la Fama, el contrato semanal y los desbloqueos por hito.
- `GameSession` emite `celebration` y `review_ready`.
- Resumen diario y final muestran las métricas, la Fama y el próximo hito.

## 7. Guardado

- `user://run.json` y `user://meta.json`.
- Esquema **3**; el wrapper y la run aceptan versión 1 y 2 y migran con defaults.
- Escritura atómica con `.tmp` y rename.
- Guardado tras cada acción importante y al cerrar el día.
- Reanudación en cierre de día: `continue_run` emite `day_ended`.
- El guardado de la run se borra al terminar; el meta persiste con Fama, semana, contratos, mejoras y banderas.

## 8. Pruebas

- **91 pruebas** de core/contenido con gdUnit4 6.2.3.
- `smoke_run.gd`: run completa de 3 días con rutas y recompensas.
- `smoke_ui.gd`: flujo de UI con botones reales y ruta 3D.
- `smoke_crt_input.gd`: proyección de un clic del mundo 3D al `SubViewport` y arranque de run.
- `smoke_minigames.gd`: minijuegos (2D de fallback).
- `smoke_minigames_3d.gd`: los cuatro minijuegos 3D con modificadores de precisión.
- `smoke_new_faults.gd`: altavoz, cámara, botón y soldadura por la lógica de sesión.
- `smoke_horror.gd`: foto, apagón y susurro forzados.
- `test_client_looks.gd` y `test_client_presence.gd`: perfiles y tensión de clientes.
- `smoke_resume.gd`: guardado/reanudación.
- `capture_3d.gd`, `capture_screens.gd`: capturas.
- `scripts/test.ps1` ejecuta la suite.

## 9. Estructura

```
1_el_ultimo_tecnico/
├── project.godot
├── src/
│   ├── core/             # run, repair, patience, campaign, rewards, client_presence
│   ├── systems/
│   ├── entities/         # modelos + route_model + complication_model
│   └── config/           # game_data + client_looks
├── scenes/
│   ├── 3d/
│   │   ├── bench_world.gd
│   │   ├── client_actor.gd
│   │   ├── client_body.gd
│   │   ├── client_face.gd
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

- **UI de gestión no completamente diegética**: el menú es terminal 3D, pero el taller sigue en overlay. v0.5.
- **Arte 3D en pulido**: pelo y manos de los clientes, algunos accesorios y animaciones de caminar; se están ajustando con capturas.
- **Legibilidad CRT**: la cámara se acerca y el shader se suaviza; falta probar a 1080p y en portátil.
- **Rutas y riesgo**: el balance de fiabilidad efectiva puede ser duro en rutas agresivas; se ajustará con datos.
- **Android**: no probado.
- **Fuente**: sistema; empaquetar OFL antes de distribuir.

## 11. Decisiones relacionadas

- [ADR 0001 — Motor y stack](decisions/0001-motor-y-stack.md)
- [ADR 0002 — Estructura de run y guardado](decisions/0002-estructura-de-run-y-guardado.md)
- [ADR 0003 — Estética de manual de servicio](decisions/0003-estetica-y-pipeline-de-arte.md) (reemplazada)
- [ADR 0004 — Pivote a 3D PS1](decisions/0004-pivote-3d-ps1.md)
- [ADR 0005 — Diagnóstico por evidencias y recompensas](decisions/0005-diagnostico-y-recompensas.md)
- [ADR 0006 — Reparaciones por decisiones, clientes y campaña](decisions/0006-reparaciones-clientes-y-campana.md)
- [ADR 0007 — CRT SubViewport interactivo](decisions/0007-crt-terminal-interactiva.md)
- [ADR 0008 — Clientes procedurales con cara y horror por tensión](decisions/0008-clientes-caras-y-horror.md)
