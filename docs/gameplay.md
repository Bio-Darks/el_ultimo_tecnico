# Gameplay — El Último Técnico

## 1. Premisa

Eres el último técnico independiente de un barrio que aprendió a sustituir en vez de reparar. El taller está en un edificio que se apaga: fluorescentes que fallan, un CRT que nunca da señal, lluvia y clientes que llegan de noche. La run completa dura **3 días**.

## 2. Objetivo y fallo

- **Objetivo**: terminar el día 3 con el alquiler pagado y la reputación intacta.
- **Fallo**: la caja queda en negativo al cerrar el día o la reputación llega a 0.
- **Victoria**: pagar el alquiler. Se desbloquea el limpiador ultrasónico.

## 3. Bucle diario

1. **Mañana**: el taller abre a las 09:00. La cola ofrece 3 encargos; se pueden resolver 2-3.
2. **Encargo**:
   - Leer el ticket: cliente, síntomas, presupuesto, notas y si es exigente.
   - Hacer pruebas: cada una cuesta tiempo y devuelve lecturas.
   - Interpretar las lecturas y confirmar una hipótesis.
   - Comprar una pieza y reparar en el minijuego 3D.
   - Entregar: pago, propina, reseña y posible reclamación.
3. **Tarde**: más encargos o cerrar el día.
4. **Noche**: gastos, evento y tienda.
5. **Fin de run**: alquiler, resumen y desbloqueo.

El reloj avanza por acción. Pasarse de las 19:00 cuesta 1 de reputación por cada 30 minutos extra. Cerrar con un encargo abierto cuesta 5 de reputación y rompe la racha.

## 4. Tiempo

- Jornada: 09:00-19:00.
- Inspección visual: 10 min.
- Multímetro: 25 min (10 con la herramienta).
- Sustitución: 30 min + $18.
- Reparación: variable según minijuego y resultado.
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
- **Tablero de hipótesis**: cada avería con un “Buscaría: …” y un botón de confirmación.
- **Evidencia completa** = visual + multímetro, o sustitución.

Fallar una hipótesis cuesta 20 minutos y 3 de reputación. No hay texto que diga “es la batería” después de una prueba.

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
- Si la pieza falla, la reparación es defectuosa: reputación -5 y sin entrega.
- Caja inicial: $80. Gastos diarios: $10. Alquiler: $120.

## 7. Reparación 3D

Al confirmar la pieza, el juego enfoca el teléfono y lanza un minijuego 3D:

1. **Despegar pantalla**: aplicar calor, mantener la zona verde, arrastrar la púa por la junta y evitar quemar el panel. Humo, brillo y la pantalla se levanta.
2. **Tornillos/conector**: girar tornillos, mantener el atascado, levantar la tapa y arrastrar el conector. Chispas y clip.
3. **Limpiar placa**: arrastrar el cepillo sobre la corrosión, evitar el chip frágil y dejar la placa limpia.

La HUD muestra tiempo, progreso, daño y calor. La puntuación:

- **≥ 90**: reparación perfecta; +2 reputación y propina base.
- **75-89**: limpia; +2 reputación.
- **50-74**: aceptable; +15 min y reseña algo peor.
- **< 50**: fallo; -4 reputación y pieza perdida.
- La fiabilidad de la pieza se comprueba aparte; una pieza usada puede convertir un éxito en defectuoso.

## 8. Recompensas y dopamina

- **Propina por reparación perfecta**: $8.
- **Racha**: +$2 por cada entrega previa, hasta +$10; se rompe al fallar, abandonar, reclamar o cerrar con un encargo abierto.
- **Reseña** de 1 a 5 estrellas según perfección, puntualidad, calidad, fiabilidad, reputación y reclamación.
- **Sellos** “PERFECTO”, “RACHA xN”, “PROPINA +$X”, “RECLAMACIÓN”.
- **Texto flotante, flash, glitch de scanlines, screen shake de UI y contador de caja animado**.
- **Resumen diario** con caja, propinas, perfectas, racha y mejor reparación.
- **Final de run** con propinas/perfectas/racha y celebración del desbloqueo.

## 9. Reputación y eventos

- Empieza en 50; rango 0-100.
- Sube al entregar a tiempo, reparar perfecto y recibir buenas reseñas; baja al fallar, reclamar, abandonar o pasarse de hora.
- Tres eventos: proveedor con retraso, cliente con prisa y apagón.
- Los eventos aplican caja, reputación, descuento de piezas o penalización de tiempo al día siguiente.

## 10. Herramientas y meta

- **Pistola de calor**: amplía la zona verde del despegue.
- **Destornillador de precisión**: facilita los tornillos.
- **Multímetro de continuidad**: reduce 15 min la prueba.
- **Limpiador ultrasónico**: desbloqueo meta; facilita la limpieza.

Al ganar, el limpiador ultrasónico queda desbloqueado y empieza instalado en la siguiente run.

## 11. Controles y cámara

- Cámara fija en primera persona sobre el banco; las transiciones las controla el juego.
- Ratón: apuntar, pulsar y arrastrar.
- Minijuegos 3D: mantener y arrastrar sobre el teléfono.
- El guardado es automático tras cada acción importante.

## 12. Contenido actual

- 1 dispositivo ficticio: Nova 7.
- 4 averías: pantalla, batería, puerto de carga y oxidación.
- 8 casos con 8 clientes; dos son exigentes.
- 3 herramientas de tienda + 1 meta.
- 3 eventos.
- 3 días por run.
- 48 pruebas de core/contenido.

## 13. Deuda de diseño

- La UI sigue siendo un overlay CRT; falta una terminal 3D interactiva completa.
- El arte 3D está en pulido (rótulos, saturación, modelos).
- No hay causa secundaria oculta real; la reclamación por evidencia incompleta cubre parte.
- Android no verificado.
- Fuente del sistema; falta empaquetar una OFL.

## 14. Glosario

- **Ticket**: ficha del encargo.
- **Caso**: cliente + dispositivo + avería + variante.
- **Evidencia**: cobertura de pruebas; no es la respuesta.
- **Run**: una semana de 3 días.
- **Meta**: progreso que sobrevive a la run.
- **Verbo**: acción de reparación reutilizable (calentar, atornillar, limpiar).
