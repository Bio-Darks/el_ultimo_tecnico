class_name GameData
extends RefCounted

## Datos de contenido y balance de la v0.1.
##
## Todo el contenido vive aquí para que la lógica y la UI no mezclen reglas con
## textos. Los modelos tipados se construyen en ContentDB.

const SCHEMA_VERSION := 3

const MAX_DAYS := 3
const CAMPAIGN_WEEKS := 4
const DAY_START_MINUTES := 9 * 60
const DAY_CLOSE_MINUTES := 19 * 60
const START_CASH := 80
const START_REPUTATION := 50
const RENT := 120
const RENT_PER_WEEK := 15
const DAILY_EXPENSES := 10
const CASES_PER_DAY := [3, 3, 3]

## Reparación perfecta y recompensas.
const PERFECT_SCORE := 85.0
const PERFECT_TIP := 8
const STREAK_TIP := 2
const MAX_STREAK_TIP := 5
const CLAIM_PAYMENT_RATE := 0.65
const CLAIM_REPUTATION := -3

## Planificación de la reparación.
const INSPECT_COST := 10
const CALM_COST := 10
const CALM_CASH := 5
const CALM_RESTORE := 35
const COMPLICATION_BASE_CHANCE := 0.18
const COMPLICATION_INCOMPLETE_BONUS := 0.10
const COMPLICATION_DEMANDING_BONUS := 0.05
const COMPLICATION_RIVAL_BONUS := 0.12
const AGENDA_REJECTIONS := 1

