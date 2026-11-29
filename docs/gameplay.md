# Gameplay — El Último Técnico

## 1. Premisa

Eres el último técnico independiente de un barrio que aprendió a sustituir en vez de reparar. Tu taller huele a estaño, café y lluvia. Cada semana llega una caja de encargos; al final hay que pagar el alquiler. La competencia no es un villano: es la comodidad de tirar y comprar.

La run de la v0.1 es una rebanada de **3 días (~25-30 min)**. La v0.2 completará la semana de 5 días y 45-60 min.

## 2. Objetivo y fallo

- **Objetivo**: terminar el último día con la reputación intacta y el alquiler pagado.
- **Fallo**: la caja no cubre el alquiler al final de la run, o la reputación llega a 0.
- **Victoria**: pagar el alquiler y cerrar la semana. En v0.1, además, se desbloquea una mejora persistente.

## 3. Bucle diario

1. **Mañana**: se abre el taller a las 09:00. Llega una cola de 3-4 encargos; el jugador elige 2-3 según tiempo y riesgo.
2. **Encargo**:
   - Leer el ticket: cliente, dispositivo, síntomas, presupuesto y plazo.
   - Diagnosticar: inspección visual y pruebas; cada prueba cuesta minutos.
   - Presupuestar: elegir pieza (original/compatible/usada) y precio.
   - Reparar: uno o dos minijuegos según la avería.
   - Entregar: cobrar, ajustar reputación y resolver reclamaciones.
3. **Tarde**: se pueden aceptar más encargos o cerrar antes para recuperar tiempo.
4. **Noche**: se pagan gastos diarios, se resuelve un evento y se guarda.
5. **Fin de run**: alquiler, resumen y desbloqueo.

El reloj avanza por acción, no en tiempo real. Pensar no cuesta tiempo; actuar sí. Esto permite pausar y jugar en móvil sin presión de reflejos.

## 4. Tiempo

- Jornada: 09:00-19:00 (600 minutos).
- Costes orientativos:
  - Inspección visual: 15 min.
  - Prueba con multímetro: 30 min.
  - Prueba por sustitución: 20 min + coste de la pieza.
  - Diagnóstico de software: 30 min (si está desbloqueado).
  - Reparación: 45-90 min según avería y herramienta.
  - Entrega y papeleo: 15 min.
- Si el reloj llega a las 19:00 con encargos abiertos, se cierran con penalización de reputación.
- Las mejoras de herramienta reducen tiempos y/o dificultad.

## 5. Diagnóstico

Los síntomas son ambiguos a propósito. Las pruebas no dan la respuesta: reducen el espacio de hipótesis.

| Prueba | Coste | Requisito | Información |
|---|---|---|---|
| Inspección visual | 15 min | — | Daños evidentes, suciedad, hinchazón, óxido |
| Multímetro | 30 min | Herramienta | Continuidad, voltaje, consumo |
| Prueba por sustitución | 20 min + pieza | Pieza en stock | Confirma o descarta una hipótesis |
| Software | 30 min | Mejora | Salud de batería, respuesta táctil, logs |

- El jugador puede reparar a ciegas: es rápido, pero arriesga coste y reputación.
- Algunas averías tienen una **causa secundaria** oculta (por ejemplo, pantalla rota + flex dañado).
- Una reclamación por mal diagnóstico devuelve el caso: cuesta tiempo, dinero y reputación.

## 6. Piezas y presupuesto

| Calidad | Coste | Fiabilidad | Efecto |
|---|---|---|---|
| Original | Alto | Alta | Sin penalización; margen bajo |
| Compatible | Medio | Media | Pequeño riesgo de reclamación |
| Usada | Bajo | Baja | Riesgo alto; puede fallar en la entrega |

- El cliente tiene un presupuesto máximo. Cobrar por encima puede perder el encargo o reputación.
- El precio lo fija el jugador dentro de un rango; el margen es la diferencia entre cobro y coste.
- Si la reparación se alarga, el cliente puede impacientarse.

## 7. Reparación

Tres verbos en la v0.1:

1. **Calor + despegue** (pantalla): calentar el adhesivo sin dañar el panel, deslizar la púa por el borde y desconectar el flex.
2. **Tornillos + conector** (batería/puerto): retirar tornillos, desconectar el conector sin doblar pines y montar la pieza.
3. **Limpieza** (oxidación): aplicar alcohol isopropílico, cepillar la zona y secar sin arrancar componentes.

