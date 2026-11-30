class_name GameData
extends RefCounted

## Datos de contenido y balance de la v0.1.
##
## Todo el contenido vive aquí para que la lógica y la UI no mezclen reglas con
## textos. Los modelos tipados se construyen en ContentDB.

const SCHEMA_VERSION := 2

const MAX_DAYS := 3
const DAY_START_MINUTES := 9 * 60
const DAY_CLOSE_MINUTES := 19 * 60
const START_CASH := 80
const START_REPUTATION := 50
const RENT := 120
const DAILY_EXPENSES := 10
const CASES_PER_DAY := [3, 3, 2]

## Reparación perfecta y recompensas.
const PERFECT_SCORE := 90.0
const PERFECT_TIP := 8
const STREAK_TIP := 2
const MAX_STREAK_TIP := 5
const CLAIM_PAYMENT_RATE := 0.65
const CLAIM_REPUTATION := -3

const COLORS := {
	"paper": "f4ebd8",
	"paper_light": "fbf6e8",
	"ink": "1f3a5f",
	"ink_soft": "405a78",
	"red": "c84b31",
	"green": "3f7d5a",
	"brown": "7a6450",
	"graphite": "2b2b2b",
	"line": "8a9bb0",
	"gold": "b8860b",
}

const DEVICE := {
	"id": "nova_7",
	"brand": "Nova",
	"model": "N7",
	"name": "Nova 7",
	"components":
	[
		{
			"id": "chassis",
			"label": "Carcasa",
			"rect": [180, 60, 300, 580],
			"kind": "chassis",
			"layer": 0
		},
		{
			"id": "board",
			"label": "Placa",
			"rect": [220, 150, 220, 360],
			"kind": "board",
			"layer": 1
		},
		{
			"id": "battery",
			"label": "Batería",
			"rect": [240, 300, 180, 170],
			"kind": "battery",
			"layer": 2
		},
		{
			"id": "screen",
			"label": "Pantalla",
			"rect": [190, 70, 280, 520],
			"kind": "screen",
			"layer": 3
		},
		{
			"id": "charging_port",
			"label": "Puerto de carga",
			"rect": [285, 610, 90, 26],
			"kind": "port",
			"layer": 2
		},
	],
	"screws": [[215, 115], [445, 115], [215, 585], [445, 585]],
	"connectors":
	[
		{"id": "battery_connector", "pos": [330, 295], "label": "Flex batería"},
		{"id": "screen_connector", "pos": [330, 155], "label": "Flex pantalla"},
	],
}

const TESTS := {
	"visual":
	{
		"id": "visual",
		"name": "Inspección visual",
		"description": "Mira juntas, residuos y marcas. No mide nada bajo carga.",
		"cost": 10,
	},
	"multimeter":
	{
		"id": "multimeter",
		"name": "Multímetro",
		"description": "Toma voltaje, consumo y continuidad. Los datos hay que leerlos.",
		"cost": 25,
	},
	"swap":
	{
		"id": "swap",
		"name": "Prueba por sustitución",
		"description": "Monta un módulo de banco. Aísla el fallo, pero gasta pieza y caja.",
		"cost": 30,
		"cash_cost": 18,
	},
}

