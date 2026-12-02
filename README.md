# El Último Técnico

Roguelite de reparación de equipos en **3D PS1 / terror analógico**. Eres el último técnico independiente de un barrio que aprendió a sustituir en vez de reparar. El taller está en un edificio que se apaga, la lluvia no para y los encargos no siempre son lo que parecen.

## Estado

**v0.4.1 jugable.** Run completa de 3 días dentro de una campaña de 4 semanas:

- **Menú CRT diegético e interactivo**: el monitor 3D es el menú real. La UI vive en un `SubViewport` y el ratón se proyecta sobre la pantalla; el menú 2D ya no se usa.
- Mundo 3D procedural: taller, banco, teléfono, CRT, herramientas, cliente esperando, luces y partículas.
- **Cuatro minijuegos 3D** sobre el teléfono (calor, tornillos, limpieza y soldadura), con una capa de **precisión** ligada a la ruta elegida.
- **Diagnóstico por evidencias** y **plan de reparación**: inspección, ruta, pieza, ejecución y prueba.
- **Rutas con coste, tiempo, riesgo y fiabilidad**; causas secundarias telegrafiadas y desbloqueables con microscopio.
- **Clientes con presencia y paciencia**: El Dramático, La Influencer y El Rival, con diálogo, amenazas cómicas, calma, grabación y sabotaje.
- **Clientes procedurales con cara**: cuerpo, pelo, ropa, ojos y boca texturizados; expresiones por tensión y horror cuando la paciencia se agota, con planos cortos en la llegada y el horror.
- **Reparaciones contextuales**: cada avería muestra su módulo (batería, puerto, cámara, botón, altavoz) y la soldadura tiene minijuego propio.
- **Sustos de reparación**: la pantalla se enciende con una foto, se va la luz o aparece un susurro mientras trabajas.
- **Campaña de 4 semanas** con una sola moneda (Fama), contratos semanales, notas S/A/B/C y desbloqueos por hitos.
- **Ocho eventos** de barrio, terror analógico y comedia negra, algunos encadenados con clientes y el edificio.
- **Propinas, rachas, reseñas, sellos y animaciones de recompensa**.
- Guardado con migración del esquema 1 al 3.

La pantalla de gestión del taller sigue siendo un overlay CRT sobre el mundo 3D; el menú, en cambio, ya es la terminal 3D. El arte es procedural y está en pulido. Android no se ha probado.

El prototipo 2D anterior se conserva en la rama **`prototype/2d-manual`**.

## Concepto

Cada partida es una semana de trabajo. Recibes encargos, diagnosticas con información incompleta, planificas la reparación, compras piezas y reparas. El reloj avanza por acción; el alquiler vence al final. Si la caja queda en negativo o la reputación llega a cero, el taller cierra. Cuatro semanas forman una campaña; la fama desbloquea mejoras que cambian decisiones.

- **Bucle**: ticket → lecturas → hipótesis → inspección → ruta → pieza → reparación 3D → entrega/reseña → noche.
- **Run**: 3 días, 2-3 encargos por día, 15 casos posibles y 8 averías.
- **Campaña**: 4 semanas, 12 días, 3-5 horas; contratos y desbloqueos por hitos.
- **Fallo**: caja negativa al cerrar, reputación a 0 o alquiler impagado.
- **Estética**: PS1/PSX, texturas generadas de 64 px, dithering, niebla, CRT/VHS, taller low-poly.

## Diagnóstico

Los síntomas se solapan: “no carga” puede ser batería, puerto u oxidación; “se apaga” puede ser batería, puerto o placa. Las pruebas devuelven **datos** (voltajes, continuidad, consumo, temperatura, respuesta táctil) y el jugador decide.

- **Inspección visual**: 10 min.
- **Multímetro**: 25 min (10 con la herramienta).
- **Sustitución**: 30 min + $18; aísla el módulo y da evidencia completa.
- **Evidencia completa**: visual + multímetro, o sustitución.
- **Cliente exigente**: si entregas sin evidencia completa, hay reclamación: pago al 65%, sin propina y reseña mala.
- Fallar una hipótesis cuesta 20 min y 3 de reputación.

## Plan de reparación

Después del diagnóstico, el jugador decide **cómo** reparar:

