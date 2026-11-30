# Gameplay — El Último Técnico

## 1. Premisa

Eres el último técnico independiente de un barrio que aprendió a sustituir en vez de reparar. El taller está en un edificio que se apaga: fluorescentes que fallan, un CRT que nunca da señal, lluvia y clientes que llegan de noche. La run completa dura **3 días**.

## 2. Objetivo y fallo

- **Objetivo**: terminar el día 3 con el alquiler pagado y la reputación intacta.
- **Fallo**: la caja queda en negativo al cerrar el día o la reputación llega a 0.
- **Victoria**: pagar el alquiler. Se desbloquea el limpiador ultrasónico para la siguiente run.

## 3. Bucle diario

1. **Mañana**: el taller abre a las 09:00. La cola ofrece 3 encargos; el jugador puede resolver 2-3.
2. **Encargo**:
   - Leer el ticket: cliente, dispositivo, síntomas, presupuesto y notas.
   - Diagnosticar con pruebas; cada prueba consume tiempo.
   - Elegir una hipótesis. Fallar cuesta 20 min y 3 de reputación.
   - Comprar una pieza (original, compatible o usada) y reparar.
   - Entregar y cobrar.
3. **Tarde**: más encargos o cerrar el día.
4. **Noche**: gastos, evento y tienda.
5. **Fin de run**: alquiler, resumen y desbloqueo.

El reloj avanza por acción. El taller puede pasarse de las 19:00: cada 30 minutos extra cuesta 1 de reputación al cerrar. Cerrar con un encargo abierto cuesta 5 de reputación.

## 4. Tiempo

- Jornada: 09:00-19:00.
- Inspección visual: 15 min.
- Multímetro: 30 min (15 con la herramienta).
- Prueba por sustitución: 20 min + $12.
- Reparación: variable según minijuego y resultado.
- Entrega: incluida en la acción de entregar.
- Las mejoras reducen tiempos o amplían la tolerancia de los minijuegos.

## 5. Diagnóstico (estado actual del MVP)

Los síntomas actuales son demasiado directos: cada avería tiene un texto que la delata. El jugador puede elegir una hipótesis entre cuatro y, si acierta, desbloquear la pieza.

- **Confianza**: visual 25%, multímetro 35%, sustitución 55%; máximo 95%.
- **Averías**: pantalla, batería, puerto de carga y oxidación.
- **Pruebas**: inspección visual, multímetro y sustitución.
- **Coste de fallar**: 20 minutos y 3 de reputación.

**Deuda v0.3**: sustituir las pistas-respuesta por datos ambiguos (voltajes, continuidad, consumo), síntomas solapados, causas secundarias y un tablero de hipótesis. El objetivo es que el diagnóstico sea el corazón del juego, no un trámite.

## 6. Piezas y economía

| Calidad | Coste | Fiabilidad | Efecto |
|---|---|---|---|
| Original | Alto | 98% | Sin sorpresas; margen bajo |
| Compatible | Medio | 86% | Riesgo pequeño de reclamación |
| Usada | Bajo | 60-62% | Puede fallar al entregar |

- El cliente paga el presupuesto del ticket; no hay regateo en el MVP.
- El margen es presupuesto menos coste de la pieza.
- Si la pieza falla, la reparación se considera defectuosa: reputación -5 y sin entrega.
- Caja inicial: $80. Gastos diarios: $10. Alquiler: $120.

## 7. Reparación

Los tres minijuegos del MVP son **overlays 2D** sobre el mundo 3D:

1. **Despegar pantalla**: calor + púa.
2. **Tornillos/conector**: girar tornillos y tirar del flex.
3. **Limpiar placa**: arrastrar el algodón y evitar el chip frágil.

Puntuación:

- **≥ 75**: reparación limpia, +2 reputación.
- **50-74**: aceptable, +15 min.
- **< 50**: fallo, -4 reputación y pieza perdida.
- La fiabilidad de la pieza se comprueba aparte: una pieza usada puede convertir un éxito en defectuoso.

**Deuda v0.3**: llevar los tres minijuegos al teléfono 3D, con herramientas, partículas, sonido y animaciones. La UI debe dejar de tapar el banco.

## 8. Reputación y eventos

- Empieza en 50; rango 0-100.
- Sube al entregar a tiempo y al reparar limpio; baja al fallar, abandonar o pasarse de hora.
- Tres eventos: proveedor con retraso, cliente con prisa y apagón.
- Los eventos aplican caja, reputación, descuento de piezas o penalización de tiempo al día siguiente.

## 9. Herramientas y meta

- **Pistola de calor**: amplía la zona verde del despegue.
- **Destornillador de precisión**: facilita los tornillos.
- **Multímetro de continuidad**: reduce 15 min la prueba.
- **Limpiador ultrasónico**: desbloqueo meta; facilita la limpieza.

Al ganar, el limpiador ultrasónico queda desbloqueado y empieza instalado en la siguiente run.

## 10. Controles y cámara

- Cámara fija en primera persona sobre el banco; no hay movimiento libre.
- Ratón: apuntar y pulsar la UI.
- En los minijuegos actuales: clic, mantener y arrastrar.
- El guardado es automático tras cada acción importante.

## 11. Contenido del MVP

- 1 dispositivo ficticio: Nova 7.
- 4 averías.
- 8 casos con 8 clientes.
- 3 herramientas de tienda + 1 meta.
- 3 eventos.
- 3 días por run.

## 12. Deuda de diseño (feedback del usuario)

- **Diagnóstico demasiado obvio**: los síntomas resuelven el caso al 99%.
- **Falta de dopamina**: no hay propinas, rachas, sellos, animaciones de recompensa ni momentos de satisfacción suficientes.
- **Mezcla 3D/2D**: el mundo es 3D, pero la UI y los minijuegos flotan en 2D.

La v0.3 ataca estos tres puntos. Las propuestas concretas están en el [ROADMAP](../ROADMAP.md).

## 13. Glosario

- **Ticket**: ficha del encargo.
- **Caso**: cliente + dispositivo + avería + variante.
- **Run**: una semana de 3 días.
- **Meta**: progreso que sobrevive a la run.
- **Verbo**: acción de reparación reutilizable (calentar, atornillar, limpiar).
