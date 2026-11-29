# El Último Técnico

Roguelite de reparación de equipos. Eres el último técnico independiente de un barrio que aprendió a sustituir en vez de reparar. Cada semana recibes encargos, diagnosticas averías con información incompleta, compras piezas y reparas a mano. Si no cubres el alquiler o quemas tu reputación, el taller cierra.

## Estado

**En desarrollo.** La v0.1 está en fase de diseño y documentación; todavía no hay código de juego. El alcance acordado es una rebanada jugable de **3 días (~25-30 min)** con un móvil, cuatro averías y tres minijuegos. La semana completa de 5 días y 45-60 min es el objetivo de la v0.2.

## Concepto

La tensión no es solo reparar bien: es decidir con información cara. Cada prueba consume tiempo; puedes cambiar una pieza a ciegas o invertir en diagnosticar. Cada encargo tiene presupuesto, plazo y cliente, y al final de la run hay que pagar el alquiler.

- **Bucle**: encargo → diagnóstico → presupuesto/piezas → reparación → entrega → fin de día.
- **Run**: 3 días en la v0.1; 5 días en la v0.2.
- **Fallo**: quedarte sin dinero para el alquiler o que la reputación llegue a cero.
- **Meta**: un desbloqueo persistente al terminar la run; el árbol completo llega en la v0.2.
- **Estética**: manual de servicio. Papel crema, tinta azul, diagramas explosionados, sellos y pegatinas.

## Requisitos

- **Godot 4.7.2 stable** (el proyecto se creará con esa versión).
- Windows 10/11 para desarrollo y verificación inicial.
- **Python 3.12** solo para las herramientas de lint/formato (`gdtoolkit`), en un entorno virtual local.
- Android queda para la v0.3; la v0.1 se verifica en escritorio con emulación táctil.

## Cómo ejecutar

El proyecto Godot se creará después de aprobar los ADR. Cuando exista `project.godot`:

1. Abre la carpeta del juego con Godot 4.7.2.
2. Ejecuta el proyecto con `F6`/`F5` o desde la terminal:

   ```powershell
   godot --path .
   ```

   **Nota local (Windows):** en este equipo Godot está en
   `C:\Users\manue\Downloads\Godot_v4.7.2-stable_win64.exe` y no está en el
   `PATH`; se usará esa ruta o un script local.

## Controles

- Ratón o tacto: tocar, arrastrar y mantener.
- `Esc`: pausa.
- Sin precisión de píxel: los minijuegos están pensados para dedos.

## Pruebas y calidad

- Pruebas del core con **gdUnit4 6.2.3** (pendiente de instalar en el scaffold).
- Lint y formato con **gdtoolkit 4.5.0** en `.venv` (pendiente de configurar).
- Comandos previstos:

  ```powershell
  ./scripts/test.ps1
  ./scripts/lint.ps1
  ./scripts/format.ps1
  ```

## Estructura

```
src/core/       Lógica pura, sin Nodes ni UI
src/systems/    Servicios: guardado, contenido, audio, escenas
src/entities/   Resources tipados: dispositivos, averías, piezas, clientes
src/config/     Constantes y balance
scenes/         Escenas y UI de Godot
assets/         Datos, fuentes, audio, imágenes y créditos
tests/          Pruebas de gdUnit4
scripts/        Automatización local
docs/           Arquitectura, gameplay y ADR
```

## Documentación

- [Roadmap](ROADMAP.md)
- [Arquitectura](docs/architecture.md)
- [Gameplay](docs/gameplay.md)
- [Decisiones (ADR)](docs/decisions/)
- [Créditos de assets](assets/CREDITS.md)

## Licencia

La licencia del código está pendiente de decidir. Los assets de terceros se registran con su autoría y licencia en [assets/CREDITS.md](assets/CREDITS.md). No se usan marcas reales ni recursos con derechos protegidos.
