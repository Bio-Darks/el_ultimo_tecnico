# ADR 0002 — Estructura de run y guardado

- Estado: propuesta
- Fecha: 2026-11-29

## Contexto

La run completa objetivo dura 45-60 minutos y el juego es móvil primero. Una sesión móvil se interrumpe con frecuencia (llamadas, cambios de app, batería). Si la run no se puede guardar y reanudar, el formato no es viable. Además, la v0.1 se ha cerrado en 3 días (~25-30 min) para validar el bucle antes de producir la semana completa.

## Opciones consideradas

1. **Run de 5 días con autosave**
   - Pros: ritmo claro, puntos de guardado naturales, cada día es una sesión de ~10 min, el alquiler semanal da un objetivo legible.
   - Contras: más contenido y balanceo por día; el guardado debe ser robusto.

2. **Run de 3 capítulos de 15-20 min**
   - Pros: menos puntos de guardado, más continuidad narrativa.
   - Contras: peor para sesiones móviles cortas; los capítulos son arbitrarios.

3. **Run continua sin cortes**
   - Pros: máxima tensión.
   - Contras: frágil ante interrupciones; un cierre de app puede costar 45-60 min.

## Decisión

- La run completa es de **5 días**; la v0.1 implementa **3 días** como rebanada.
- Cada día tiene un reloj de **09:00 a 19:00** y 2-3 encargos.
- **Autosave** después de cada acción importante (prueba, compra, minijuego, entrega, cambio de día) y al pausar.
- Guardado en **JSON versionado** en `user://save.json`, con escritura atómica (`save.tmp` → validar → renombrar).
- El guardado de la run y el progreso persistente son independientes.
- **Derrota**: no poder pagar el alquiler al final de la run o reputación = 0.
- **Victoria**: pagar el alquiler y terminar la run con reputación > 0.
- En v0.1, el alquiler vence al final del día 3; en v0.2, al final del día 5.
- La pausa y el cambio de app no avanzan el reloj ni penalizan.

## Consecuencias

- El diseño de contenido debe pensar en días, no en una sesión única.
- El guardado necesita migraciones por versión y pruebas de serialización.
- La v0.1 puede validar el ritmo diario sin construir los 5 días.
- El balanceo de la economía se hará por día y por run; los números vivirán en datos, no en el código.
- La verificación móvil del guardado queda pendiente de la v0.3, aunque la implementación se haga desde la v0.1.
