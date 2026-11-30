# Changelog

Todos los cambios notables de este proyecto se documentan en este archivo.
El formato sigue [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/) y el versionado semántico ([SemVer](https://semver.org/lang/es/)).

## [Unreleased]

### Planned

- Terminal CRT interactiva dentro del mundo 3D.
- Causas secundarias ocultas.
- Fuente OFL empaquetada.
- Android.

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
