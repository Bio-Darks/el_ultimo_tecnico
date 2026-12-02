# Gameplay — El Último Técnico

## 1. Premisa

Eres el último técnico independiente de un barrio que aprendió a sustituir en vez de reparar. El taller está en un edificio que se apaga: fluorescentes que fallan, un CRT que nunca da señal, lluvia y clientes que llegan de noche. La run completa dura **3 días**; cuatro semanas forman una **campaña**.

## 2. Objetivo y fallo

- **Objetivo**: terminar la semana con el alquiler pagado y la reputación intacta.
- **Fallo**: la caja queda en negativo al cerrar el día, la reputación llega a 0 o no puedes pagar el alquiler.
- **Victoria**: pagar el alquiler y cerrar la semana. Ganas Fama, nota y avanzas en la campaña.
- **Campaña**: 4 semanas (12 días). Al completar la semana 4, la campaña termina; puedes empezar otra.

## 3. Bucle diario

1. **Mañana**: el taller abre a las 09:00. La cola ofrece 2-3 encargos.
2. **Encargo**:
   - Leer el ticket: cliente, síntomas, presupuesto, notas, arquetipo y paciencia.
   - Hacer pruebas: cada una cuesta tiempo, paciencia y devuelve lecturas.
   - Interpretar las lecturas y confirmar una hipótesis.
   - Inspeccionar la causa secundaria (opcional) y elegir ruta.
   - Comprar una pieza y reparar en el minijuego 3D.
   - Entregar: pago, propina, reseña y posible reclamación.
3. **Tarde**: más encargos o cerrar el día.
4. **Noche**: gastos, evento, tienda y contrato.
5. **Fin de semana**: alquiler, nota, Fama y desbloqueo.

El reloj avanza por acción. Pasarse de las 19:00 cuesta 1 de reputación por cada 30 minutos extra. Cerrar con un encargo abierto cuesta 5 de reputación y rompe la racha. La paciencia del cliente se gasta por acción, no en tiempo real.

## 4. Tiempo

- Jornada: 09:00-19:00.
- Inspección visual: 10 min.
- Multímetro: 25 min (10 con la herramienta).
- Sustitución: 30 min + $18.
- Inspección de causa secundaria: 10 min (gratis con microscopio).
- Reparación: ruta (20-44 min) + penalización por resultado.
- Las mejoras reducen tiempos o amplían la tolerancia de los minijuegos.

## 5. Diagnóstico por evidencias

Los síntomas se solapan. “No carga” puede ser batería, puerto u oxidación; “se apaga” puede ser batería, puerto o placa; “fallos raros” puede ser oxidación o pantalla.

Cada prueba devuelve un **resumen neutro + lecturas crudas**:

- **Inspección visual**: estado físico, suciedad, golpes, hinchazón, óxido.
- **Multímetro**: voltaje, continuidad, consumo, temperatura.
- **Sustitución**: aísla el módulo; es concluyente pero cuesta 30 min y $18.

La UI muestra:

- **Evidencia**: porcentaje de cobertura (visual 20%, multímetro 40%, sustitución 100%).
- **Lecturas**: tarjetas con los datos de cada prueba.
- **Tablero de hipótesis**: cada avería con un botón de confirmación, sin pistas-respuesta.
- **Evidencia completa** = visual + multímetro, o sustitución.
- **Pista de causa secundaria**: el ticket puede telegrafiar un ruido, olor o mancha.

Fallar una hipótesis cuesta 20 minutos y 3 de reputación. No hay texto que diga “es la batería” después de una prueba.

## 5.1 Plan de reparación

Tras confirmar el diagnóstico:

1. **Inspeccionar** (10 min): revela la causa secundaria si existe. El microscopio la revela automáticamente.
2. **Elegir ruta**: tres opciones por avería. Cada una tiene coste, tiempo, riesgo y precisión:
   - Pantalla: calor y púa, disolvente o estación de calor.
   - Batería: desconexión cuidadosa, palanca rápida o soporte nuevo.
   - Puerto: limpiar/reasentar, resoldar (requiere estación) o sustituir.
   - Oxidación: limpieza superficial, profunda o placa nueva.
3. **Elegir pieza**: original, compatible o usada.
4. **Reparar**: el minijuego recibe la dificultad base + ruta + causa secundaria; la precisión estrecha las tolerancias y reduce el tiempo.
5. **Probar/entregar**: el resultado se resuelve con la puntuación y la fiabilidad efectiva (pieza × riesgo de ruta).

