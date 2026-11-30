# Arquitectura — El Último Técnico

## 1. Visión general

Juego 3D con cámara fija en primera persona, estética PS1 y estética de terminal CRT. Godot 4.7.2, GDScript y renderer GL Compatibility. La lógica del juego está separada de la presentación: `src/core` se prueba sin abrir una ventana y el mundo 3D consume el estado de la run.

La versión actual es un **MVP 3D**: el mundo, el banco, el teléfono y el CRT son 3D procedurales; la UI y los minijuegos siguen siendo overlays 2D. Es una deuda consciente que se ataca en la v0.3.

## 2. Capas

| Capa | Responsabilidad | Depende de |
|---|---|---|
| `src/core` | Reglas puras: run, tiempo, economía, reputación, diagnóstico, reparación | `src/entities`, utilidades |
| `src/entities` | Modelos de contenido y `ContentDB` | `RefCounted` |
| `src/systems` | `GameSession`, `SaveService`, `Sfx` (autoloads) | core, entities, Godot |
| `scenes/3d` | Mundo procedural, texturas, shaders y cámara | Godot 3D |
| `scenes/screens` | Menú, taller, cierre de día y final (CRT) | systems, core, entities |
| `scenes/main.gd` | Escena 3D + capas de postproceso y UI | 3D + screens |
| `tests` | gdUnit4 y validación de contenido | core, entities |
| `src/config` | Datos de contenido y balance | — |

### Núcleo reutilizado

- `RunState`: días, reloj, caja, reputación, cola, caso activo, guardado.
- `Economy`: coste de piezas, ingresos, alquiler, gastos, quiebra.
- `Diagnosis`: pruebas, pistas y confianza.
- `Repair`: dificultad, bonificaciones de herramientas, resultado y fiabilidad de piezas.
- `CaseSelector`: reparto determinista de casos.
- `ContentDB`: construye los modelos de dispositivo, averías, piezas, clientes, casos, herramientas y eventos desde `GameData`.
- `GameSession`: orquesta la run, guarda y emite señales a la UI.
- `SaveService`: JSON versionado en `user://` con escritura atómica.

## 3. Escena 3D

`scenes/main.tscn` es un `Node3D` con `scenes/main.gd`:

```
Main (Node3D)
├── BenchWorld (Node3D)          # habitación, banco, CRT, teléfono, herramientas, luces
├── Camera3D                     # fija sobre el banco
├── PostFX (CanvasLayer 10)      # ps1_post.gdshader
└── UI (CanvasLayer 20)
    ├── ScreenHost               # menú / taller / cierre / final
    ├── ModalHost                # minijuegos 2D actuales (deuda)
    └── Toast
└── CRT (CanvasLayer 30)         # scanlines/vignette sobre la UI
```

- **BenchWorld** (`scenes/3d/bench_world.gd`) construye geometría con `BoxMesh`, `PlaneMesh` y `CylinderMesh`; materiales procedurales; luces fluorescentes, lámpara de trabajo, CRT y luz roja de puerta; parpadeo.
- **ProcTextures** (`scenes/3d/proc_textures.gd`) genera texturas de 64×64 con `Image` y `ImageTexture`: yeso, azulejo, madera, metal, placa, CRT, pantalla, póster, alfombrilla, plástico y hormigón.
- **Shaders**:
  - `ps1_material.gdshader`: vertex snapping, textura nearest, emisión.
  - `ps1_post.gdshader`: pixelado a 640×360, cuantización de color, dithering, scanlines, ruido, aberración y viñeta.
  - `crt_overlay.gdshader`: scanlines y ruido sobre la UI.
- **Teléfono**: dos modelos intercambiables, pantalla y trasera, con objetivos rojos para la avería. La trasera incluye tapa, tornillos, batería, placa, puerto y cámara.
- **Cámara**: fija en `(0, 1.3, 0.3)` mirando al banco. No hay movimiento libre; el ratón interactúa con la UI.

## 4. UI CRT

