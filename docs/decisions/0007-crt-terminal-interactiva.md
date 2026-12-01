# ADR 0007 — CRT SubViewport interactivo

- Estado: aceptada
- Fecha: 2026-11-30

## Contexto

El usuario quiere que el monitor CRT sea el menú y la interfaz principal, no un decorado que aparece y desaparece. La v0.3 renderiza la UI en un overlay 2D sobre el mundo 3D. El agente de diseño recomendó empezar por un overlay alineado (B) y dejar el SubViewport real (A) para más adelante; el usuario eligió A ahora.

## Opciones

1. **A. SubViewport interactivo**: la UI vive en un `SubViewport` y se proyecta sobre la pantalla del monitor; input mapeado a la textura. Máxima inmersión; más riesgo de legibilidad, input y rendimiento.
2. **B. Foco de cámara + overlay alineado**: la cámara enfoca el monitor y un overlay 2D se dibuja sobre la pantalla. Menos riesgo, pero la UI sigue fuera del mundo.
3. **C. Overlay actual**: no cumple la petición.

## Decisión

- Implementar **A** en la v0.4.
- `SubViewport` de **640x480** con el tema CRT, legible al acercar la cámara al monitor.
- La textura se aplica a la pantalla 3D del CRT mediante `screen_material`.
- La cámara arranca enfocada en el monitor; el menú 2D desaparece.
- Input: cuando el terminal está enfocado, una capa transparente proyecta el ratón a la textura del SubViewport; si el raycast/mapeo falla, se conserva el fallback B.
- El HUD de los minijuegos 3D y el feedback de pantalla siguen fuera del CRT para no perder legibilidad.
- El monitor permanece en escena; el jugador puede enfocar el CRT para gestionar y el teléfono para reparar.
- La pantalla del CRT se adapta a 16:9 o se letterboxea para evitar deformar la UI.

## Consecuencias

- Se reescribe la capa de presentación (`Main`, pantallas, input, cámara).
- Riesgos: texto pequeño, mapeo de coordenadas, foco, rendimiento y legibilidad. Mitigación: 1280x720, cámara perpendicular al monitor, capa de input, fallback B.
- El menú y el terminal ganan identidad; el juego se siente más diegético.
- La v0.4 debe mantener la partida jugable aunque el SubViewport falle; la v0.5 puede pulir la terminal real.

## Implementación v0.4

- `terminal_viewport` sube a 640×480 y aloja `CrtMenu`.
- `CrtDisplay.screen_uv_from_screen` proyecta el rayo de cámara sobre el plano de `screen_mesh` y devuelve coordenadas del viewport.
- `push_pointer`/`push_key` reenvían eventos al `SubViewport`; `Main._unhandled_input` consume el evento original.
- La cámara del CRT se coloca a ~0,17 m del monitor, perpendicular al plano, para que el terminal llene la vista.
- El menú 2D queda como fallback si el monitor no existe.
- `smoke_crt_input.gd` verifica el clic mundo 3D → SubViewport → botón → run.
- La pantalla de gestión del taller sigue en overlay; llevarla al CRT es la deuda de v0.5.