## Cada prueba devuelve DATOS, no un veredicto. La resolución del caso es del
## jugador: las lecturas se solapan entre averías y solo la sustitución aísla
## un módulo por completo.
const FAULTS := {
	"screen":
	{
		"id": "screen",
		"name": "Pantalla",
		"short": "Módulo de imagen",
		"symptoms":
		[
			"La imagen parpadea o muestra líneas",
			"El táctil falla en una zona",
			"Se apaga al moverlo",
			"El cristal tiene marcas de presión",
		],
		"symptom_tags": ["se_apaga", "fallos_raros", "tactil", "imagen"],
		"expected_evidence":
		[
			"Tacto muerto solo en parte del panel",
			"Continuidad estable en el flex de imagen",
			"La sustitución devuelve imagen y tacto",
		],
		"test_data":
		{
			"visual":
			{
				"summary": "Cristal sin grieta abierta; marco con holgura mínima.",
				"readings":
				[
					{"label": "Cristal", "value": "marcas de presión, sin fisura abierta"},
					{"label": "Marco", "value": "holgura de 0,2 mm en la esquina superior"},
					{"label": "Conectores", "value": "asentados, sin residuo visible"},
					{"label": "Tornillos", "value": "sin marcas de apertura"},
				],
			},
			"multimeter":
			{
				"summary": "Alimentación estable; la respuesta táctil es irregular.",
				"readings":
				[
					{"label": "Batería en reposo", "value": "4,11 V"},
					{"label": "Consumo en reposo", "value": "0,07 A"},
					{"label": "Pico de arranque", "value": "0,84 A"},
					{"label": "Continuidad flex de imagen", "value": "0,4 Ω estable"},
					{"label": "Táctil", "value": "3 de 4 zonas responden"},
				],
			},
			"swap":
			{
				"summary": "La sustitución aísla el módulo de imagen.",
				"readings":
				[
					{"label": "Módulo de banco", "value": "imagen limpia; táctil 4/4"},
					{"label": "Módulo original", "value": "líneas y zona muerta"},
				],
			},
		},
		"part_id": "screen",
		"minigame": "heat_pry",
		"target": "screen",
		"hint": "El módulo de imagen tiene marcas; el flex no muestra daño.",
		"difficulty": 1,
	},
	"battery":
	{
		"id": "battery",
		"name": "Batería",
		"short": "Célula de alimentación",
		"symptoms":
		[
			"No carga o carga muy lento",
			"Se apaga con carga restante",
			"Se calienta al usarlo",
			"La carcasa se abre por un lateral",
		],
		"symptom_tags": ["no_carga", "se_apaga", "calor", "carga_lenta"],
		"expected_evidence":
		[
			"Caída de tensión bajo carga",
			"Consumo alto al arrancar",
			"La sustitución estabiliza el arranque",
		],
		"test_data":
		{
			"visual":
			{
				"summary": "Carcasa con holgura; no hay residuos visibles.",
				"readings":
				[
					{"label": "Carcasa", "value": "holgura de 0,4 mm en el lateral derecho"},
					{"label": "Tornillos", "value": "sin marcas de apertura"},
					{"label": "Puerto", "value": "limpio, sin pelusa"},
					{"label": "Marco", "value": "sin residuo bajo el borde"},
				],
			},
			"multimeter":
			{
				"summary": "La tensión cae al pedir carga; el resto de líneas se mantiene.",
				"readings":
				[
					{"label": "Tensión en reposo", "value": "4,06 V"},
					{"label": "Tensión bajo carga", "value": "2,94 V (caída de 1,12 V)"},
					{"label": "Consumo en arranque", "value": "0,52 A"},
					{"label": "Continuidad pin de carga", "value": "0,3 Ω"},
					{"label": "Temperatura de la célula", "value": "34 °C"},
				],
			},
			"swap":
			{
				"summary": "La sustitución aísla la célula de alimentación.",
				"readings":
				[
					{"label": "Célula de banco", "value": "arranque estable; 4,1 V sostenidos"},
					{"label": "Célula original", "value": "cae a los 20 s de carga"},
				],
			},
		},
		"part_id": "battery",
		"minigame": "screws_connector",
		"target": "battery",
		"hint": "La célula no está a la vista; la holgura de la carcasa no basta.",
		"difficulty": 1,
	},
	"port":
	{
		"id": "port",
		"name": "Puerto de carga",
		"short": "Línea de carga",
		"symptoms":
		[
			"No carga o solo en una posición",
			"El cable se mueve o se sale",
			"Se apaga al mover el cable",
			"A veces ningún cargador lo reconoce",
		],
		"symptom_tags": ["no_carga", "se_apaga", "carga_intermitente", "calor"],
		"expected_evidence":
		[
			"Continuidad intermitente en el pin de carga",
			"Pelusa compactada o pata desplazada",
			"La sustitución estabiliza la carga",
		],
		"test_data":
		{
			"visual":
			{
				"summary": "Pelusa compactada en la boca del puerto; placa sin residuo.",
				"readings":
				[
					{"label": "Puerto", "value": "pelusa compactada en el fondo"},
					{"label": "Pata 4", "value": "desplazada 0,2 mm hacia fuera"},
					{"label": "Placa", "value": "sin residuo visible"},
					{"label": "Marco", "value": "sin holgura"},
				],
			},
			"multimeter":
			{
				"summary": "La continuidad del pin de carga baila al mover el cable.",
				"readings":
				[
					{"label": "Continuidad VBUS", "value": "0,2 Ω a 9 Ω al mover el cable"},
					{"label": "Tensión en reposo", "value": "4,09 V"},
					{"label": "Corriente de carga", "value": "0,46 A"},
					{"label": "Tensión bajo carga", "value": "3,94 V"},
					{"label": "Táctil", "value": "4 de 4 zonas responden"},
				],
			},
			"swap":
			{
				"summary": "La sustitución aísla la línea de carga.",
				"readings":
				[
					{"label": "Flex de puerto de banco", "value": "carga estable; 4,9 V"},
					{"label": "Flex original", "value": "cortes al menor movimiento"},
				],
			},
		},
		"part_id": "port",
		"minigame": "screws_connector",
		"target": "charging_port",
		"hint": "El puerto está sucio; la pata desplazada no explica todo.",
		"difficulty": 2,
	},
	"oxidation":
	{
		"id": "oxidation",
		"name": "Oxidación",
		"short": "Daño por líquido",
		"symptoms":
		[
			"Fallos aleatorios y reinicios",
			"Se apaga sin patrón",
			"No carga tras un líquido",
			"Se calienta en reposo",
		],
		"symptom_tags": ["fallos_raros", "se_apaga", "no_carga", "calor"],
		"expected_evidence":
		[
			"Consumo alto en reposo",
			"Continuidad inestable en masa",
			"Residuos bajo el blindaje",
		],
		"test_data":
		{
			"visual":
			{
				"summary": "Residuo blanquecino bajo el blindaje; tornillos con marca de líquido.",
				"readings":
				[
					{"label": "Placa", "value": "residuo blanquecino bajo el blindaje"},
					{"label": "Conector de batería", "value": "verdín incipiente en dos pines"},
					{"label": "Tornillos", "value": "marcas de líquido seco"},
					{"label": "Pantalla", "value": "sin fisuras ni marcas de presión"},
				],
			},
			"multimeter":
			{
				"summary": "Consumo alto en reposo y masa inestable.",
				"readings":
				[
					{"label": "Continuidad de masa", "value": "12 Ω, oscila al presionar"},
					{"label": "Tensión en reposo", "value": "3,97 V"},
					{"label": "Consumo en reposo", "value": "0,31 A (alto)"},
					{"label": "Tensión bajo carga", "value": "3,71 V"},
					{"label": "Temperatura de placa", "value": "42 °C"},
				],
			},
			"swap":
			{
				"summary": "La limpieza de la zona aísla el daño por líquido.",
				"readings":
				[
					{"label": "Tras limpiar la zona", "value": "consumo 0,08 A; masa 0,3 Ω"},
					{"label": "Sin limpiar", "value": "consumo 0,31 A; masa inestable"},
				],
			},
		},
		"part_id": "cleaning",
		"minigame": "cleaning",
		"target": "board",
		"hint": "Hay residuo bajo el blindaje; limpiar sin arrancar componentes.",
		"difficulty": 3,
	},
}

