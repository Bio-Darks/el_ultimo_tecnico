# ADR 0006 — Reparaciones por decisiones, clientes y campaña

- Estado: aceptada
- Fecha: 2026-11-30

## Contexto

La v0.3 es una demo sólida de 25-30 minutos, pero se agota en la tercera run: 8 casos fijos, 4 averías con lecturas memorizables, una economía holgada y minijuegos de ejecución. El usuario pidió clientes locos con presencia, reparaciones menos obvias, retención y eventos. El debate con el agente de diseño y el usuario cerró estas decisiones.

## Decisiones

### Reparación: decisión antes que destreza

- Plan de reparación: inspeccionar, elegir ruta/herramienta, ejecutar y probar.
- Rutas con coste/tiempo/riesgo/recompensa por avería. Ejemplos:
  - Pantalla: calor + púa, disolvente o pistola pro.
  - Puerto: limpiar/reasentar, resoldar o sustituir.
  - Batería: desconectar con cuidado o hacer palanca (riesgo).
  - Oxidación: limpiar/secar o sustituir placa.
- Una capa de precisión por minijuego (distancia de calor, par de tornillo, presión de cepillo).
- Una complicación oculta telegrafiada (25-35%), nunca castigo aleatorio sin pistas.
- Se elimina el texto “Buscaría: …” del tablero de hipótesis: son respuestas disfrazadas.
- El umbral de reparación perfecta baja de 90 a 85 para que la recompensa se sienta alcanzable.

### Clientes con presencia y presión

- Clientes desesperados y absurdos, no peligrosos. Las amenazas son cómicas y autodirigidas; nunca violencia real, acoso ni burla por identidad.
- Llegada al taller: campana, pasos, silueta tras el cristal, intercomunicador y cliente esperando.
- Paciencia representada con un objeto diegético (batería del móvil, tique de parking), no una barra genérica.
- El jugador puede calmar, priorizar o expulsar; cada opción tiene coste y consecuencia.
- v0.4: El Dramático, La Influencer y El Rival. Banderas de cliente para arcos y eventos.

### Retención: 3 días + campaña de 4 semanas

- Runs de 3 días; la semana larga de 5 días queda como clímax desbloqueable.
- Campaña de 4 semanas (12 días, 5-7 h) con renta/modificadores crecientes.
- Una moneda: **Fama**, ganada por reseñas, perfectos y contratos; sin farmeo.
- Desbloqueos por hitos que cambian decisiones, no porcentajes:
  - v0.4: microscopio, estación de soldadura y agenda.
  - v0.5: banco de piezas, seguro, ayudante, archivo y semana larga.
- Nota de run S/A/B, próximo desbloqueo visible y contratos semanales.
- No: árbol de +5%, tres monedas, runs infinitas, 5 días por defecto ni Android antes de validar retención.

### Eventos

- v0.4: La gotera del 3º, Doña Carmen, El rival abre enfrente, El ticket sin cliente y El contrato del edificio.
- 2-3 opciones con coste/beneficio claro, banderas y consecuencias.
- Los eventos encadenan con clientes recurrentes y el edificio.

## Consecuencias

- Cada reparación pasa de ~1 a 2-3 minutos y exige leer/decidir.
- Más UI y balanceo; hay que evitar que las rutas óptimas se memoricen.
- La paciencia y las amenazas necesitan tono cuidado y opción de expulsar.
- La campaña reutiliza casos con modificadores; el contenido nuevo se concentra en clientes, rutas y eventos.
- Riesgo de sobrecargar la UI del CRT; se mitiga con el terminal de la v0.4.

## Implementación v0.4

- `RepairRouteModel` y `RepairPlan`: 3 rutas por avería, riesgo aplicado a la fiabilidad efectiva, precisión que estrecha tolerancias.
- `ComplicationModel` y `Patience`: causa secundaria telegrafiada, inspección de 10 min, microscopio automático.
- Clientes: Ceferino (dramático), Vane (influencer) y Gustavo (rival), con paciencia, calma, grabación y sabotaje.
- Campaña: 4 semanas, Fama, contratos y notas S/A/B/C; alquiler 120/135/150/165 + modificadores.
- Eventos: 5 nuevos, con efectos de fama, alquiler, casos extra y banderas.
- Pruebas: `test_campaign`, `test_repair_plan`, `test_patience` y ampliaciones de contenido/run/repair/economy.
