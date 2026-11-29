# Roadmap — El Último Técnico

## Visión

Un roguelite de reparación de equipos donde el taller es el campo de batalla: diagnosticar con información incompleta, decidir qué piezas usar y reparar con las manos. El objetivo es que cada encargo sea una pequeña historia y cada semana una run con decisiones irreversibles.

## Estado actual

- Concepto, nombre y alcance debatidos y aprobados.
- Documentación inicial y ADR en curso.
- Sin código de juego todavía.

## Hitos

### v0.1 — Rebanada jugable de 3 días (~25-30 min)

**Objetivo:** validar el bucle completo en escritorio, con una run corta y guardado.

- [x] Concepto, nombre y alcance acordados
- [x] Documentación inicial y ADR
- [ ] Scaffold de Godot 4.7.2 y estructura del proyecto
- [ ] Core puro: reloj, economía, reputación y estado de run
- [ ] Definiciones data-driven: dispositivo, averías, piezas, clientes y casos
- [ ] 4 averías: pantalla, batería, puerto de carga y oxidación
- [ ] 3 minijuegos: calor/despegue, tornillos/conector y limpieza
- [ ] 6-8 casos escritos a mano con variantes
- [ ] Diagnóstico: inspección visual, multímetro y prueba por sustitución
- [ ] Bucle diario de 3 días con 2-3 encargos por día
- [ ] Presupuesto, piezas originales/compatibles/usadas y reputación
- [ ] 3 mejoras de herramienta y 3 eventos
- [ ] UI de ticket, banco de trabajo y entrega
- [ ] Guardado y reanudación tras cada acción importante
- [ ] 1 desbloqueo persistente al terminar la run
- [ ] Pruebas del core y validación de contenido
- [ ] Verificación en escritorio con emulación táctil
- [ ] Tag `v0.1.0`

### v0.2 — Semana completa y meta-progresión

- [ ] 5 días y 45-60 minutos por run
- [ ] 10-12 casos y 5 eventos
- [ ] Más averías, piezas y herramientas
- [ ] Árbol de desbloqueos y progresión persistente
- [ ] Balanceo y opciones de accesibilidad
- [ ] Migración de guardados

### v0.3 — Android

- [ ] Export APK/AAB
- [ ] Prueba en dispositivo o emulador
- [ ] Safe areas, rendimiento y batería
- [ ] Ajustes táctiles

### v1.0 — Lanzamiento

- [ ] Más dispositivos: portátil, consola y mando
- [ ] Contenido y narrativa completos
- [ ] Audio, pulido y accesibilidad
- [ ] Documentación y licencias cerradas

## Backlog (ideas aprobadas, sin fecha)

Nada aprobado todavía. Las ideas nuevas entran primero en "Ideas en debate".

## Ideas en debate (NO implementar)

- Árbol de meta-progresión: tamaño y tipo (herramientas, manuales, clientes).
- Clientes recurrentes y pequeños arcos narrativos.
- Modo tranquilo sin temporizador o con timers ajustables.
- Desafío diario o modo endless.
- Personalización del taller.
- Más dispositivos y verbos de reparación.
- Localización a inglés.

## Descartado

- **Marcas reales** (Apple, Samsung, Sony, etc.): riesgo legal y envejecimiento. Se usan marcas ficticias.
- **3D**: no aporta al concepto y encarece arte, UI y rendimiento móvil.
- **Multijugador**: fuera de alcance; el juego es de un solo técnico.
- **Combate o acción**: el conflicto es técnico y económico, no físico.
