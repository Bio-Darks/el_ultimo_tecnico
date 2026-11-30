# ADR 0004 — Pivote a 3D PS1 de terror analógico

- Estado: aceptada
- Fecha: 2026-11-29

## Contexto

El usuario aportó referencias de un juego 3D con estética PS1/PSX: low-poly, texturas sucias y pixeladas, dithering, poca luz, CRT/VHS y terror analógico. La dirección anterior (2D, manual de servicio, cozy) queda descartada como presentación principal.

El prototipo 2D funciona y se conserva en la rama `prototype/2d-manual`. El núcleo del juego, el contenido, la economía, el guardado y las pruebas se reutilizan.

## Opciones consideradas

1. **3D PS1 con cámara fija en el banco**
   - Pros: encaja con la referencia; menos movimiento y colisiones; buen control con ratón; permite concentrar el arte en el banco y el dispositivo.
   - Contras: menos exploración; la UI y los minijuegos hay que rehacerlos en 3D.

2. **3D caminable por el taller**
   - Pros: más inmersión y espacio para narrativa ambiental.
   - Contras: más escenas, colisiones, navegación y tiempo; más riesgo para una primera versión.

3. **3D decorativo + UI 2D**
   - Pros: reutiliza casi toda la UI actual; menor riesgo.
   - Contras: no cumple la referencia de primera persona; el 3D se sentiría como un fondo.

## Decisión

- **3D PS1 / terror analógico** como dirección de arte y tono.
- **Primera persona fija sobre el banco**: el jugador mira el taller, el CRT y el dispositivo, pero no camina.
- **Escritorio primero**. Android se reevalúa después de validar el look y el rendimiento.
- **Run completa de 3 días** desde esta versión, reutilizando el núcleo actual.
- **Arte procedural**: geometría low-poly, texturas generadas (64/128 px), dithering, niebla, CRT/VHS y shaders PS1. Sin assets externos en la primera versión.
- La UI pasa a un **terminal CRT** diegético/overlay; los minijuegos se rehacen en 3D.
- Se reutilizan `src/core`, `src/entities`, `src/config`, `GameSession`, `SaveService`, contenido y pruebas de lógica.
- El prototipo 2D queda congelado en `prototype/2d-manual`.

## Consecuencias

- Se reescribe la capa de presentación: escena 3D, cámara, materiales, luces, postproceso y minijuegos.
- El ADR 0003 (estética de manual de servicio) queda reemplazado por este.
- La documentación y el roadmap se actualizan a 3D.
- Riesgos: volumen de arte 3D, rendimiento, legibilidad del CRT y controles. Se mitigan con low-poly, resolución baja, escritorio primero y capturas de verificación.
- El estilo procedural puede sentirse repetitivo; se iterará con capturas y se valorará una librería CC0 o Blender en una fase posterior.