## Frases de reseña por estrellas. La UI las usa para dar feedback tras entregar.
const REVIEW_LINES := {
	5:
	[
		"Impecable. Se nota la mano de un técnico de verdad.",
		"Rápido, limpio y sin excusas. Vuelvo seguro.",
		"No ha quedado ni una marca. Gracias.",
	],
	4:
	[
		"Bien. Un poco más de prisa y sería perfecto.",
		"Funciona fino. Me fío del taller.",
		"Contento, aunque he esperado más de lo que quería.",
	],
	3:
	[
		"Funciona. Suficiente por hoy.",
		"Está bien, pero no me ha convencido del todo.",
		"Arreglado. Veremos cuánto dura.",
	],
	2:
	[
		"Funciona, pero me ha costado confiar.",
		"Ha vuelto con la misma manía. No me gusta.",
		"Me lo llevo, aunque no me fío.",
	],
	1:
	[
		"Volvió a fallar. No recomiendo el taller.",
		"Pagué y sigo con el problema. Vergonzoso.",
		"Me ha costado más el taller que el móvil.",
	],
}

const PARTS := {
	"screen":
	{
		"original":
		{
			"id": "screen_original",
			"part_id": "screen",
			"quality": "original",
			"name": "Pantalla original",
			"cost": 55,
			"reliability": 0.98,
		},
		"compatible":
		{
			"id": "screen_compatible",
			"part_id": "screen",
			"quality": "compatible",
			"name": "Pantalla compatible",
			"cost": 32,
			"reliability": 0.86,
		},
		"used":
		{
			"id": "screen_used",
			"part_id": "screen",
			"quality": "used",
			"name": "Pantalla usada",
			"cost": 18,
			"reliability": 0.62,
		},
	},
	"battery":
	{
		"original":
		{
			"id": "battery_original",
			"part_id": "battery",
			"quality": "original",
			"name": "Batería original",
			"cost": 42,
			"reliability": 0.98,
		},
		"compatible":
		{
			"id": "battery_compatible",
			"part_id": "battery",
			"quality": "compatible",
			"name": "Batería compatible",
			"cost": 26,
			"reliability": 0.86,
		},
		"used":
		{
			"id": "battery_used",
			"part_id": "battery",
			"quality": "used",
			"name": "Batería usada",
			"cost": 14,
			"reliability": 0.60,
		},
	},
	"port":
	{
		"original":
		{
			"id": "port_original",
			"part_id": "port",
			"quality": "original",
			"name": "Puerto original",
			"cost": 30,
			"reliability": 0.98,
		},
		"compatible":
		{
			"id": "port_compatible",
			"part_id": "port",
			"quality": "compatible",
			"name": "Puerto compatible",
			"cost": 18,
			"reliability": 0.85,
		},
		"used":
		{
			"id": "port_used",
			"part_id": "port",
			"quality": "used",
			"name": "Puerto usado",
			"cost": 10,
			"reliability": 0.60,
		},
	},
	"cleaning":
	{
		"standard":
		{
			"id": "cleaning_kit",
			"part_id": "cleaning",
			"quality": "standard",
			"name": "Kit de limpieza",
			"cost": 12,
			"reliability": 0.95,
		},
	},
}

