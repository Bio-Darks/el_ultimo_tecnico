# ADR 0005 — Diagnóstico por evidencias y recompensas

- Estado: aceptada; revisada por la ADR 0006 (rutas, causa secundaria y umbral 85)
- Fecha: 2026-11-30

## Contexto

El MVP 3D recibió tres críticas directas del usuario:

1. La mezcla de mundo 3D y UI/minijuegos 2D se sentía pegada y sin animaciones.
2. El diagnóstico era demasiado obvio: los síntomas delataban la avería al 99%.
3. Faltaba dopamina: no había recompensas ni feedback a corto plazo.

Este ADR registra las decisiones de diseño para los puntos 2 y 3. El punto 1 se cubre con la integración 3D y el pulido visual.

## Opciones consideradas

### Diagnóstico

1. **Mantener pistas-respuesta** — simple, pero el jugador no diagnostica; solo lee.
2. **Lecturas crudas + tablero de hipótesis** — el jugador interpreta voltajes, continuidad y consumo; la sustitución es concluyente pero costosa.
3. **Deducción pura sin minijuegos** — más cerebral, pero se aleja de la fantasía de taller.

### Recompensas

1. **Solo dinero/reputación** — insuficiente; no hay momentos de satisfacción.
2. **Propinas, rachas, reseñas y feedback audiovisual** — recompensa inmediata, legible y conectada con la fantasía de cliente.
3. **Ruleta de desbloqueos** — más dopamina, pero puede sentirse artificial y fuera de tono.

## Decisión

- **Diagnóstico por evidencias**:
  - Síntomas solapados entre averías.
  - `FaultModel.test_data` con resumen neutro y lecturas crudas.
  - Inspección visual 10 min, multímetro 25 min (10 con herramienta), sustitución 30 min + $18.
  - Evidencia completa = visual + multímetro, o sustitución.
  - Tablero de hipótesis con “Buscaría: …”; fallar cuesta 20 min y -3 reputación.
- **Clientes exigentes y reclamaciones**:
  - Algunos casos exigen evidencia completa.
  - Sin evidencia: pago al 65%, sin propina, reseña ≤2 estrellas y penalización de reputación.
- **Recompensas**:
  - Reparación perfecta ≥90: propina base $8.
  - Racha: +$2 por entrega previa, máximo +$10.
  - Reseña de 1-5 estrellas según perfección, puntualidad, calidad, fiabilidad, reputación y reclamación.
  - Sellos, texto flotante, flash, glitch, screen shake de UI y contador de caja animado.
  - Resumen diario y final con propinas, perfectas y racha.
- **Persistencia**: esquema de guardado 2 con migración desde 1.
- **Minijuegos 3D** como camino normal; el overlay 2D queda solo como fallback técnico.

## Consecuencias

- El jugador lee más y decide con datos; el diagnóstico deja de ser un trámite.
- La UI gana densidad; hay que vigilar legibilidad y tamaño de texto.
- Las reclamaciones añaden tensión, pero requieren balanceo para no castigar en exceso.
- La dopamina se apoya en feedback audiovisual y reseñas, no en una ruleta artificial.
- Las causas secundarias ocultas quedan como deuda para una fase posterior.
- El esquema de guardado necesita pruebas y migración; ya están cubiertas.