## Paciencia de los clientes. No es tiempo real: se gasta por acción.
const PATIENCE_DEFAULT := 100
const PATIENCE_DRAIN := {
	"visual": 10,
	"multimeter": 10,
	"swap": 15,
	"diagnosis": 5,
	"wrong_guess": 25,
	"inspect": 8,
	"route": 5,
	"part": 5,
	"repair": 12,
	"recording_forbidden": 15,
}
const PATIENCE_ARCHETYPE_MULT := {
	"dramatic": 1.4,
	"influencer": 1.05,
	"rival": 0.8,
}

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
		{
			"id": "speaker",
			"label": "Altavoz",
			"rect": [270, 470, 110, 45],
			"kind": "speaker",
			"layer": 2
		},
		{
			"id": "camera",
			"label": "Cámara",
			"rect": [230, 110, 85, 75],
			"kind": "camera",
			"layer": 2
		},
		{
			"id": "button",
			"label": "Botón de encendido",
			"rect": [430, 275, 24, 70],
			"kind": "button",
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
		"complication_hint": "Un crujido al mover el marco: el flex podría estar tocado.",
		"complications":
		[
			{
				"id": "screen_flex",
				"name": "Flex tocado",
				"hint": "El flex de imagen cruje al levantar el marco.",
				"text":
				"El flex de imagen está agrietado bajo el marco. Hay que tratarlo con cuidado.",
				"extra_time": 10,
				"difficulty": 0.12,
				"risk": 0.08,
			},
		],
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
		"complication_hint": "La tapa no cierra del todo: la célula podría estar hinchada.",
		"complications":
		[
			{
				"id": "battery_swollen",
				"name": "Célula hinchada",
				"hint": "La célula presiona la tapa desde dentro.",
				"text": "La célula está hinchada. Hay que despresurizar antes de sacarla.",
				"extra_time": 10,
				"difficulty": 0.14,
				"risk": 0.12,
			},
		],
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
		"complication_hint": "La pata 4 se mueve al apoyar el cable: podría estar levantada.",
		"complications":
		[
			{
				"id": "port_pad",
				"name": "Pata levantada",
				"hint": "La pata 4 se mueve al apoyar el cable.",
				"text": "Una pata del puerto está levantada. Limpiar no basta: hay que resoldarla.",
				"extra_time": 15,
				"difficulty": 0.15,
				"risk": 0.12,
			},
		],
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
		"complication_hint": "Huele a líquido viejo: podría haber corrosión bajo el blindaje.",
		"complications":
		[
			{
				"id": "oxidation_under",
				"name": "Corrosión bajo el blindaje",
				"hint": "El olor y el verdín apuntan debajo del blindaje.",
				"text": "Hay corrosión bajo el blindaje. Limpiar solo la superficie no basta.",
				"extra_time": 15,
				"difficulty": 0.14,
				"risk": 0.10,
			},
		],
		"difficulty": 3,
	},
	"speaker":
	{
		"id": "speaker",
		"name": "Altavoz",
		"short": "Rejilla y contactos",
		"symptoms":
		[
			"No suena o suena muy bajo",
			"Crujidos al subir el volumen",
			"El audio se corta al moverlo",
			"La rejilla está obstruida",
		],
		"symptom_tags": ["sin_audio", "crujido", "se_apaga", "calor"],
		"expected_evidence":
		[
			"Rejilla con pelusa compactada",
			"Impedancia inestable al presionar",
			"La limpieza devuelve el audio",
		],
		"test_data":
		{
			"visual":
			{
				"summary": "Rejilla con pelusa compactada; membrana sin desgarro visible.",
				"readings":
				[
					{"label": "Rejilla", "value": "pelusa compactada en el 60%"},
					{"label": "Membrana", "value": "sin desgarro visible"},
					{"label": "Contactos", "value": "ligeramente oscurecidos"},
					{"label": "Tornillos", "value": "sin marcas de apertura"},
				],
			},
			"multimeter":
			{
				"summary": "La impedancia del módulo baila al presionar la rejilla.",
				"readings":
				[
					{"label": "Impedancia", "value": "7,8 Ω / 13 Ω al presionar"},
					{"label": "Continuidad flex", "value": "0,4 Ω estable"},
					{"label": "Consumo en reposo", "value": "0,09 A"},
					{"label": "Tensión en reposo", "value": "4,08 V"},
					{"label": "Audio a 70%", "value": "cortes intermitentes"},
				],
			},
			"swap":
			{
				"summary": "El módulo de banco devuelve audio limpio.",
				"readings":
				[
					{"label": "Módulo de banco", "value": "audio limpio; 8,0 Ω"},
					{"label": "Módulo original", "value": "crujido y corte al 70%"},
				],
			},
		},
		"part_id": "speaker",
		"minigame": "cleaning",
		"target": "speaker",
		"hint": "La rejilla está sucia; el flex del altavoz no muestra daño.",
		"complication_hint": "La rejilla vibra al subir el volumen: el módulo podría estar suelto.",
		"complications":
		[
			{
				"id": "speaker_coil",
				"name": "Bobina suelta",
				"hint": "El módulo se mueve dentro de su alojamiento.",
				"text": "La bobina del altavoz está suelta; hay que asentarla antes de limpiar.",
				"extra_time": 10,
				"difficulty": 0.12,
				"risk": 0.10,
			},
		],
		"difficulty": 2,
	},
	"camera":
	{
		"id": "camera",
		"name": "Cámara",
		"short": "Módulo de imagen",
		"symptoms":
		[
			"Las fotos salen borrosas",
			"La cámara no enfoca",
			"A veces la imagen se queda negra",
			"El módulo tiene polvo o un arañazo",
		],
		"symptom_tags": ["imagen", "fallos_raros", "se_apaga", "calor"],
		"expected_evidence":
		[
			"Lente con polvo o microarañazo",
			"Consumo alto al abrir la cámara",
			"El módulo de banco enfoca",
		],
		"test_data":
		{
			"visual":
			{
				"summary": "Lente con polvo y un microarañazo; módulo asentado.",
				"readings":
				[
					{"label": "Lente", "value": "polvo y microarañazo"},
					{"label": "Módulo", "value": "asentado, sin holgura"},
					{"label": "Flex", "value": "sin pliegues visibles"},
					{"label": "Tornillos", "value": "sin marcas"},
				],
			},
			"multimeter":
			{
				"summary": "El módulo consume de más y no estabiliza el enfoque.",
				"readings":
				[
					{"label": "Consumo del módulo", "value": "0,18 A"},
					{"label": "Continuidad flex", "value": "0,3 Ω"},
					{"label": "Tensión en reposo", "value": "4,05 V"},
					{"label": "Enfoque", "value": "no estabiliza"},
					{"label": "Temperatura del módulo", "value": "31 °C"},
				],
			},
			"swap":
			{
				"summary": "El módulo de banco enfoca de forma estable.",
				"readings":
				[
					{"label": "Módulo de banco", "value": "enfoque estable; 0,08 A"},
					{"label": "Módulo original", "value": "imagen borrosa y negra a ratos"},
				],
			},
		},
		"part_id": "camera",
		"minigame": "screws_connector",
		"target": "camera",
		"hint": "La lente está sucia; el módulo parece asentado.",
		"complication_hint": "El flex de cámara cruje al abrir la tapa: podría estar doblado.",
		"complications":
		[
			{
				"id": "camera_flex",
				"name": "Flex de cámara doblado",
				"hint": "El flex no queda plano al levantar el módulo.",
				"text": "El flex de cámara tiene un doblez; hay que enderezarlo o sustituirlo.",
				"extra_time": 10,
				"difficulty": 0.13,
				"risk": 0.10,
			},
		],
		"difficulty": 2,
	},
	"button":
	{
		"id": "button",
		"name": "Botón de encendido",
		"short": "Flex y contacto",
		"symptoms":
		[
			"El botón se queda hundido",
			"Hay que pulsar muy fuerte",
			"El móvil se enciende solo",
			"El botón no hace clic",
		],
		"symptom_tags": ["boton", "se_apaga", "fallos_raros"],
		"expected_evidence":
		[
			"Recorrido del botón duro, sin clic",
			"Continuidad intermitente al pulsar",
			"El flex de banco devuelve el clic",
		],
		"test_data":
		{
			"visual":
			{
				"summary": "Botón con recorrido duro; flex con marca de doblez.",
				"readings":
				[
					{"label": "Botón", "value": "recorrido duro, sin clic"},
					{"label": "Flex", "value": "marca de doblez junto al contacto"},
					{"label": "Contactos", "value": "oscurecidos"},
					{"label": "Carcasa", "value": "sin holgura"},
				],
			},
			"multimeter":
			{
				"summary": "La continuidad del botón se abre al pulsar.",
				"readings":
				[
					{"label": "Continuidad botón", "value": "12 Ω / abierto al pulsar"},
					{"label": "Tensión en reposo", "value": "4,07 V"},
					{"label": "Consumo en reposo", "value": "0,06 A"},
					{"label": "Pulsos", "value": "intermitentes"},
				],
			},
			"swap":
			{
				"summary": "El flex de banco recupera el clic y el arranque.",
				"readings":
				[
					{"label": "Flex de banco", "value": "clic correcto; arranque estable"},
					{"label": "Flex original", "value": "no responde al pulsar"},
				],
			},
		},
		"part_id": "button",
		"minigame": "screws_connector",
		"target": "button",
		"hint": "El botón está duro; el flex tiene una marca de doblez.",
		"complication_hint": "El botón no vuelve solo: el muelle puede estar vencido.",
		"complications":
		[
			{
				"id": "button_flex",
				"name": "Flex doblado",
				"hint": "El flex no recupera su posición al soltar.",
				"text": "El flex del botón está doblado; hay que asentarlo con cuidado.",
				"extra_time": 8,
				"difficulty": 0.12,
				"risk": 0.10,
			},
		],
		"difficulty": 1,
	},
	"solder":
	{
		"id": "solder",
		"name": "Soldadura fría",
		"short": "Pad y componente",
		"symptoms":
		[
			"Fallos intermitentes al moverlo",
			"Se apaga sin patrón",
			"El componente se levanta al flexionar",
			"La soldadura se ve opaca",
		],
		"symptom_tags": ["fallos_raros", "se_apaga", "calor"],
		"expected_evidence":
		[
			"Pad con soldadura opaca y grieta",
			"Continuidad inestable al flexionar",
			"La placa de banco es estable",
		],
		"test_data":
		{
			"visual":
			{
				"summary": "Pad con soldadura opaca y una grieta fina junto al componente.",
				"readings":
				[
					{"label": "Pad", "value": "soldadura opaca con grieta fina"},
					{"label": "Componente", "value": "ligeramente levantado"},
					{"label": "Blindaje", "value": "sin residuo"},
					{"label": "Tornillos", "value": "sin marcas"},
				],
			},
			"multimeter":
			{
				"summary": "La continuidad del pad se abre al flexionar la placa.",
				"readings":
				[
					{"label": "Continuidad del pad", "value": "0,2 Ω / 8 Ω al flexionar"},
					{"label": "Tensión en reposo", "value": "4,03 V"},
					{"label": "Consumo en reposo", "value": "0,12 A"},
					{"label": "Reinicios", "value": "3 en 5 minutos"},
				],
			},
			"swap":
			{
				"summary": "La placa de banco es estable; la original falla al flexionar.",
				"readings":
				[
					{"label": "Placa de banco", "value": "estable; 0,08 A"},
					{"label": "Placa original", "value": "falla al flexionar"},
				],
			},
		},
		"part_id": "solder",
		"minigame": "solder_joint",
		"target": "board",
		"hint": "La soldadura está opaca; el componente se levanta al flexionar.",
		"complication_hint": "El pad cruje al presionar: puede haber una grieta bajo el estaño.",
		"complications":
		[
			{
				"id": "solder_crack",
				"name": "Grieta en el pad",
				"hint": "El pad se mueve al presionar con la punta.",
				"text": "Hay una grieta bajo el estaño; resoldar no basta sin limpiar el pad.",
				"extra_time": 12,
				"difficulty": 0.15,
				"risk": 0.12,
			},
		],
		"difficulty": 3,
	},
}

