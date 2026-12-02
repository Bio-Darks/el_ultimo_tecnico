# Changelog

Todos los cambios notables de este proyecto se documentan en este archivo.
El formato sigue [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/) y el versionado semántico ([SemVer](https://semver.org/lang/es/)).

## [Unreleased]

### Planned

- Gestión completa del taller dentro del CRT.
- Semana larga de 5 días.
- +4 averías y +4 clientes.
- Arcos del edificio y final de campaña.
- Fuente OFL empaquetada.
- Android.

## [0.4.1] — 2026-12-01

### Added

- Clientes procedurales con `ClientBody`, `ClientFace`, `ClientLooks` y `ClientPresence`: cuerpo, ropa, pelo, ojos, boca y expresiones.
- Atlas facial de 128 px y variantes de horror por tensión; el Rival es el más propenso.
- Planos cortos de cámara en la llegada y en los momentos de horror.
- Reparaciones contextuales: el minijuego de tornillos muestra batería, puerto, cámara, botón o altavoz según la avería.
- Cuatro averías nuevas: altavoz, cámara, botón de encendido y soldadura fría.
- Cuatro casos nuevos y cuatro familias de piezas.
- Minijuego 3D de soldadura (`solder_joint`) con calor, estaño, pad y componente frágil.
- Sustos durante la reparación: foto en la pantalla, apagón del local y susurro.
- Sonido de susurro procedural y foto fantasma generada por código.
- Destornillador animado que baja, gira 270° y vuelve.
- Coste de tiempo y paciencia visible en pruebas, rutas y reparación.
- `smoke_horror.gd`, `smoke_new_faults.gd` y escenarios contextuales en `smoke_minigames_3d.gd`.
- 14 pruebas nuevas de clientes; total 91.

### Changed

- El `SubViewport` del CRT sube a 1280×960 con UI escalada 2×; el postproceso baja dither/scanlines al enfocar el terminal.
- La cámara del CRT se ajusta para que el menú se lea sin perder la estética de monitor.
- El cliente mira hacia la cámara, camina con orientación correcta y expresa tensión/horror.
- La iluminación del cliente vive en una capa propia; los focos del taller ya no le queman la cara.
- El HUD de reparación muestra el objetivo concreto de cada avería.

### Fixed

- El cliente caminaba girado unos 98° porque el yaw se fijaba en radianes; ahora se calcula desde la dirección real de marcha y gira al llegar y al salir.
- El atlas facial ya no se descarta por el winding del quad y la boca se cierra sobre la cavidad.

## [0.4.0] — 2026-11-30

### Added

- Menú CRT interactivo en el `SubViewport` del monitor, con proyección del ratón 3D → UV y botones reales.
- CRT a 1280×960 con UI escalada 2× y postproceso adaptativo al enfocar el terminal: texto nítido sin perder scanlines.
- `CrtMenu`: campaña, fama, contrato, próximo hito, ayuda y confirmación dentro del terminal.
- Cliente low-poly que cruza el mostrador, deja el dispositivo y espera; secuencia de llegada con la UI oculta.
- Cuatro averías nuevas: altavoz, cámara, botón de encendido y soldadura fría.
- Cuatro casos nuevos y cuatro familias de piezas.
- Minijuego 3D de soldadura (`solder_joint`) con calor, estaño, pad y componente frágil.
- Destornillador animado que baja, gira 270° y vuelve; chispas y sonido por tornillo.
- Coste de tiempo y paciencia visible en pruebas, rutas y reparación.
- Plan de reparación con inspección, tres rutas por avería, coste/tiempo/riesgo/precisión y pieza.
- Causas secundarias telegrafiadas (`ComplicationModel`) y microscopio que las revela.
- Capa de precisión en los tres minijuegos 3D; las rutas estrechan tolerancias y tiempo.
- Clientes `dramatico`, `influencer` y `rival` con paciencia, calma, grabación y sabotaje.
- Paciencia por acción, barks, aviso de paciencia baja y abandono si se agota.
- Campaña de 4 semanas (`Campaign`), Fama, notas S/A/B/C, contratos semanales y desbloqueos por hitos.
- Tres mejoras nuevas: microscopio, estación de soldadura y agenda.
- Agenda: previsualización de la cola siguiente y un rechazo por día.
- Cinco eventos nuevos: gotera, Doña Carmen, rival enfrente, ticket sin cliente y contrato del edificio.
- Efectos de evento: fama, modificador de alquiler, casos extra, banderas y descuentos.
- Silueta de cliente esperando, luz de puerta, “TOC TOC”, partículas de lluvia y motas de lámpara.
- Iluminación y postproceso ajustados; CRT más legible.
- 29 pruebas nuevas; total 77.
- `smoke_crt_input.gd`: clic real proyectado del mundo 3D al monitor.

### Changed

- La reparación perfecta baja de 90 a 85.
- El tablero de hipótesis ya no muestra “Buscaría: …”.
- El alquiler escala por semana de campaña (120/135/150/165 + modificadores).
- El guardado sube al esquema 3 con semana, mejoras, contrato, fama, reclamaciones, rechazos y estado del plan.
- El menú 2D queda solo como fallback técnico; el menú normal es el CRT.
- La cámara del CRT se acerca al monitor para que la terminal sea legible.
- El HUD de minijuego muestra ruta y causa secundaria.
- La caja, la reputación y la paciencia condicionan propinas y reseñas.

### Fixed

- El evento con `client_flag` ya no falla cuando la opción no define banderas.
- Los botones del CRT reciben clic, hover y foco a través del `SubViewport`.
- La reanudación conserva el nuevo estado del plan y de la campaña.
- El arranque de una nueva campaña tras completar las 4 semanas vuelve a la semana 1.

## [0.3.0] — 2026-11-30

### Added

- Diagnóstico por evidencias: síntomas solapados y lecturas crudas de las pruebas.
- `FaultModel.test_data` con voltajes, continuidad, consumo, temperatura y respuesta táctil.
- Tablero de hipótesis con “Buscaría: …” y confirmación explícita.
- Clientes exigentes y reclamación por evidencia incompleta: pago al 65%, sin propina y reseña mala.
- Sistema de recompensas `Rewards`: propinas, rachas, estrellas, reseñas y frases de cliente.
- Campos persistentes `streak`, `perfect_repairs`, `tips_earned`, `last_review` y `day_stats`.
- Migración de guardado del esquema 1 al 2.
- Sellos “PERFECTO”, “RACHA xN”, “PROPINA +$X” y “RECLAMACIÓN”.
- Capa de feedback CRT con texto flotante, flashes, glitch, screen shake de UI y contador de caja animado.
- Resumen diario con propinas, perfectas, racha y mejor reparación.
- Celebración de desbloqueo en el final de run.
- Tres minijuegos 3D sobre el teléfono: calor/despegue, tornillos/conector y limpieza.
- HUD de minijuego 3D con tiempo, progreso, daño y calor.
- Transiciones de cámara entre banco, teléfono y CRT.
- Nuevos sonidos: caja registradora, sello, combo, glitch y perfecto.
- 16 pruebas nuevas; total 48.
- Smoke de UI sobre la ruta 3D real.

### Changed

- La sustitución pasa a 30 min + $18 y es concluyente.
- La inspección visual baja a 10 min; el multímetro a 25 min (10 con herramienta).
- La UI del taller muestra tarjetas de lecturas y evidencia, no pistas-respuesta.
- El camino normal de reparación usa `BenchWorld.start_minigame`; el overlay 2D queda como fallback.
- El guardado se guarda tras cada acción y migra partidas antiguas.

### Fixed

- La reanudación en cierre de día sigue funcionando con el nuevo esquema.
- El flujo de caja/reputación de reclamaciones y propinas queda cubierto por pruebas.

## [0.2.0] — 2026-11-30

### Added

- Pivote a 3D PS1 / terror analógico (ADR 0004).
- Habitación, banco, teléfono, CRT, herramientas, cables y luces procedurales.
- Texturas generadas de 64 px.
- Postproceso PS1: pixelado, cuantización, dithering, scanlines, ruido y viñeta.
- Shader de material con vertex snapping y texturas nearest.
- UI CRT y overlay de scanlines.
- Integración del mundo 3D con la run.

### Known issues

- UI y minijuegos 2D sobre el mundo 3D.
- Síntomas demasiado obvios.
- Falta de feedback a corto plazo.

## [0.1.0] — 2026-11-29

### Added

- Prototipo 2D jugable de 3 días, 8 casos, 4 averías y 3 minijuegos.
- Economía, reputación, tienda, eventos, guardado y desbloqueo meta.
- 32 pruebas de core/contenido y scripts de humo.
- Estética de manual de servicio (rama `prototype/2d-manual`).
