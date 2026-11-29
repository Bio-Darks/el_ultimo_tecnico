# Arquitectura — El Último Técnico

## 1. Visión general

Juego 2D de interfaz densa, orientado a móvil y construido con Godot 4.7.2. La lógica del juego está separada de la presentación para poder probarla sin abrir una ventana y para permitir cambios de UI sin tocar las reglas.

Principios:

- `src/core/` no depende de `Node`, `SceneTree`, `Input` ni `OS`.
- El contenido (dispositivos, averías, piezas, clientes, casos) son datos tipados, no código disperso.
- La UI observa el estado y emite intenciones; no muta el estado directamente.
- Una sola fuente de verdad para la run activa.
- RNG con semilla y reloj inyectables para pruebas reproducibles.

## 2. Capas

| Capa | Responsabilidad | Depende de |
|---|---|---|
| `src/core` | Reglas puras: run, tiempo, economía, reputación, diagnóstico, reparación | `src/entities` (datos), utilidades puras |
| `src/entities` | Resources tipados que describen contenido | Godot `Resource` |
| `src/systems` | Servicios de aplicación: contenido, guardado, audio, escenas, sesión | core, entities, Godot |
| `scenes` | Pantallas, componentes de UI y minijuegos | systems, core, entities |
| `src/config` | Constantes, balance y claves | — |
| `tests` | Pruebas unitarias y de integración | core, entities, systems |

### `src/core`

Clases `RefCounted` con estado explícito y APIs pequeñas. Ejemplos previstos:

- `RunState`: días, caja, reputación, casos activos, inventario y flags.
- `DayClock`: hora de apertura/cierre y coste en minutos de cada acción.
- `DiagnosisSystem`: síntomas, pruebas disponibles, hipótesis y pistas.
- `EconomySystem`: precios, coste de piezas, gastos y alquiler.
- `ReputationSystem`: cambios, umbrales y consecuencias.
- `RepairSystem`: verbos disponibles, dificultad y resultados.
- `CasePool` / `CaseGenerator`: selección ponderada y variantes con RNG sembrado.

Reglas:

- Nada de `get_node()`, `Input`, `OS`, `Time` ni acceso a escenas.
- El RNG y el reloj se pasan como dependencias.
- Los métodos devuelven resultados o emiten señales; no abren diálogos ni cambian escenas.

### `src/entities`

Resources con `@export` y validación:

- `DeviceDef`: marca ficticia, modelo, capas, componentes, puertos y dificultad base.
- `FaultDef`: nombre, síntomas, pruebas reveladoras, piezas relacionadas y minijuego.
- `PartDef`: tipo, calidad, coste, fiabilidad y compatibilidad.
- `ClientDef`: nombre, retrato/silueta, paciencia, presupuesto y tono.
- `CaseDef`: combinación curada de cliente + dispositivo + avería + variante.
- `ToolDef`: mejora, efecto y coste.
- `EventDef`: disparador, opciones y consecuencias.

Los `.tres` viven en `assets/data/` y se validan con pruebas (IDs únicos, referencias existentes, rangos válidos).

### `src/systems`

- `ContentRepository`: carga y valida los `.tres`; no conoce la UI.
- `GameSession`: autoload con la run activa y la API de intenciones. Encapsula el estado; la UI no accede a campos internos.
- `SaveService`: serializa a JSON versionado en `user://`, con escritura atómica.
- `AudioService`: SFX y ambientes; respeta el volumen y el silencio.
- `SceneRouter`: transiciones y carga de pantallas.

### `scenes`

- `main.tscn`: punto de entrada y router.
- `screens/`: menú, selección de encargos, día, taller, entrega, fin de run.
- `components/`: ticket, reloj, caja, reputación, ficha de dispositivo.
- `minigames/`: calor/despegue, tornillos/conector y limpieza.
- `theme/`: Theme, colores, tipografía y estilos de papel/tinta.

La UI usa `Control` y contenedores; el dibujo técnico de los dispositivos se hace con un `SchematicView` que interpreta `DeviceDef` y pinta capas, componentes y anotaciones con `_draw()`.

