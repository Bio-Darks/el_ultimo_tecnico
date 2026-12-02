class_name ClientLooks
extends RefCounted

## Perfiles visuales de los clientes. Los valores son datos: geometría y
## texturas se construyen a partir de aquí, sin ramas por cliente en los
## constructores 3D.

const DEFAULTS := {
	"skin": "b98a68",
	"hair_style": "short",
	"hair_color": "1b1512",
	"eye_color": "30241b",
	"build": 1.0,
	"height": 1.0,
	"shoulders": 1.0,
	"jaw": 1.0,
	"brow": 1.0,
	"mouth": 1.0,
	"stubble": 0.0,
	"freckles": 0.0,
	"wrinkles": 0.0,
	"scar": false,
	"glasses": false,
	"accessories": [],
	"coat": "",
	"shirt": "",
	"pants": "",
	"seed": 7,
}

const LOOKS := {
	"mara":
	{
		"skin": "8f6248",
		"hair_style": "ponytail",
		"hair_color": "241a12",
		"eye_color": "2b1f17",
		"build": 1.0,
		"height": 0.98,
		"accessories": ["beanie"],
		"coat": "3f4f4c",
		"shirt": "7a6a4f",
		"pants": "242a28",
		"seed": 11,
	},
	"teo":
	{
		"skin": "c99a72",
		"hair_style": "messy",
		"hair_color": "241a12",
		"eye_color": "3a2a1d",
		"build": 0.94,
		"height": 1.0,
		"accessories": ["backpack", "headphones"],
		"coat": "43574e",
		"shirt": "8c8a7c",
		"pants": "2a3038",
		"seed": 17,
	},
	"nina":
	{
		"skin": "6f4a35",
		"hair_style": "bob",
		"hair_color": "18110d",
		"eye_color": "201713",
		"build": 0.97,
		"height": 0.97,
		"freckles": 0.2,
		"accessories": ["headphones", "earrings"],
		"coat": "5a4a3e",
		"shirt": "b07a3a",
		"pants": "23201d",
		"seed": 23,
	},
	"rafa":
	{
		"skin": "a86f4e",
		"hair_style": "short",
		"hair_color": "2a211b",
		"eye_color": "2f241d",
		"build": 1.12,
		"height": 1.02,
		"jaw": 1.1,
		"stubble": 0.6,
		"wrinkles": 0.15,
		"accessories": ["apron", "cap"],
		"coat": "4a5a65",
		"shirt": "8a3f2f",
		"pants": "2b3438",
		"seed": 29,
	},
	"sol":
	{
		"skin": "d0a07a",
		"hair_style": "bun",
		"hair_color": "3b2417",
		"eye_color": "4a3522",
		"build": 0.95,
		"height": 0.99,
		"freckles": 0.5,
		"accessories": ["camera"],
		"coat": "6a4a42",
		"shirt": "c9b27c",
		"pants": "2d2a26",
		"seed": 31,
	},
	"ivo":
	{
		"skin": "7d5138",
		"hair_style": "short",
		"hair_color": "1f1510",
		"eye_color": "2a1d15",
		"build": 1.03,
		"height": 1.01,
		"accessories": ["cap", "backpack"],
		"coat": "4d5f73",
		"shirt": "7c8a70",
		"pants": "262b2e",
		"seed": 37,
	},
	"lua":
	{
		"skin": "b9825c",
		"hair_style": "curly",
		"hair_color": "1b1210",
		"eye_color": "3d2a1e",
		"build": 0.93,
		"height": 0.96,
		"mouth": 1.1,
		"accessories": ["earrings", "scarf"],
		"coat": "6b4a54",
		"shirt": "c2a25a",
		"pants": "252029",
		"seed": 41,
	},
	"bruno":
	{
		"skin": "c79a78",
		"hair_style": "short",
		"hair_color": "6a6258",
		"eye_color": "373029",
		"build": 1.06,
		"height": 1.0,
		"stubble": 0.2,
		"wrinkles": 0.55,
		"glasses": true,
		"accessories": ["cardigan"],
		"coat": "5c4f45",
		"shirt": "9aa08c",
		"pants": "3a352e",
		"seed": 43,
	},
	"dramatico":
	{
		"skin": "b98d72",
		"hair_style": "slick",
		"hair_color": "1a1410",
		"eye_color": "2c211a",
		"build": 0.9,
		"height": 1.04,
		"jaw": 0.9,
		"brow": 1.25,
		"mouth": 1.15,
		"accessories": ["scarf", "mustache"],
		"coat": "4a3a34",
		"shirt": "7a1f18",
		"pants": "1f1b19",
		"seed": 47,
	},
	"influencer":
	{
		"skin": "d3a37d",
		"hair_style": "long",
		"hair_color": "4a2e1c",
		"eye_color": "4a3423",
		"build": 0.92,
		"height": 0.98,
		"mouth": 1.05,
		"freckles": 0.35,
		"accessories": ["earrings", "ring_light"],
		"coat": "9a7a3f",
		"shirt": "d8c7a2",
		"pants": "2c2522",
		"seed": 53,
	},
	"rival":
	{
		"skin": "a8785a",
		"hair_style": "short",
		"hair_color": "2c2a26",
		"eye_color": "302720",
		"build": 1.08,
		"height": 1.0,
		"jaw": 1.05,
		"stubble": 0.5,
		"wrinkles": 0.35,
		"accessories": ["cap", "mustache", "toolbag"],
		"coat": "4c5a60",
		"shirt": "6f7a6a",
		"pants": "2a3235",
		"seed": 59,
	},
}


static func for_client(client_id: String) -> Dictionary:
	var look: Dictionary = DEFAULTS.duplicate(true)
	var override: Dictionary = (LOOKS.get(client_id, {}) as Dictionary).duplicate(true)
	look.merge(override, true)
	if not look.has("seed") or int(look["seed"]) == int(DEFAULTS["seed"]):
		look["seed"] = absi(hash(client_id))
	return look


static func color_of(look: Dictionary, key: String) -> Color:
	return Color(str(look.get(key, DEFAULTS.get(key, "ffffff"))))


static func profile_ids() -> Array[String]:
	var ids: Array[String] = []
	for id in LOOKS:
		ids.append(str(id))
	return ids
