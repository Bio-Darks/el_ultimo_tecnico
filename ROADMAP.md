# Roadmap — El Último Técnico

## Visión

Un roguelite de reparación en **3D PS1 / terror analógico**. El taller es un espacio liminal: poca luz, CRT, lluvia, cables y dispositivos que no deberían funcionar. La tensión es diagnosticar con información incompleta, decidir cuánto arriesgas por margen y sentir que cada reparación importa.

## Estado actual

- **v0.3.0 jugable**: run de 3 días, mundo 3D procedural, minijuegos 3D, diagnóstico por evidencias, clientes exigentes, reclamaciones, propinas, rachas, reseñas y pulido de feedback.
- **48 pruebas** de core/contenido; smoke de run, UI, 3D, minijuegos y reanudación.
- El prototipo 2D completo está conservado en `prototype/2d-manual`.
- Desktop verificado; Android no probado.

## Hitos

### v0.1 — Prototipo 2D (rama `prototype/2d-manual`)

- [x] Run de 3 días, 8 casos, 4 averías
- [x] Diagnóstico, economía, reputación, tienda y eventos
- [x] Tres minijuegos 2D
- [x] Guardado y reanudación
- [x] 32 pruebas de core/contenido
- [x] Estética de manual de servicio

### v0.2 — MVP 3D PS1

- [x] Pivote a 3D PS1 / terror analógico (ADR 0004)
- [x] Habitación, banco, teléfono, CRT, herramientas y luces procedurales
- [x] Postproceso PS1: pixelado, dithering, scanlines, ruido y viñeta
- [x] UI CRT
- [x] Run completa de 3 días, guardado y meta
- [x] Capturas de verificación

### v0.3 — Sentir el taller

- [x] Diagnóstico por evidencias: síntomas solapados, lecturas crudas y tablero de hipótesis
- [x] Sustitución concluyente pero costosa
- [x] Clientes exigentes y reclamación por evidencia incompleta
- [x] Propinas, rachas, reseñas, sellos y feedback CRT
- [x] Resumen diario con cajas, propinas, perfectas y mejor reparación
- [x] Minijuegos 3D sobre el teléfono (calor, tornillos, limpieza)
- [x] HUD de minijuego 3D
- [x] Transiciones de cámara, foco en CRT/teléfono y animaciones de UI
- [x] 48 pruebas y smoke de la ruta 3D
- [x] Migración de guardado v1 → v2

### v0.4 — Terminal diegética y pulido

- [ ] Terminal CRT interactiva renderizada dentro del mundo (SubViewport sobre el monitor), no un overlay flotante.
- [ ] Iluminación y composición finales: menos saturación, más suciedad, sombras y niebla.
- [ ] Modelos/animaciones finales del teléfono y las herramientas.
- [ ] Rótulos 3D discretos, sin tapar la acción.
- [ ] Causas secundarias ocultas y reclamaciones más ricas.
- [ ] Fuente OFL empaquetada y licencias cerradas.
- [ ] Accesibilidad: tamaño de texto, contraste, modo tranquilo.

### v0.5 — Android

- [ ] Export APK/AAB y prueba en dispositivo
- [ ] Cámara táctil, interacción por toque y UI para dedos
- [ ] Rendimiento, batería y safe areas

### v1.0 — Lanzamiento

- [ ] Más dispositivos: portátil, consola y mando
- [ ] Más averías, piezas, clientes y arcos narrativos
- [ ] Audio ambiental y música con licencia clara
- [ ] Contenido y balance completos

## Backlog (ideas aprobadas, sin fecha)

- Causas secundarias ocultas con rework real.
- Modo tranquilo sin temporizador.
- Clientes recurrentes y pequeños arcos narrativos.
- Desafío diario con semilla fija.

## Ideas en debate (NO implementar)

- **UI diegética**: SubViewport real en el monitor vs terminal a pantalla completa al enfocar el CRT.
- **Diagnóstico**: tablero de hipótesis con probabilidades vs minijuego de multímetro.
- **Dopamina**: ruleta de desbloqueos vs cartas de manual.
- **Cámara**: banco fijo vs permitir un pequeño movimiento libre.
- **Narrativa**: edificio que cambia, radio que transmite pistas.

## Descartado

- **2D manual de servicio como dirección principal**: se conserva como prototipo en la rama `prototype/2d-manual`.
- **3D caminable**: se eligió cámara fija en el banco para concentrar el arte y reducir alcance.
- **Marcas reales**: riesgo legal; se usan dispositivos y clientes ficticios.
- **Multijugador**: fuera de alcance.