## Rutas de reparación: cada avería ofrece varias soluciones con coste,
## tiempo, riesgo y precisión distintos. `precision` positiva estrecha las
## tolerancias del minijuego; negativa las ensancha.
const REPAIR_ROUTES := {
	"screen":
	[
		{
			"id": "heat",
			"name": "Calor y púa",
			"description": "Ruta clásica: pistola de calor y púa. Barata, pero el flex sufre.",
			"cost": 0,
			"time": 30,
			"difficulty": 0.0,
			"risk": 0.10,
			"precision": 0.0,
			"requires_upgrade": "",
			"minigame": "heat_pry",
		},
		{
			"id": "solvent",
			"name": "Disolvente",
			"description": "Disuelve el adhesivo sin calor. Más lento, pero no deforma el marco.",
			"cost": 6,
			"time": 38,
			"difficulty": 0.06,
			"risk": 0.05,
			"precision": 0.08,
			"requires_upgrade": "",
			"minigame": "heat_pry",
		},
		{
			"id": "pro_heat",
			"name": "Estación de calor",
			"description": "Calor controlado por zona. Rápido y limpio; cuesta alquilarla.",
			"cost": 14,
			"time": 26,
			"difficulty": -0.08,
			"risk": 0.03,
			"precision": -0.05,
			"requires_upgrade": "",
			"minigame": "heat_pry",
		},
	],
	"battery":
	[
		{
			"id": "careful",
			"name": "Desconexión cuidadosa",
			"description": "Sigue el flex y libera la célula sin forzar. La ruta segura.",
			"cost": 0,
			"time": 30,
			"difficulty": 0.0,
			"risk": 0.08,
			"precision": 0.0,
			"requires_upgrade": "",
			"minigame": "screws_connector",
		},
		{
			"id": "pry",
			"name": "Palanca rápida",
			"description":
			"Mete la púa y saca la célula. Rápido; si está hinchada, puedes perforarla.",
			"cost": 0,
			"time": 20,
			"difficulty": 0.10,
			"risk": 0.26,
			"precision": 0.08,
			"requires_upgrade": "",
			"minigame": "screws_connector",
		},
		{
			"id": "bracket",
			"name": "Soporte nuevo",
			"description":
			"Sustituye el soporte y la célula. Cuesta, pero elimina el riesgo de pinchazo.",
			"cost": 12,
			"time": 34,
			"difficulty": -0.06,
			"risk": 0.03,
			"precision": -0.04,
			"requires_upgrade": "",
			"minigame": "screws_connector",
		},
	],
	"port":
	[
		{
			"id": "clean",
			"name": "Limpiar y reasentar",
			"description": "Limpia la pelusa y reasienta el flex. Barato; a veces vuelve.",
			"cost": 0,
			"time": 24,
			"difficulty": 0.08,
			"risk": 0.22,
			"precision": 0.06,
			"requires_upgrade": "",
			"minigame": "screws_connector",
		},
		{
			"id": "resolder",
			"name": "Resoldar pata",
			"description": "Suelda la pata levantada. Necesita la estación de soldadura.",
			"cost": 8,
			"time": 34,
			"difficulty": 0.05,
			"risk": 0.10,
			"precision": 0.04,
			"requires_upgrade": "soldering_station",
			"minigame": "screws_connector",
		},
		{
			"id": "replace",
			"name": "Sustituir puerto",
			"description": "Cambia el flex completo. Caro, pero estable.",
			"cost": 18,
			"time": 30,
			"difficulty": -0.08,
			"risk": 0.03,
			"precision": -0.04,
			"requires_upgrade": "",
			"minigame": "screws_connector",
		},
	],
	"oxidation":
	[
		{
			"id": "surface",
			"name": "Limpieza superficial",
			"description": "Retira el verdín visible. Rápido; la corrosión puede seguir debajo.",
			"cost": 0,
			"time": 24,
			"difficulty": 0.0,
			"risk": 0.28,
			"precision": 0.0,
			"requires_upgrade": "",
			"minigame": "cleaning",
		},
		{
			"id": "deep",
			"name": "Limpieza profunda",
			"description":
			"Desmonta el blindaje, limpia y seca. Más lento y caro; mucho más fiable.",
			"cost": 12,
			"time": 40,
			"difficulty": 0.06,
			"risk": 0.10,
			"precision": 0.06,
			"requires_upgrade": "",
			"minigame": "cleaning",
		},
		{
			"id": "board",
			"name": "Sustituir placa",
			"description": "Cambia la placa dañada. La opción definitiva si el cliente paga.",
			"cost": 35,
			"time": 44,
			"difficulty": -0.06,
			"risk": 0.02,
			"precision": -0.05,
			"requires_upgrade": "",
			"minigame": "cleaning",
		},
	],
	"speaker":
	[
		{
			"id": "clean",
			"name": "Limpiar rejilla",
			"description": "Retira pelusa y verdín del altavoz. Barato; puede volver el crujido.",
			"cost": 0,
			"time": 20,
			"difficulty": 0.04,
			"risk": 0.18,
			"precision": 0.0,
			"requires_upgrade": "",
			"minigame": "cleaning",
		},
		{
			"id": "contacts",
			"name": "Limpiar contactos",
			"description":
			"Desmonta la rejilla y limpia los contactos del flex. Más lento y seguro.",
			"cost": 6,
			"time": 30,
			"difficulty": 0.06,
			"risk": 0.10,
			"precision": 0.06,
			"requires_upgrade": "",
			"minigame": "cleaning",
		},
		{
			"id": "replace",
			"name": "Cambiar módulo",
			"description": "Sustituye el altavoz completo. Caro, pero estable.",
			"cost": 20,
			"time": 30,
			"difficulty": -0.06,
			"risk": 0.03,
			"precision": -0.04,
			"requires_upgrade": "",
			"minigame": "screws_connector",
		},
	],
	"camera":
	[
		{
			"id": "clean_lens",
			"name": "Limpiar lente",
			"description":
			"Pule la lente y limpia el módulo. Rápido; un arañazo profundo no se va.",
			"cost": 0,
			"time": 20,
			"difficulty": 0.05,
			"risk": 0.20,
			"precision": 0.02,
			"requires_upgrade": "",
			"minigame": "cleaning",
		},
		{
			"id": "reseat",
			"name": "Reasentar módulo",
			"description": "Desconecta, limpia y vuelve a asentar el flex de cámara.",
			"cost": 8,
			"time": 30,
			"difficulty": 0.05,
			"risk": 0.10,
			"precision": 0.04,
			"requires_upgrade": "",
			"minigame": "screws_connector",
		},
		{
			"id": "replace",
			"name": "Cambiar cámara",
			"description": "Sustituye el módulo completo. Caro, pero recupera el enfoque.",
			"cost": 24,
			"time": 30,
			"difficulty": -0.06,
			"risk": 0.03,
			"precision": -0.04,
			"requires_upgrade": "",
			"minigame": "screws_connector",
		},
	],
	"button":
	[
		{
			"id": "clean",
			"name": "Limpiar contacto",
			"description": "Limpia el contacto y el muelle. Barato; el flex doblado puede volver.",
			"cost": 0,
			"time": 20,
			"difficulty": 0.04,
			"risk": 0.22,
			"precision": 0.0,
			"requires_upgrade": "",
			"minigame": "cleaning",
		},
		{
			"id": "flex",
			"name": "Reasentar flex",
			"description": "Desmonta el botón y asienta el flex con cuidado.",
			"cost": 6,
			"time": 28,
			"difficulty": 0.05,
			"risk": 0.10,
			"precision": 0.04,
			"requires_upgrade": "",
			"minigame": "screws_connector",
		},
		{
			"id": "replace",
			"name": "Cambiar flex",
			"description": "Sustituye el flex del botón. Caro, pero recupera el clic.",
			"cost": 18,
			"time": 28,
			"difficulty": -0.05,
			"risk": 0.03,
			"precision": -0.04,
			"requires_upgrade": "",
			"minigame": "screws_connector",
		},
	],
	"solder":
	[
		{
			"id": "reflow",
			"name": "Reflow",
			"description":
			"Calienta el pad y vuelve a fundir el estaño. Barato; si hay grieta, vuelve.",
			"cost": 0,
			"time": 25,
			"difficulty": 0.04,
			"risk": 0.14,
			"precision": 0.0,
			"requires_upgrade": "",
			"minigame": "solder_joint",
		},
		{
			"id": "wire",
			"name": "Estaño nuevo",
			"description": "Limpia el pad, añade estaño y suelda el componente. Necesita pulso.",
			"cost": 4,
			"time": 35,
			"difficulty": 0.06,
			"risk": 0.08,
			"precision": 0.06,
			"requires_upgrade": "",
			"minigame": "solder_joint",
		},
		{
			"id": "board",
			"name": "Cambiar placa",
			"description": "Sustituye la placa. La opción definitiva si el cliente paga.",
			"cost": 35,
			"time": 44,
			"difficulty": -0.06,
			"risk": 0.02,
			"precision": -0.05,
			"requires_upgrade": "",
			"minigame": "screws_connector",
		},
	],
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
	"speaker":
	{
		"original":
		{
			"id": "speaker_original",
			"part_id": "speaker",
			"quality": "original",
			"name": "Altavoz original",
			"cost": 22,
			"reliability": 0.98,
		},
		"compatible":
		{
			"id": "speaker_compatible",
			"part_id": "speaker",
			"quality": "compatible",
			"name": "Altavoz compatible",
			"cost": 14,
			"reliability": 0.86,
		},
		"used":
		{
			"id": "speaker_used",
			"part_id": "speaker",
			"quality": "used",
			"name": "Altavoz usado",
			"cost": 8,
			"reliability": 0.60,
		},
	},
	"camera":
	{
		"original":
		{
			"id": "camera_original",
			"part_id": "camera",
			"quality": "original",
			"name": "Cámara original",
			"cost": 28,
			"reliability": 0.98,
		},
		"compatible":
		{
			"id": "camera_compatible",
			"part_id": "camera",
			"quality": "compatible",
			"name": "Cámara compatible",
			"cost": 18,
			"reliability": 0.86,
		},
		"used":
		{
			"id": "camera_used",
			"part_id": "camera",
			"quality": "used",
			"name": "Cámara usada",
			"cost": 10,
			"reliability": 0.60,
		},
	},
	"button":
	{
		"original":
		{
			"id": "button_original",
			"part_id": "button",
			"quality": "original",
			"name": "Flex de botón original",
			"cost": 12,
			"reliability": 0.98,
		},
		"compatible":
		{
			"id": "button_compatible",
			"part_id": "button",
			"quality": "compatible",
			"name": "Flex de botón compatible",
			"cost": 8,
			"reliability": 0.86,
		},
		"used":
		{
			"id": "button_used",
			"part_id": "button",
			"quality": "used",
			"name": "Flex de botón usado",
			"cost": 5,
			"reliability": 0.60,
		},
	},
	"solder":
	{
		"standard":
		{
			"id": "solder_kit",
			"part_id": "solder",
			"quality": "standard",
			"name": "Kit de estaño",
			"cost": 6,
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
	"dramatico":
	{
		"id": "dramatico",
		"name": "Ceferino",
		"tag": "drama permanente",
		"quote":
		"Si no lo arreglas, me tiro al suelo aquí mismo. Y luego te denuncio por no quererme.",
		"initials": "C",
		"color": "c84b31",
		"archetype": "dramatic",
		"patience": 80,
		"calm_cost": 10,
		"tip_bonus": 4,
		"barks":
		[
			"¡Esto es una tragedia!",
			"Me estoy muriendo de espera.",
			"Mi vida entera depende de ese móvil.",
		],
	},
	"influencer":
	{
		"id": "influencer",
		"name": "Vane",
		"tag": "creadora de contenido",
		"quote": "Esto va para el canal. Si sale mal, salimos los dos.",
		"initials": "V",
		"color": "b8860b",
		"archetype": "influencer",
		"patience": 90,
		"calm_cost": 10,
		"tip_bonus": 2,
		"barks":
		[
			"Estoy grabando, ¿vale?",
			"Esto es contenido premium.",
			"Mis seguidores están esperando.",
		],
	},
	"rival":
	{
		"id": "rival",
		"name": "Gustavo",
		"tag": "técnico del barrio",
		"quote": "Yo ya lo había arreglado. Seguro que lo has tocado tú.",
		"initials": "G",
		"color": "405a78",
		"archetype": "rival",
		"patience": 80,
		"calm_cost": 10,
		"tip_bonus": 6,
		"barks":
		[
			"En mi taller esto no pasaba.",
			"Te falta oficio, chaval.",
			"Yo cobro menos y lo hago mejor.",
		],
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
	"c_dramatico_screen":
	{
		"id": "c_dramatico_screen",
		"client_id": "dramatico",
		"fault_id": "screen",
		"budget": 95,
		"difficulty": 2,
		"title": "La pantalla de mi vida",
		"notes": "Ceferino tiene una boda a las 20:00 y necesita el móvil para enseñar las fotos.",
		"demanding": true,
		"patience": 70,
	},
	"c_influencer_port":
	{
		"id": "c_influencer_port",
		"client_id": "influencer",
		"fault_id": "port",
		"budget": 90,
		"difficulty": 2,
		"title": "Carga para el directo",
		"notes": "Vane emite en directo a las 21:00. Quiere grabar la reparación.",
		"patience": 80,
	},
	"c_rival_battery":
	{
		"id": "c_rival_battery",
		"client_id": "rival",
		"fault_id": "battery",
		"budget": 105,
		"difficulty": 3,
		"title": "La batería que ya estaba arreglada",
		"notes": "Gustavo dice que él ya cambió la batería. El móvil sigue apagándose.",
		"demanding": true,
		"patience": 70,
	},
	"c_nina_speaker":
	{
		"id": "c_nina_speaker",
		"client_id": "nina",
		"fault_id": "speaker",
		"budget": 82,
		"difficulty": 2,
		"title": "No se oye nada",
		"notes": "Nina ensaya esta noche y el móvil suena a lata.",
	},
	"c_sol_camera":
	{
		"id": "c_sol_camera",
		"client_id": "sol",
		"fault_id": "camera",
		"budget": 96,
		"difficulty": 2,
		"title": "Fotos borrosas",
		"notes": "Sol tiene una entrega de fotos mañana. La cámara no enfoca.",
		"demanding": true,
	},
	"c_ivo_button":
	{
		"id": "c_ivo_button",
		"client_id": "ivo",
		"fault_id": "button",
		"budget": 76,
		"difficulty": 1,
		"title": "El botón no responde",
		"notes": "Ivo no puede encender el móvil para la ruta de mañana.",
	},
	"c_rafa_solder":
	{
		"id": "c_rafa_solder",
		"client_id": "rafa",
		"fault_id": "solder",
		"budget": 92,
		"difficulty": 3,
		"title": "Se apaga al moverlo",
		"notes":
		"Rafa lo secó con un trapo y ahora falla al flexionar. La soldadura tiene mala pinta.",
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

## Progresión de campaña. `fame` es el umbral acumulado; las mejoras se
## desbloquean solas al alcanzarlo, sin tienda ni farmeo.
const UNLOCKS := [
	{
		"id": "ultrasonic",
		"kind": "tool",
		"name": "Limpiador ultrasónico",
		"description": "La limpieza es más rápida y perdona los roces.",
		"fame": 0,
		"requires_victory": true,
	},
	{
		"id": "microscope",
		"kind": "upgrade",
		"name": "Microscopio",
		"description": "Revela la causa secundaria antes de comprar la pieza.",
		"fame": 30,
		"requires_victory": false,
	},
	{
		"id": "soldering_station",
		"kind": "upgrade",
		"name": "Estación de soldadura",
		"description": "Desbloquea la ruta de resoldar y mejora el puerto.",
		"fame": 70,
		"requires_victory": false,
	},
	{
		"id": "agenda",
		"kind": "upgrade",
		"name": "Agenda del taller",
		"description": "Ves la cola del día siguiente y puedes rechazar un encargo por día.",
		"fame": 110,
		"requires_victory": false,
	},
]

const CONTRACTS := {
	1:
	{
		"id": "w1_delivery",
		"title": "Semana de rodaje",
		"text": "Completa 3 entregas sin reclamaciones.",
		"type": "deliveries_no_claims",
		"target": 3,
		"fame": 6,
	},
	2:
	{
		"id": "w2_perfect",
		"title": "Clientes difíciles",
		"text": "Consigue 2 reparaciones perfectas en la semana.",
		"type": "perfect",
		"target": 2,
		"fame": 8,
	},
	3:
	{
		"id": "w3_cash",
		"title": "Caja de seguridad",
		"text": "Termina la semana con al menos $160 en caja.",
		"type": "cash",
		"target": 160,
		"fame": 10,
	},
	4:
	{
		"id": "w4_building",
		"title": "El contrato del edificio",
		"text": "Entrega 5 encargos y paga el alquiler.",
		"type": "deliveries_victory",
		"target": 5,
		"fame": 14,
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
	"leak":
	{
		"id": "leak",
		"title": "La gotera del 3º",
		"text":
		"Una gotera del piso de arriba cae sobre el banco. El edificio cruje como si respirara.",
		"min_week": 1,
		"options":
		[
			{
				"label": "Poner un cubo",
				"effects": {"time_penalty": 10, "flag": "building_arc"},
				"result": "El cubo aguanta. Mañana abres diez minutos más tarde.",
			},
			{
				"label": "Quejarte al vecino",
				"effects": {"reputation": -2, "flag": "building_arc"},
				"result": "El vecino te cierra la puerta en la cara. Reputación -2.",
			},
			{
				"label": "Mover el banco",
				"effects": {"cash": -25, "flag": "building_arc"},
				"result": "Mueves el banco y pierdes una tarde. La gotera sigue ahí.",
			},
		],
	},
	"carmen":
	{
		"id": "carmen",
		"title": "Doña Carmen",
		"text":
		"Doña Carmen trae un móvil que llama a un número que ya no existe. Dice que es su marido.",
		"min_week": 1,
		"options":
		[
			{
				"label": "Repararlo sin preguntar",
				"effects": {"cash": 60, "flag": "carmen_arc"},
				"result": "Cobras $60. El móvil vuelve a sonar a las 03:00.",
			},
			{
				"label": "Investigar la llamada",
				"effects": {"time_penalty": 20, "fame": 4, "flag": "carmen_arc"},
				"result": "Pierdes 20 minutos, pero encuentras una pista. Fama +4.",
			},
			{
				"label": "Rechazar el encargo",
				"effects": {"reputation": -1},
				"result": "Doña Carmen se va sin decir nada. Reputación -1.",
			},
		],
	},
	"rival_shop":
	{
		"id": "rival_shop",
		"title": "El rival abre enfrente",
		"text":
		(
			"Gustavo ha alquilado el local de enfrente. Pone precios de derribo "
			+ "y sonríe desde el escaparate."
		),
		"min_week": 2,
		"options":
		[
			{
				"label": "Igualar precios",
				"effects": {"part_discount": 0.10, "next_day_extra_case": 1, "flag": "rival_arc"},
				"result": "Ganas un cliente extra, pero el margen se estrecha.",
			},
			{
				"label": "Campaña de barrio",
				"effects": {"cash": -15, "reputation": 3, "flag": "rival_arc"},
				"result": "El barrio te defiende. Reputación +3.",
			},
			{
				"label": "Ignorarlo",
				"effects": {"next_day_extra_case": -1, "flag": "rival_arc"},
				"result": "Gustavo se queda con un encargo. Mañana hay menos cola.",
			},
		],
	},
	"ghost_ticket":
	{
		"id": "ghost_ticket",
		"title": "El ticket sin cliente",
		"text":
		(
			"Aparece un ticket en el mostrador. No hay nadie. "
			+ "El número de contacto tiene demasiados dígitos."
		),
		"min_week": 1,
		"options":
		[
			{
				"label": "Repararlo",
				"effects": {"cash": 50, "fame": 2, "flag": "ghost_arc"},
				"result": "Al día siguiente hay $50 en la caja. Nadie sabe de dónde salen.",
			},
			{
				"label": "Tirarlo a la basura",
				"effects": {"flag": "ghost_arc"},
				"result": "Por la mañana el ticket vuelve a estar sobre el mostrador.",
			},
			{
				"label": "Llamar al número",
				"effects": {"time_penalty": 30, "fame": 5, "flag": "ghost_arc"},
				"result": "Una voz te dicta una dirección. Fama +5; mañana abres tarde.",
			},
		],
	},
	"building_contract":
	{
		"id": "building_contract",
		"title": "El contrato del edificio",
		"text":
		(
			"El administrador ofrece un contrato de mantenimiento para todo el edificio. "
			+ "La letra pequeña tiene humedad."
		),
		"min_week": 3,
		"options":
		[
			{
				"label": "Firmar",
				"effects": {"cash": 80, "rent_modifier": 30, "flag": "building_contract"},
				"result": "Entra dinero, pero el alquiler sube $30.",
			},
			{
				"label": "Negociar",
				"effects":
				{"cash": 10, "reputation": -1, "rent_modifier": 10, "flag": "building_contract"},
				"result": "Rascas algo. Reputación -1 y alquiler +$10.",
			},
			{
				"label": "Rechazar",
				"effects": {"rent_modifier": 50, "flag": "building_contract"},
				"result": "El administrador se venga. Alquiler +$50.",
			},
		],
	},
}