La causa secundaria aparece con una probabilidad base del 18%, +10% si la evidencia está incompleta, +5% en clientes exigentes y +12% con El Rival. Nunca es un castigo aleatorio sin telegrafiar.

## 5.2 Clientes y paciencia

Cada cliente tiene un arquetipo y una paciencia que se gasta por acción:

- Pruebas: 10-15 puntos; diagnóstico: 5; ruta/pieza: 5; reparación: 12; inspección: 8.
- El Dramático gasta x1,4; La Influencer x1,05; El Rival x0,8.
- **Calmar** cuesta $5 y 10 min, restaura 35 (45 con El Dramático) y solo se puede usar una vez.
- Si la paciencia llega a 0 antes de reparar, el cliente se marcha: -5 reputación y racha a cero.
- Si llega a 0 después de reparar, puedes entregar, pero sin propina y con peor reseña.

La paciencia también cambia la cara del cliente. `ClientPresence` calcula tensión con la paciencia y la presión del edificio; cada arquetipo tiene un umbral distinto y puede llegar a `calm`, `tense`, `uncanny` o `horror`. El Rival es el más propenso; los clientes normales, los menos. El horror no es el estado por defecto: depende de cómo los trates. Cuando se cruza el umbral, la cámara hace un plano corto de la cara y el cliente se transforma durante unos segundos; el arco del edificio puede forzar ese momento aunque no hayas agotado la paciencia.

Decisiones de cliente:

- **La Influencer** puede grabar: +1 reputación al permitirlo, +2 al entregar, pero los fallos restan más.
- **El Rival** puede traer una causa secundaria; si la descubres, puedes denunciar el sabotaje (+3 reputación) o cobrar $15 y callar (-1 reputación).
- **El Dramático** paga propina extra si lo calmas y lo entregas bien.

### Clientes exigentes y reclamaciones

Algunos casos exigen evidencia completa. Si entregas sin ella:

- Pago reducido al **65%** del presupuesto.
- Sin propina.
- Reseña de 2 estrellas o menos.
- Penalización de reputación (`CLAIM_REPUTATION`, -3 además de la reseña).

El ticket avisa: “CLIENTE EXIGENTE · confirma con 2 pruebas o sustitución”.

## 6. Piezas y economía

| Calidad | Coste | Fiabilidad | Efecto |
|---|---|---|---|
| Original | Alto | 98% | Sin sorpresas; margen bajo |
| Compatible | Medio | 86% | Riesgo pequeño de reclamación |
| Usada | Bajo | 60-62% | Puede fallar al entregar |

- El cliente paga el presupuesto del ticket.
- El margen es presupuesto menos coste de la pieza.
- Si la pieza o la ruta fallan, la reparación es defectuosa: reputación -5 y sin entrega.
- Caja inicial: $80. Gastos diarios: $10. Alquiler: $120 + $15 por semana de campaña, más modificadores de eventos.

## 7. Reparación 3D

Al confirmar la pieza, el juego enfoca el teléfono y lanza un minijuego 3D:

1. **Despegar pantalla**: aplicar calor, mantener la zona verde, arrastrar la púa por la junta y evitar quemar el panel. Humo, brillo y la pantalla se levanta.
2. **Tornillos/conector**: girar tornillos, mantener el atascado, levantar la tapa y arrastrar el conector. El módulo cambia según la avería: batería, puerto, cámara, botón o altavoz. Chispas y clip.
3. **Limpiar placa**: arrastrar el cepillo sobre la corrosión, evitar el chip frágil y dejar la placa limpia.
4. **Resoldar pad**: calentar el pad, mantener el verde y arrastrar el estaño por la unión sin quemar el componente vecino.

Durante algunas reparaciones el taller se rompe: la pantalla se enciende con una foto, se va la luz o aparece un susurro. Son sustos ambientales: no cambian la puntuación, pero sí la tensión.

La HUD muestra tiempo, progreso, daño, calor, ruta y causa secundaria. La puntuación:

- **≥ 85**: reparación perfecta; +2 reputación y propina base.
- **75-84**: limpia; +2 reputación.
- **50-74**: aceptable; +15 min y reseña algo peor.
- **< 50**: fallo; -4 reputación y pieza perdida.
- La fiabilidad efectiva es `fiabilidad de la pieza × (1 - riesgo de ruta - riesgo de causa)`. Una pieza usada o una ruta agresiva pueden convertir un éxito en defectuoso.
- La ruta suma su tiempo base y la causa secundaria su tiempo extra.

## 8. Recompensas y dopamina