- **Inspeccionar** la causa secundaria: 10 min; el microscopio la revela antes.
- **Elegir ruta**: cada avería ofrece tres rutas con coste, tiempo, riesgo y precisión distintos. Ejemplos: calor/púa, disolvente o estación de calor; limpiar, resoldar o sustituir el puerto; limpieza superficial o profunda.
- **Elegir pieza**: original, compatible o usada; la fiabilidad se combina con el riesgo de la ruta.
- **Reparar**: el minijuego 3D recibe una precisión extra; las tolerancias se estrechan y el tiempo límite baja.
- **Causa secundaria**: una complicación telegrafiada (18-30% habitual) añade tiempo, dificultad y riesgo. Se puede inspeccionar antes o descubrir durante la reparación.

## Recompensas

- **Reparación perfecta** (≥85): propina base de $8.
- **Racha**: +$2 por entrega previa, hasta +$10.
- **Reseña** de 1 a 5 estrellas según perfección, puntualidad, calidad, fiabilidad, reputación, paciencia y reclamación.
- La racha se rompe al fallar, abandonar, reclamar o cerrar el día con un encargo abierto.
- Sellos “PERFECTO”, “RACHA xN”, “PROPINA +$X” y “RECLAMACIÓN”, texto flotante, flashes, glitch y contador de caja animado.
- Resumen diario con caja, propinas, perfectas, racha y mejor reparación.
- **Fama** al cerrar la semana: nota S/A/B/C, contrato y próximo hito visible.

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
- **Menú CRT**: apunta al monitor y pulsa sus botones. El terminal captura el ratón mediante proyección 3D.
- Cámara fija en el banco; las transiciones de cámara las controla el juego.
- En los minijuegos 3D: mantener y arrastrar sobre el teléfono.
- La HUD muestra tiempo, progreso, daño, calor y la ruta elegida.
- El guardado es automático tras cada acción importante.

## Pruebas y calidad

```powershell
./scripts/setup-tools.ps1   # una vez
./scripts/format.ps1
./scripts/lint.ps1
./scripts/test.ps1
```

- **91 pruebas** de core/contenido con gdUnit4 6.2.3 en headless.
- Scripts de humo en `scripts/`: run completa, minijuegos, UI, **clic real en el CRT**, reanudación y capturas.
- El flujo de UI se prueba pulsando botones reales, eligiendo ruta y ejecutando la ruta 3D de reparación.
- `smoke_crt_input.gd` proyecta un clic del mundo 3D al `SubViewport` del monitor.

## Estructura

```
src/core/       Lógica pura: run, economía, diagnóstico, reparación, paciencia, campaña y ClientPresence
src/entities/   Modelos de contenido, rutas, complicaciones y ContentDB
src/config/     Datos de contenido, balance y perfiles de ClientLooks
src/systems/    GameSession, guardado y SFX
scenes/3d/      Mundo procedural, texturas, shaders, minijuegos 3D y ClientActor/Body/Face
scenes/screens/ Terminal CRT, taller, cierre de día y final
scenes/main.gd  Escena 3D + capas de UI, feedback, postproceso e input del CRT
tests/          gdUnit4
scripts/        Ejecución, lint, formato, pruebas y capturas
docs/           Arquitectura, gameplay y ADR
```

## Limitaciones conocidas

- La **pantalla de gestión** del taller sigue siendo un overlay CRT sobre el mundo 3D; el menú ya es la terminal 3D. Llevar toda la gestión al monitor es el siguiente paso natural.
- El arte 3D es procedural y todavía tiene aristas: modelos y animaciones se siguen puliendo.
- Los clientes ya tienen cuerpo articulado, cara texturizada y expresiones por tensión; el pelo, las manos y algunos accesorios siguen siendo low-poly y se pulirán con capturas.
- Android no verificado.
- La UI usa una fuente del sistema; para distribuir hay que empaquetar una OFL.
- La semana larga de 5 días y el final del edificio quedan para v0.5.

## Documentación

- [Roadmap](ROADMAP.md)
- [Arquitectura](docs/architecture.md)
- [Gameplay](docs/gameplay.md)
- [Decisiones (ADR)](docs/decisions/)
- [Créditos](assets/CREDITS.md)

## Licencia

La licencia del código está pendiente de decidir. No hay assets externos de arte ni audio: geometría, texturas y SFX son procedurales. La UI usa una fuente del sistema (`Consolas`/`Courier New`); para distribuir habrá que empaquetar una fuente OFL. Godot, gdUnit4 y gdtoolkit conservan sus licencias; se registran en [assets/CREDITS.md](assets/CREDITS.md).
