# Roadmap — El Último Técnico

## Visión

Un roguelite de reparación en **3D PS1 / terror analógico**. El taller es un espacio liminal: poca luz, CRT, lluvia, cables y dispositivos que no deberían funcionar. La tensión es diagnosticar con información incompleta y decidir cuánto arriesgas por margen, sin que el juego se sienta como un formulario sobre un fondo 3D.

## Estado actual

- **MVP 3D jugable (v0.2.0)**: run completa de 3 días, mundo procedural, terminal CRT, guardado y 32 pruebas de core/contenido.
- El prototipo 2D completo está conservado en la rama `prototype/2d-manual`.
- Limitaciones conocidas del MVP: UI 2D flotante sobre el mundo 3D, sin animaciones; síntomas demasiado obvios; falta feedback a corto plazo.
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
- [x] Integración del mundo 3D con el bucle de la run
- [x] Run de 3 días completa, guardado y meta
- [x] Pruebas de core/contenido y scripts de humo
- [x] Capturas de verificación

### v0.3 — Sentir el taller (objetivos de feedback, pendiente de priorizar)

**Problema 1: el 3D y el 2D no se sienten integrados.**
- [ ] Sustituir los paneles flotantes por una terminal CRT renderizada en el mundo 3D (SubViewport sobre la pantalla del monitor) o por una UI diegética equivalente.
- [ ] Animaciones: arranque del monitor, texto que se escribe, parpadeo, transiciones de cámara, teléfono que gira/se levanta, herramientas que se mueven.
- [ ] Cámara con micro-movimiento, respiración y enfoque al teléfono/CRT.
- [ ] Partículas de polvo, humo y chispas; feedback de sonido para cada interacción.

**Problema 2: el diagnóstico es demasiado obvio.**
- [ ] Síntomas ambiguos y solapados entre averías (no cargar puede ser puerto, batería, placa u oxidación).
- [ ] Pruebas con datos, no con respuestas: voltajes, continuidad, consumo, térmica y respuesta táctil.
- [ ] Causas secundarias ocultas y clientes que no cuentan toda la verdad.
- [ ] Tablero de hipótesis con probabilidades, descarte de pruebas y coste de equivocarse.
- [ ] Eliminar las pistas que resuelven el caso al 99%.

**Problema 3: falta dopamina.**
- [ ] Bonus por reparación perfecta y por diagnóstico sin pruebas innecesarias.
- [ ] Propinas, reseñas y rachas; reacciones de clientes.
- [ ] Animación de caja registradora, sellos, partículas y screen shake.
- [ ] Revelación de desbloqueos con más ceremonia y una pantalla de resumen diario.
- [ ] Antes/después del dispositivo y momentos de "clic" satisfactorios.

### v0.4 — Android

- [ ] Export APK/AAB y prueba en dispositivo
- [ ] Cámara táctil, interacción por toque y UI para dedos
- [ ] Rendimiento, batería y safe areas
- [ ] Ajustes de accesibilidad y dificultad

### v1.0 — Lanzamiento

- [ ] Más dispositivos: portátil, consola y mando
- [ ] Más averías, piezas, clientes y arcos narrativos
- [ ] Audio ambiental y música con licencia clara
- [ ] Fuente OFL empaquetada y licencias cerradas
- [ ] Contenido y balance completos

## Backlog (ideas aprobadas, sin fecha)

Nada aprobado todavía. Las ideas nuevas entran primero en "Ideas en debate".

## Ideas en debate (NO implementar)

- **UI diegética**: CRT con SubViewport vs terminal en pantalla completa vs híbrido con un HUD mínimo.
- **Diagnóstico**: tablero de hipótesis probabilístico vs minijuego de multímetro vs sistema de preguntas al cliente.
- **Dopamina**: propinas/reseñas vs combos vs desbloqueos tipo máquina tragaperras.
- **Minijuegos 3D**: nivel de simulación y libertad de cámara.
- **Narrativa**: clientes recurrentes, edificio que cambia, radio que transmite pistas.
- **Modo tranquilo** sin temporizador.

## Descartado

- **2D manual de servicio como dirección principal**: se conserva como prototipo en la rama `prototype/2d-manual`; la dirección actual es 3D PS1.
- **3D caminable**: se eligió cámara fija en el banco para concentrar el arte y reducir alcance.
- **Marcas reales**: riesgo legal; se usan dispositivos y clientes ficticios.
- **Multijugador**: fuera de alcance.