const CLIENTS := {
	"mara":
	{
		"id": "mara",
		"name": "Mara",
		"tag": "reparto nocturno",
		"quote": "Si no lo arreglas, mañana no curro.",
		"initials": "M",
		"color": "c84b31",
	},
	"teo":
	{
		"id": "teo",
		"name": "Teo",
		"tag": "estudiante",
		"quote": "Se apaga justo cuando estoy entregando el trabajo.",
		"initials": "T",
		"color": "3f7d5a",
	},
	"nina":
	{
		"id": "nina",
		"name": "Nina",
		"tag": "técnica de sonido",
		"quote": "A veces carga, a veces no. Necesito cargar entre canciones.",
		"initials": "N",
		"color": "b8860b",
	},
	"rafa":
	{
		"id": "rafa",
		"name": "Rafa",
		"tag": "pescadero",
		"quote": "Se mojó en el mostrador. No huele bien.",
		"initials": "R",
		"color": "405a78",
	},
	"sol":
	{
		"id": "sol",
		"name": "Sol",
		"tag": "fotógrafa",
		"quote": "La pantalla tiene una raya justo donde miro.",
		"initials": "S",
		"color": "c84b31",
	},
	"ivo":
	{
		"id": "ivo",
		"name": "Ivo",
		"tag": "mensajero",
		"quote": "Necesito el móvil entero para la ruta de mañana.",
		"initials": "I",
		"color": "3f7d5a",
	},
	"lua":
	{
		"id": "lua",
		"name": "Lúa",
		"tag": "música",
		"quote": "A veces no carga aunque lo enchufe. Es ridículo.",
		"initials": "L",
		"color": "b8860b",
	},
	"bruno":
	{
		"id": "bruno",
		"name": "Bruno",
		"tag": "profesor",
		"quote": "Le cayó café encima. Ahora hace cosas raras.",
		"initials": "B",
		"color": "405a78",
	},
}