Reglas:

- Cada minijuego dura 20-30 s y se juega con un dedo.
- El fallo no es "game over": añade tiempo, daña la pieza o genera retrabajo.
- La herramienta de calidad reduce la dificultad o salta pasos triviales.
- Los minijuegos se pueden repetir; la variedad viene del caso, la pieza y el estado del dispositivo.

## 8. Reputación y economía

- Reputación 0-100; empieza en 50.
- Sube al entregar a tiempo, diagnosticar bien y cobrar justo; baja con retrasos, reclamaciones y precios abusivos.
- Umbrales: por debajo de 30, llegan menos encargos y peores presupuestos; a 0, se cierra el taller.
- Caja: empieza con un colchón pequeño. Cada día se pagan gastos (electricidad, café, materiales). El alquiler se paga al final de la run.
- Sin caja para el alquiler = derrota, aunque la reputación sea alta.

## 9. Eventos (v0.1)

Tres eventos con elección:

- **Proveedor con retraso**: pagar más por una pieza o esperar y arriesgar el plazo.
- **Cliente con prisa**: cobrar más por prioridad o mantener el precio y ganar reputación.
- **Apagón**: comprar un generador, cerrar antes o reparar a oscuras con riesgo.

Los eventos no deben castigar sin información: siempre muestran el coste y el riesgo antes de elegir.

## 10. Meta-progresión

- Al terminar la run, se desbloquea **una** mejora persistente (herramienta o página de manual).
- La v0.1 solo valida el guardado y la sensación de progreso; el árbol completo es v0.2.
- Las mejoras persistentes no deben eliminar la tensión económica: cambian opciones, no regalan la victoria.

## 11. Controles y accesibilidad

- **Tacto/ratón**: tocar para seleccionar, arrastrar para mover, mantener para aplicar calor o fuerza.
- **Objetivos**: mínimo 48 px; sin precisión de píxel.
- **Pausa**: `Esc` o botón; el estado se guarda.
- **Color**: nunca es la única señal; los estados llevan texto e iconos.
- **Timers**: los minijuegos tienen margen; se evaluará un modo tranquilo en v0.2.
- **Textos**: frases cortas, vocabulario técnico explicado en el ticket.

## 12. Contenido de la v0.1

### Dispositivo

- Móvil ficticio de gama media, con capas: carcasa, pantalla, batería, placa y puerto de carga.

### Averías

| Avería | Síntomas | Pruebas | Pieza | Minijuego |
|---|---|---|---|---|
| Pantalla | Líneas, negro, táctil muerto | Visual, sustitución | Pantalla | Calor + despegue |
| Batería | No carga, se apaga, hinchazón | Visual, multímetro, software | Batería | Tornillos + conector |
| Puerto de carga | Carga intermitente, cable baila | Visual, multímetro | Puerto/flex | Tornillos + conector |
| Oxidación | Fallos aleatorios, corrosión | Visual, limpieza, continuidad | — | Limpieza |

### Casos

- 6-8 casos escritos a mano, con 6-8 clientes y 3 variantes de dificultad.
- Cada caso define síntomas, presupuesto, plazo, pista inicial y causa secundaria opcional.

### Herramientas y mejoras

- Pistola de calor mejorada: menos riesgo de dañar la pantalla.
- Destornillador de precisión: menos tiempo en tornillos.
- Multímetro: desbloquea la prueba de continuidad.
- Limpiador ultrasónico: mejora la limpieza de oxidación.

En v0.1 se implementan 3; la cuarta puede quedar como desbloqueo.

## 13. Condiciones de victoria y derrota

- **Victoria**: pagar el alquiler al final del día 3 con reputación > 0.
- **Derrota**: caja insuficiente para el alquiler o reputación = 0.
- **Final alternativo**: cerrar la semana con reputación alta desbloquea una página de manual y un cliente recurrente (v0.2).

## 14. Glosario

- **Ticket**: ficha del encargo.
- **Caso**: combinación curada de cliente, dispositivo, avería y variante.
- **Verbo**: acción de reparación reutilizable (calentar, despegar, atornillar, limpiar).
- **Run**: una semana de trabajo; en v0.1, 3 días.
- **Meta**: progreso que sobrevive a la run.