## 3. Flujo de datos

1. `ContentRepository` carga los recursos de `assets/data/`.
2. `GameSession` crea una `RunState` nueva con una semilla y un reloj.
3. El día genera una cola de casos a partir de `CaseDef` y del estado de la run.
4. El jugador elige un encargo; la UI envía intenciones a `GameSession`.
5. `DiagnosisSystem` revela pistas; `EconomySystem` cobra pruebas y piezas; `DayClock` avanza.
6. `RepairSystem` resuelve el minijuego y devuelve un resultado (éxito, daño, retrabajo).
7. La entrega actualiza caja y reputación; el día termina cuando se cierra el taller.
8. `SaveService` guarda tras cada acción importante.
9. Al terminar la run, se aplica el desbloqueo persistente y se vuelve al menú.

## 4. Bucle de escenas

```
Boot
 └─ MainMenu
     ├─ Nueva run → DayLoop
     │   ├─ Mañana: cola de encargos
     │   ├─ Encargo: diagnóstico → presupuesto → reparación → entrega
     │   ├─ Tarde: más encargos o cierre
     │   └─ Noche: gastos, evento, guardado
     └─ Fin de run → resumen → desbloqueo → MainMenu
```

La pausa y el cambio de app guardan el estado. Al volver, se reanuda en la última acción completada.

## 5. Estructura de carpetas

```
1_el_ultimo_tecnico/
├── project.godot          # Se crea en el scaffold
├── src/
│   ├── core/
│   ├── systems/
│   ├── entities/
│   └── config/
├── scenes/
│   ├── screens/
│   ├── components/
│   ├── minigames/
│   └── theme/
├── assets/
│   ├── data/
│   ├── fonts/
│   ├── audio/
│   └── images/
├── tests/
├── scripts/
└── docs/
```

## 6. Guardado

- Formato JSON en `user://save.json`, con `schema_version`.
- Datos: versión, semilla, día/hora, caja, reputación, casos activos, inventario, mejoras, banderas de eventos y desbloqueos.
- Escritura atómica: escribir `save.tmp`, validar y renombrar.
- Migraciones explícitas por versión; si el guardado no se puede migrar, se conserva y se avisa, no se borra.
- El guardado de la run es independiente del progreso persistente.

## 7. Pruebas

- **Unitarias** (`tests/core/`): reloj, economía, reputación, diagnóstico, selección de casos y serialización del guardado.
- **Contenido** (`tests/content/`): IDs únicos, referencias válidas, rangos y combinaciones imposibles.
- **Integración** (`tests/integration/`): una run de 3 días simulada sin UI, con semilla fija.
- **Humo** (`tests/smoke/`): carga de la escena principal y transiciones básicas.

Comando previsto (gdUnit4):

```powershell
& "C:\Users\manue\Downloads\Godot_v4.7.2-stable_win64_console.exe" --headless --path . -s addons/gdUnit4/bin/GdUnitCmdTool.gd -- --add tests
```

La ruta exacta se ajustará al instalar el addon. La UI y el tacto se prueban a mano; Android queda pendiente de la v0.3.

## 8. Riesgos y deuda

- **Android sin verificar**: la v0.1 se prueba en escritorio con emulación táctil. No se afirmará que funciona en móvil hasta probarlo.
- **UI densa en Godot**: se mitiga con un Theme centralizado y componentes reutilizables.
- **Volumen de contenido**: se mitiga con datos tipados, verbos compartidos y casos escritos a mano en la v0.1.
- **Repetición de minijuegos**: las herramientas de mayor calidad podrán saltar pasos triviales; el diseño se revisará con pruebas.
- **Guardado en móvil**: se implementa desde la v0.1, aunque la verificación móvil llegue después.

## 9. Decisiones relacionadas

- [ADR 0001 — Motor y stack](decisions/0001-motor-y-stack.md)
- [ADR 0002 — Estructura de run y guardado](decisions/0002-estructura-de-run-y-guardado.md)
- [ADR 0003 — Estética y pipeline de arte](decisions/0003-estetica-y-pipeline-de-arte.md)