- **Propina por reparación perfecta**: $8.
- **Racha**: +$2 por cada entrega previa, hasta +$10; se rompe al fallar, abandonar, reclamar o cerrar con un encargo abierto.
- **Reseña** de 1 a 5 estrellas según perfección, puntualidad, calidad, fiabilidad, reputación, paciencia, calma y reclamación.
- **Propina extra** por calmar (+$2), grabar (+$2 con perfecta) y arquetipo (El Rival +$6, El Dramático +$4).
- **Sellos** “PERFECTO”, “RACHA xN”, “PROPINA +$X”, “RECLAMACIÓN”.
- **Texto flotante, flash, glitch de scanlines, screen shake de UI y contador de caja animado**.
- **Resumen diario** con caja, propinas, perfectas, racha y mejor reparación.
- **Final de run** con propinas/perfectas/racha, nota, Fama y celebración del desbloqueo.

## 9. Reputación y eventos

- Empieza en 50; rango 0-100.
- Sube al entregar a tiempo, reparar perfecto, calmar y recibir buenas reseñas; baja al fallar, reclamar, abandonar, perder la paciencia o pasarse de hora.
- **Ocho eventos**: proveedor, prisa, apagón, gotera, Doña Carmen, rival enfrente, ticket sin cliente y contrato del edificio.
- Los eventos aplican caja, reputación, fama, descuento de piezas, penalización de tiempo, alquiler, casos extra o banderas narrativas.

## 10. Herramientas, mejoras y campaña

- **Pistola de calor**: amplía la zona verde del despegue.
- **Destornillador de precisión**: facilita los tornillos.
- **Multímetro de continuidad**: reduce 15 min la prueba.
- **Limpiador ultrasónico**: desbloqueo meta; facilita la limpieza.
- **Microscopio** (30 Fama): revela la causa secundaria al diagnosticar.
- **Estación de soldadura** (70 Fama): desbloquea la ruta de resoldar y mejora el puerto.
- **Agenda** (110 Fama): muestra la cola siguiente y permite un rechazo por día.

La **Fama** se gana al cerrar cada semana según entregas, perfectas, caja, reputación, contrato y resultado. Los desbloqueos son hitos automáticos, no una tienda repetible. La nota de la semana es S/A/B/C.

Contratos semanales:

1. 3 entregas sin reclamaciones.
2. 2 reparaciones perfectas.
3. Terminar con ≥$160.
4. 5 entregas y pagar el alquiler.

## 11. Controles y cámara

- Cámara fija en primera persona sobre el banco; las transiciones las controla el juego.
- Ratón: apuntar, pulsar y arrastrar.
- **Menú CRT**: apuntar al monitor y pulsar sus botones; el juego proyecta el ratón al `SubViewport`.
- Minijuegos 3D: mantener y arrastrar sobre el teléfono.
- El guardado es automático tras cada acción importante.

## 12. Contenido actual

- 1 dispositivo ficticio: Nova 7.
- 8 averías: pantalla, batería, puerto, oxidación, altavoz, cámara, botón y soldadura fría.
- 15 casos con 11 clientes; varios son exigentes y tres tienen arquetipo propio.
- 3 rutas por avería y 1 causa secundaria por avería.
- 4 minijuegos 3D: calor/púa, tornillos/conector, limpieza y soldadura.
- 3 herramientas de tienda + 4 desbloqueos meta.
- 8 eventos.
- 4 semanas de campaña; 3 días por semana.
- 91 pruebas de core/contenido.

## 13. Deuda de diseño

- La **gestión** del taller sigue siendo un overlay CRT; el menú ya es terminal 3D interactiva.
- El arte 3D está en pulido: pelo, manos y algunas animaciones de los clientes.
- La semana larga de 5 días y el final del edificio quedan para v0.5.
- Android no verificado.
- Fuente del sistema; falta empaquetar una OFL.

## 14. Glosario

- **Ticket**: ficha del encargo.
- **Caso**: cliente + dispositivo + avería + variante.
- **Evidencia**: cobertura de pruebas; no es la respuesta.
- **Run**: una semana de 3 días.
- **Campaña**: 4 semanas consecutivas.
- **Fama**: moneda de prestigio que desbloquea hitos.
- **Ruta**: método de reparación con coste, tiempo, riesgo y precisión.
- **Causa secundaria**: complicación telegrafiada que añade dificultad.
- **Meta**: progreso que sobrevive a la run.
- **Verbo**: acción de reparación reutilizable (calentar, atornillar, limpiar).
