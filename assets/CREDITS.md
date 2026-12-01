# Créditos de assets

Todo asset de terceros debe registrarse aquí antes de usarse. Sin autor, fuente y licencia no se incluye.

## Herramientas de desarrollo

| Herramienta | Autor | Fuente | Licencia | Uso |
|---|---|---|---|---|
| Godot Engine 4.7.2 | Godot Engine contributors | https://godotengine.org | MIT | Motor del juego |
| gdUnit4 6.2.3 | Mike Schulze y contributors | https://github.com/godot-gdunit-labs/gdUnit4 | MIT | Pruebas; addon de desarrollo en `addons/gdUnit4` |
| gdtoolkit 4.5.0 | Pawel Lampe | https://github.com/Scony/godot-gdscript-toolkit | MIT | Lint y formato; `.venv` local, no se distribuye |

## Arte y audio

- **Geometría**: procedural en Godot (`BoxMesh`, `PlaneMesh`, `CylinderMesh`, `SphereMesh`). No hay modelos externos.
- **Texturas**: generadas en código con `Image`/`ImageTexture` (yeso, azulejo, madera, metal, placa, CRT, pantalla, póster, alfombrilla, plástico y hormigón).
- **Shaders**: originales del proyecto (`ps1_material`, `ps1_post`, `crt_overlay`, `crt_terminal`, `rain_window`, `target_pulse`).
- **Partículas**: procedurales en `CPUParticles3D` (polvo, humo, chispas, lluvia y motas).
- **Silueta de cliente**: geometría procedural low-poly, sin modelos ni escaneos externos.
- **SFX**: tonos, ruido y golpes generados en código con `AudioStreamWAV`. No hay samples externos.
- **Fuente de UI**: `SystemFont` con Consolas / Courier New / monoespaciada del sistema. **No se distribuye**; para publicar hay que empaquetar una fuente OFL y acreditarla.

## Reglas

- Preferir **CC0**, **OFL** o licencias permisivas compatibles con uso comercial.
- Guardar una copia de la licencia o el enlace estable en este archivo.
- Registrar cualquier modificación relevante.
- No usar logos, nombres o diseños de Apple, Samsung, Sony, Nintendo u otras marcas.
- No se usan recursos con derechos protegidos.

## Estado

No hay assets externos de arte ni audio en el MVP. Las marcas y dispositivos son ficticios.