const CASES := {
	"c_mara_screen":
	{
		"id": "c_mara_screen",
		"client_id": "mara",
		"fault_id": "screen",
		"budget": 85,
		"difficulty": 1,
		"title": "Líneas en la imagen",
		"notes": "Mara necesita el móvil para trabajar esta noche.",
	},
	"c_teo_battery":
	{
		"id": "c_teo_battery",
		"client_id": "teo",
		"fault_id": "battery",
		"budget": 78,
		"difficulty": 1,
		"title": "Se apaga sin avisar",
		"notes": "Teo entrega un trabajo mañana a primera hora.",
	},
	"c_nina_port":
	{
		"id": "c_nina_port",
		"client_id": "nina",
		"fault_id": "port",
		"budget": 72,
		"difficulty": 1,
		"title": "Carga intermitente",
		"notes": "Nina carga el móvil entre canciones.",
	},
	"c_sol_screen":
	{
		"id": "c_sol_screen",
		"client_id": "sol",
		"fault_id": "screen",
		"budget": 105,
		"difficulty": 2,
		"title": "Una raya en la foto",
		"notes": "Sol revisa las fotos en el móvil antes de enviarlas. Ya ha vuelto una vez.",
		"demanding": true,
	},
	"c_ivo_battery":
	{
		"id": "c_ivo_battery",
		"client_id": "ivo",
		"fault_id": "battery",
		"budget": 88,
		"difficulty": 2,
		"title": "La ruta se corta",
		"notes": "Ivo no puede permitirse quedarse sin batería a mitad de reparto.",
	},
	"c_lua_port":
	{
		"id": "c_lua_port",
		"client_id": "lua",
		"fault_id": "port",
		"budget": 82,
		"difficulty": 2,
		"title": "Carga cuando quiere",
		"notes": "Lúa graba por la noche y necesita el móvil estable.",
	},
	"c_rafa_oxidation":
	{
		"id": "c_rafa_oxidation",
		"client_id": "rafa",
		"fault_id": "oxidation",
		"budget": 100,
		"difficulty": 2,
		"title": "Se mojó en el mostrador",
		"notes": "Rafa lo secó con un trapo. No fue suficiente.",
	},
	"c_bruno_oxidation":
	{
		"id": "c_bruno_oxidation",
		"client_id": "bruno",
		"fault_id": "oxidation",
		"budget": 115,
		"difficulty": 3,
		"title": "Fallos tras un café",
		"notes": "Bruno necesita recuperar las fotos de clase. Quiere garantías por escrito.",
		"demanding": true,
	},
}

const TOOLS := {
	"heat_gun":
	{
		"id": "heat_gun",
		"name": "Pistola de calor",
		"description": "Amplía la zona verde del despegue y perdona el calor de más.",
		"cost": 55,
		"effect": "heat",
		"meta": false,
	},
	"screwdriver":
	{
		"id": "screwdriver",
		"name": "Destornillador de precisión",
		"description": "Los tornillos salen con menos margen de error.",
		"cost": 50,
		"effect": "screws",
		"meta": false,
	},
	"multimeter_pro":
	{
		"id": "multimeter_pro",
		"name": "Multímetro de continuidad",
		"description": "La prueba de multímetro cuesta 15 minutos menos.",
		"cost": 45,
		"effect": "diagnosis",
		"meta": false,
	},
	"ultrasonic":
	{
		"id": "ultrasonic",
		"name": "Limpiador ultrasónico",
		"description": "La limpieza es más rápida y perdona los roces.",
		"cost": 65,
		"effect": "clean",
		"meta": true,
	},
}

const EVENTS := {
	"supplier":
	{
		"id": "supplier",
		"title": "Proveedor con retraso",
		"text": "El proveedor no trae la pantalla hasta mañana. El cliente espera.",
		"options":
		[
			{
				"label": "Pagar el envío urgente",
				"effects": {"cash": -20, "reputation": 1, "part_discount": 0.15},
				"result": "La pieza llega a tiempo. Mañana tendrás un 15% de descuento en piezas.",
			},
			{
				"label": "Esperar y disculparte",
				"effects": {"reputation": -3},
				"result": "El cliente se va mosqueado. Reputación -3.",
			},
		],
	},
	"rush":
	{
		"id": "rush",
		"title": "Cliente con prisa",
		"text":
		"Una clienta necesita el móvil para una boda. Paga el doble si lo tienes a primera hora.",
		"options":
		[
			{
				"label": "Aceptar el encargo urgente",
				"effects": {"cash": 40, "time_penalty": 60},
				"result": "Ganas $40, pero mañana abres una hora más tarde.",
			},
			{
				"label": "Mantener el horario",
				"effects": {"reputation": 1},
				"result": "La clienta lo entiende. Reputación +1.",
			},
		],
	},
	"power":
	{
		"id": "power",
		"title": "Apagón en la manzana",
		"text": "Se va la luz. El taller se queda a oscuras y el reloj corre.",
		"options":
		[
			{
				"label": "Alquilar un generador",
				"effects": {"cash": -15},
				"result": "La luz vuelve. El día sigue.",
			},
			{
				"label": "Cerrar antes y esperar",
				"effects": {"time_penalty": 60},
				"result": "Pierdes una hora mañana, pero no gastas.",
			},
		],
	},
}
