# Roadmap — El Último Técnico

## Visión

Un roguelite de reparación en **3D PS1 / terror analógico**. El taller es un espacio liminal: poca luz, CRT, lluvia, cables y dispositivos que no deberían funcionar. La tensión es diagnosticar con información incompleta, decidir cuánto arriesgas por margen y sentir que cada reparación importa.

## Estado actual

- **v0.4.0 jugable**: menú CRT interactivo, plan de reparación con rutas y causas secundarias, clientes con paciencia, campaña de 4 semanas con fama y contratos, 8 eventos, arte/partículas y 75 pruebas.
- **75 pruebas** de core/contenido; smoke de run, UI, clic real en el CRT, 3D, minijuegos y reanudación.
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

### v0.4 — Terminal, decisiones y campaña

- [x] Terminal CRT interactiva renderizada dentro del mundo (SubViewport sobre el monitor), no un overlay flotante.
- [x] Menú real en el monitor con campaña, fama, contrato y desbloqueos.
- [x] Plan de reparación: inspección, rutas con coste/tiempo/riesgo/precisión y pieza.
- [x] Causas secundarias telegrafiadas y microscopio.
- [x] Precisión extra en los tres minijuegos 3D según la ruta.
- [x] Clientes El Dramático, La Influencer y El Rival, con paciencia, calma, grabación y sabotaje.
- [x] Campaña de 4 semanas, una moneda (Fama), contratos semanales, notas S/A/B/C y desbloqueos.
- [x] Ocho eventos encadenados con clientes y edificio.
- [x] Iluminación, partículas, silueta de cliente y mejoras visuales del CRT.
- [x] 75 pruebas y smoke de clic real en el CRT.
- [x] Migración de guardado del esquema 1/2 al 3.
- [x] ADR 0006 y 0007.

### v0.5 — Terminal integral y semana larga

- [ ] Llevar la gestión completa del taller al SubViewport del CRT, no solo el menú.
- [ ] Semana larga de 5 días como clímax desbloqueable.
- [ ] +4 averías y +4 clientes con variantes.
- [ ] Arcos del edificio y final de campaña.
- [ ] Fuente OFL empaquetada y licencias cerradas.
- [ ] Accesibilidad: tamaño de texto, contraste, modo tranquilo.

### v0.6 — Android

- [ ] Export APK/AAB y prueba en dispositivo
- [ ] Cámara táctil, interacción por toque y UI para dedos
- [ ] Rendimiento, batería y safe areas

### v1.0 — Lanzamiento

- [ ] Más dispositivos: portátil, consola y mando
- [ ] Más averías, piezas, clientes y arcos narrativos
- [ ] Audio ambiental y música con licencia clara
- [ ] Contenido y balance completos

## Backlog (ideas aprobadas, sin fecha)

- Llevar toda la gestión del taller al CRT.
- Modo tranquilo sin temporizador.
- Clientes recurrentes con arcos más largos.
- Desafío diario con semilla fija.
- Modo foto / capturas del taller.

## Ideas en debate (NO implementar)

- **UI diegética integral**: llevar taller, lecturas y acciones al SubViewport del monitor.
- **Diagnóstico**: tablero de hipótesis con probabilidades vs minijuego de multímetro.
- **Dopamina**: ruleta de desbloqueos vs cartas de manual.
- **Cámara**: banco fijo vs permitir un pequeño movimiento libre.
- **Narrativa**: edificio que cambia, radio que transmite pistas.

## Descartado

- **2D manual de servicio como dirección principal**: se conserva como prototipo en la rama `prototype/2d-manual`.
- **3D caminable**: se eligió cámara fija en el banco para concentrar el arte y reducir alcance.
- **Marcas reales**: riesgo legal; se usan dispositivos y clientes ficticios.
- **Multijugador**: fuera de alcance.
