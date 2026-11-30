# Changelog

Todos los cambios notables de este proyecto se documentan en este archivo.
El formato sigue [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/) y el versionado semántico ([SemVer](https://semver.org/lang/es/)).

## [Unreleased]

### Planned

- UI diegética y animaciones.
- Minijuegos 3D sobre el teléfono.
- Diagnóstico con síntomas ambiguos y pruebas con datos.
- Recompensas a corto plazo: propinas, rachas, sellos y revelaciones.

## [0.2.0] — 2026-11-30

### Added

- Pivote a 3D PS1 / terror analógico (ADR 0004).
- Habitación, banco, teléfono, CRT, herramientas, cables y luces procedurales.
- Texturas generadas de 64 px: yeso, azulejo, madera, metal, placa, CRT, pantalla, póster y plástico.
- Postproceso PS1: pixelado, cuantización, dithering, scanlines, ruido y viñeta.
- Shader de material con vertex snapping y texturas nearest.
- UI CRT con tipografía monoespaciada, paneles semi-transparentes y overlay de scanlines.
- Integración del mundo 3D con la run: el teléfono cambia según la avería.
- Documentación del pivote y de las limitaciones del MVP.

### Changed

- La cámara pasa a primera persona fija sobre el banco.
- El fondo del taller deja de ser 2D; el menú, el taller, el cierre de día y el final se superponen en CRT.
- El prototipo 2D queda en la rama `prototype/2d-manual`.

### Known issues

- El mundo es 3D, pero la UI y los minijuegos siguen siendo overlays 2D; se siente pegados y sin animaciones.
- Los síntomas identifican la avería casi al 100%; el diagnóstico no exige deducción.
- Falta feedback a corto plazo (propinas, combos, sellos, animaciones de recompensa).

## [0.1.0] — 2026-11-29

### Added

- Prototipo 2D jugable de 3 días, 8 casos, 4 averías y 3 minijuegos.
- Economía, reputación, tienda, eventos, guardado y desbloqueo meta.
- 32 pruebas de core/contenido y scripts de humo.
- Estética de manual de servicio (rama `prototype/2d-manual`).
