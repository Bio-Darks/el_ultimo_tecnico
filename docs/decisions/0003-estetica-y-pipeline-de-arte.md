# ADR 0003 — Estética y pipeline de arte

- Estado: reemplazada por 0004
- Fecha: 2026-11-29

## Contexto

El juego es de interfaz densa y contenido amplio: móviles, portátiles, consolas y mandos. Producir arte detallado para cada dispositivo y avería sería caro y lento. La estética debe ser legible en pantallas móviles, distinguible y sostenible con un solo desarrollador.

## Opciones consideradas

1. **Manual de servicio: diagramas procedurales + UI de papel/tinta**
   - Pros: los dispositivos se definen como datos y se dibujan con `_draw()`; añadir un dispositivo no exige arte nuevo; legible y distintivo; bajo coste; encaja con el diagnóstico.
   - Contras: riesgo de look frío o repetitivo; exige un buen sistema de dibujo y una tipografía cuidada; la calidez debe venir del entorno y la escritura.

2. **Pixel art cozy**
   - Pros: calidez inmediata, personalidad, tradición de roguelites.
   - Contras: muchos assets por dispositivo y avería; animación cara; difícil de escalar a muchas categorías.

3. **Realista estilizado 2D/3D**
   - Pros: fantasía de simulador, detalle.
   - Contras: el más caro; fuera de alcance para un solo desarrollador; problemas de rendimiento móvil.

## Decisión

- Estética **manual de servicio**: papel crema, tinta azul, acentos rojos, sellos y pegatinas.
- Los dispositivos son **datos**: `DeviceDef` describe capas, componentes, tornillos, conectores y anotaciones. Un `SchematicView` los dibuja como diagramas explosionados.
- La calidez se añade con el entorno: lluvia en la ventana, radio, café, gato, luces cálidas y textos con humor seco.
- Tipografías **OFL** (se elegirán y verificarán al implementar; se registran en `assets/CREDITS.md`).
- SFX **CC0** o propios; ambiente de lluvia y taller. Sin música con derechos hasta tener una licencia clara.
- **Sin marcas reales**: dispositivos y marcas ficticias.
- Los assets de terceros se registran con autor, fuente, licencia y modificaciones.

## Consecuencias

- Añadir dispositivos es sobre todo trabajo de datos y composición, no de ilustración.
- El sistema de dibujo debe ser testeable y tolerante a datos incompletos; se validará el contenido.
- La UI necesita un Theme centralizado y componentes reutilizables para no parecer un formulario genérico.
- La variedad visual se consigue con composición, anotaciones, sellos y estados, no con arte único por caso.
- La licencia del código sigue pendiente; las licencias de fuentes y sonidos se documentan antes de incluirlos.
