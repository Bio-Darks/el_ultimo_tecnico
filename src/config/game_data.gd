class_name GameData
extends RefCounted

## Datos de contenido y balance de la v0.1.
##
## Todo el contenido vive aquí para que la lógica y la UI no mezclen reglas con
## textos. Los modelos tipados se construyen en ContentDB.

const SCHEMA_VERSION := 1

const MAX_DAYS := 3
const DAY_START_MINUTES := 9 * 60
const DAY_CLOSE_MINUTES := 19 * 60
const START_CASH := 80
const START_REPUTATION := 50
const RENT := 120
const DAILY_EXPENSES := 10
const CASES_PER_DAY := [3, 3, 2]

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
		"description": "Busca daños evidentes, suciedad y piezas hinchadas.",
		"cost": 15,
	},
	"multimeter":
	{
		"id": "multimeter",
		"name": "Multímetro",
		"description": "Mide continuidad y voltaje bajo carga.",
		"cost": 30,
	},
	"swap":
	{
		"id": "swap",
		"name": "Prueba por sustitución",
		"description": "Prueba con una pieza de banco. Es concluyente.",
		"cost": 20,
		"cash_cost": 12,
	},
}

const FAULTS := {
	"screen":
	{
		"id": "screen",
		"name": "Pantalla",
		"short": "Pantalla dañada",
		"symptoms":
		[
			"Líneas y manchas en la imagen",
			"El táctil no responde en una zona",
			"El cristal está agrietado",
		],
		"test_clues":
		{
			"visual": "La grieta cruza el panel y hay líneas en la esquina superior.",
			"multimeter": "El flex de pantalla no mantiene continuidad al moverlo.",
			"swap": "Con una pantalla de prueba, la imagen y el táctil vuelven.",
		},
		"part_id": "screen",
		"minigame": "heat_pry",
		"target": "screen",
		"hint": "El cristal está roto; el flex también está tocado.",
		"difficulty": 1,
	},
	"battery":
	{
		"id": "battery",
		"name": "Batería",
		"short": "Batería agotada",
		"symptoms":
		[
			"Se apaga al 30%",
			"La carcasa se abomba por detrás",
			"No carga o carga muy lento",
		],
		"test_clues":
		{
			"visual": "La batería está hinchada y empuja la carcasa.",
			"multimeter": "El voltaje cae en picado bajo carga.",
			"swap": "Con una batería de prueba, el equipo arranca estable.",
		},
		"part_id": "battery",
		"minigame": "screws_connector",
		"target": "battery",
		"hint": "La batería está hinchada; no la pinches.",
		"difficulty": 1,
	},
	"port":
	{
		"id": "port",
		"name": "Puerto de carga",
		"short": "Puerto de carga",
		"symptoms":
		[
			"Carga solo si mueves el cable",
			"El cable se sale solo",
			"No lo reconoce ningún cargador",
		],
		"test_clues":
		{
			"visual": "Hay pelusa compactada y una pata del conector levantada.",
			"multimeter": "La continuidad del pin de carga es intermitente.",
			"swap": "Con un flex de puerto nuevo, la carga es estable.",
		},
		"part_id": "port",
		"minigame": "screws_connector",
		"target": "charging_port",
		"hint": "El puerto está sucio y una pata está suelta.",
		"difficulty": 2,
	},
	"oxidation":
	{
		"id": "oxidation",
		"name": "Oxidación",
		"short": "Daño por líquido",
		"symptoms":
		[
			"Fallos aleatorios",
			"Se calienta sin usarlo",
			"No enciende tras una salpicadura",
		],
		"test_clues":
		{
			"visual": "Hay óxido verde en la placa y alrededor del conector.",
			"multimeter": "La continuidad de la placa se pierde en la zona húmeda.",
			"swap": "Al limpiar la zona, el consumo se estabiliza.",
		},
		"part_id": "cleaning",
		"minigame": "cleaning",
		"target": "board",
		"hint": "La placa tiene óxido; hay que limpiar sin arrancar componentes.",
		"difficulty": 3,
	},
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
		"quote": "El cable baila. Necesito cargar entre canciones.",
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
		"quote": "Solo carga si lo dejo boca abajo. Es ridículo.",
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
		"title": "Pantalla con líneas",
		"notes": "Mara necesita el móvil para trabajar esta noche.",
	},
	"c_teo_battery":
	{
		"id": "c_teo_battery",
		"client_id": "teo",
		"fault_id": "battery",
		"budget": 78,
		"difficulty": 1,
		"title": "Se apaga al 30%",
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
		"notes": "Sol revisa las fotos en el móvil antes de enviarlas.",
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
		"title": "Solo carga boca abajo",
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
		"title": "Café en la placa",
		"notes": "Bruno necesita recuperar las fotos de clase.",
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
