extends GdUnitTestSuite

## Los perfiles visuales deben cubrir a todos los clientes y ser válidos.

const HAIR_STYLES := ["short", "messy", "bob", "bun", "ponytail", "curly", "long", "bald", "slick"]
const ACCESSORIES := [
	"beanie",
	"backpack",
	"headphones",
	"earrings",
	"apron",
	"cap",
	"camera",
	"scarf",
	"cardigan",
	"mustache",
	"ring_light",
	"toolbag"
]


func test_every_client_has_a_look_profile() -> void:
	for client_id in GameData.CLIENTS:
		assert_bool(ClientLooks.LOOKS.has(client_id)).is_true()
		assert_bool(ClientLooks.profile_ids().has(client_id)).is_true()


func test_looks_merge_defaults_without_sharing_arrays() -> void:
	var first := ClientLooks.for_client("teo")
	var second := ClientLooks.for_client("teo")
	assert_bool(is_same(first["accessories"], second["accessories"])).is_false()
	first["accessories"].append("test")
	assert_bool(second["accessories"].has("test")).is_false()


func test_hair_and_accessories_are_known() -> void:
	for client_id in ClientLooks.LOOKS:
		var look := ClientLooks.for_client(client_id)
		assert_bool(HAIR_STYLES.has(str(look["hair_style"]))).is_true()
		for accessory in look["accessories"]:
			assert_bool(ACCESSORIES.has(str(accessory))).is_true()


func test_colors_are_valid_html() -> void:
	for client_id in ClientLooks.LOOKS:
		var look := ClientLooks.for_client(client_id)
		for key in ["skin", "hair_color", "eye_color"]:
			assert_bool(Color.html_is_valid(str(look[key]))).is_true()


func test_proportions_are_within_human_range() -> void:
	for client_id in ClientLooks.LOOKS:
		var look := ClientLooks.for_client(client_id)
		assert_float(float(look["build"])).is_between(0.85, 1.2)
		assert_float(float(look["height"])).is_between(0.9, 1.1)
		assert_float(float(look["stubble"])).is_between(0.0, 1.0)


func test_seed_is_stable_and_varied() -> void:
	var seeds := {}
	for client_id in ClientLooks.LOOKS:
		var first := int(ClientLooks.for_client(client_id)["seed"])
		var second := int(ClientLooks.for_client(client_id)["seed"])
		assert_int(first).is_equal(second)
		seeds[first] = true
	assert_int(seeds.size()).is_greater(1)
