# ADR 0001 — Motor y stack

- Estado: propuesta
- Fecha: 2026-11-29

## Contexto

El Último Técnico es un roguelite 2D de reparación de equipos, con interfaz densa, minijuegos táctiles y contenido basado en datos. El objetivo inicial es móvil (Android), con verificación en escritorio durante la v0.1. El proyecto es independiente, de un solo desarrollador, y exige pruebas automatizadas de la lógica y documentación mantenible.

La decisión de motor ya fue tomada por el usuario: **Godot 4**. Este ADR concreta la versión, el lenguaje, el renderer, las herramientas de calidad y la estrategia de plataforma.

## Opciones consideradas

1. **Godot 4.7.2 + GDScript**
   - Pros: motor 2D maduro, export a Android, UI con `Control`, escenas y editor visual, GDScript sin dependencia .NET, comunidad y documentación amplias, tests headless con gdUnit4.
   - Contras: dependencia del motor; la UI densa requiere trabajo; el ecosistema de tests es menos maduro que en web; la exportación Android añade SDK/JDK y verificación específica.

2. **TypeScript + Vite + Canvas 2D + DOM/CSS**
   - Pros: excelente para UI, tests con Vitest, despliegue web inmediato, dependencias mínimas.
   - Contras: input, escenas, audio y animación a mano; el "juice" cuesta más; menos adecuado para el objetivo móvil nativo.

3. **Python + pygame**
   - Pros: prototipado rápido y sencillo.
   - Contras: UI compleja y distribución móvil/web limitadas; no recomendado para este concepto.

## Decisión

- **Godot 4.7.2 stable** con **GDScript**.
- **GL Compatibility** como renderer: 2D, amplia compatibilidad móvil y menor consumo.
- Resolución base **1280x720 horizontal**, `canvas_items` + `expand`, con safe areas para móvil.
- **gdUnit4 6.2.3** para pruebas headless (addon de desarrollo, no se exporta).
- **gdtoolkit 4.5.0** para lint/formato, en un `.venv` local con Python 3.12.
- Estructura: `src/core`, `src/systems`, `src/entities`, `src/config`, más `scenes/`, `assets/`, `tests/` y `scripts/`. La carpeta `scenes/` es la única adición relevante a la estructura de `AGENTS.md`, para seguir la convención de Godot.
- **Verificación v0.1 en escritorio** con emulación táctil. La exportación y prueba Android se posponen a la v0.3.
- Sin C# ni .NET en la v0.1.

## Consecuencias

- El proyecto depende de Godot 4.7.2 y de sus plantillas de exportación; se fija la versión en README y ADR.
- Los addons se versionan fijados y se excluyen de la exportación cuando corresponda.
- La lógica debe mantenerse en `src/core` sin `Node`, `Input`, `OS` ni escenas para que las pruebas sean rápidas y deterministas.
- La UI táctil se diseña desde el inicio, aunque se verifique en escritorio.
- Android queda como riesgo abierto: no se afirmará que funciona hasta probarlo en un dispositivo o emulador.
- gdtoolkit requiere Python; se instala en `.venv` y no forma parte del juego exportado.
- La licencia del código queda pendiente; los assets de terceros se registran en `assets/CREDITS.md`.