La UI actual reutiliza los `Control` de la versión 2D, con un `UiTheme` oscuro de fósforo verde y tipografía monoespaciada. Los paneles están semitransparentes para dejar ver el mundo 3D; el centro del taller queda transparente para mostrar el teléfono.

- Menú: terminal sobre el taller atenuado.
- Taller: HUD superior, cola/ticket a la izquierda, acciones a la derecha, pistas abajo y el teléfono 3D en el centro.
- Cierre de día y final: terminal centrada sobre el taller atenuado.
- La UI no es todavía diegética: flota sobre el mundo. La v0.3 la llevará al monitor CRT o a un soporte físico.

## 5. Minijuegos actuales

Los tres minijuegos (`HeatPryMinigame`, `ScrewsConnectorMinigame`, `CleaningMinigame`) son overlays 2D dentro de un panel CRT. Su lógica y su feedback están probados, pero no están integrados en el teléfono 3D. Es la deuda principal de presentación del MVP.

## 6. Flujo de datos

1. `ContentDB` carga el contenido de `GameData`.
2. `GameSession.new_run` crea `RunState`, baraja el mazo y reparte la cola.
3. La UI CRT muestra tickets, pruebas, piezas y acciones.
4. `GameSession` aplica las acciones, avanza el reloj, actualiza economía/reputación y guarda.
5. `Main` sincroniza el teléfono 3D con `BenchWorld.set_case(case, fault)`.
6. Al terminar el día, se resuelve un evento y la tienda; al final de la run se paga el alquiler y se aplica el desbloqueo.

## 7. Guardado

- `user://run.json` y `user://meta.json`.
- JSON con `schema_version`; escritura atómica con `.tmp` y rename.
- Guardado tras cada acción importante y al cerrar el día.
- Reanudación en cierre de día: `GameSession.continue_run` emite `day_ended` si el guardado está en esa fase.
- El guardado de la run se borra al terminar; el meta persiste.

## 8. Pruebas

- **Core/contenido**: 32 pruebas con gdUnit4 6.2.3.
- **Humo de run**: `scripts/smoke_run.gd` simula 3 días completos y comprueba victoria/derrota y borrado del guardado.
- **Humo de UI**: `scripts/smoke_ui.gd` pulsa botones reales: menú, encargo, prueba, diagnóstico, pieza, reparación, entrega, cierre, evento y día 2.
- **Humo de minijuegos**: `scripts/smoke_minigames.gd` ejercita los tres minijuegos 2D.
- **Reanudación**: `scripts/smoke_resume.gd` guarda y reanuda en el cierre de día.
- **Capturas**: `scripts/capture_3d.gd` y `scripts/capture_screens.gd`.

```powershell
./scripts/test.ps1
```

## 9. Estructura de carpetas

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
│   │   ├── proc_textures.gd
│   │   └── shaders/
│   ├── screens/
│   ├── minigames/        # overlays 2D actuales (deuda v0.3)
│   ├── components/
│   └── main.gd
├── assets/
├── tests/
├── scripts/
└── docs/
```

## 10. Riesgos y deuda

- **Mezcla 3D/2D**: la UI y los minijuegos flotan sobre el mundo; se siente pegada. Prioridad v0.3.
- **Diagnóstico obvio**: los síntomas resuelven el caso. Prioridad v0.3.
- **Falta de dopamina**: sin recompensas a corto plazo. Prioridad v0.3.
- **Android**: no probado; el renderer y el estilo están pensados para ser ligeros, pero falta verificación real.
- **Fuente**: se usa una fuente del sistema; para distribuir hay que empaquetar una OFL.
- **Legibilidad CRT**: el postproceso y el verde fósforo pueden dificultar la lectura; se ajustará con pruebas.

## 11. Decisiones relacionadas

- [ADR 0001 — Motor y stack](decisions/0001-motor-y-stack.md)
- [ADR 0002 — Estructura de run y guardado](decisions/0002-estructura-de-run-y-guardado.md)
- [ADR 0003 — Estética de manual de servicio](decisions/0003-estetica-y-pipeline-de-arte.md) (reemplazada)
- [ADR 0004 — Pivote a 3D PS1](decisions/0004-pivote-3d-ps1.md)
