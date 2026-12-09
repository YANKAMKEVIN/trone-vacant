extends GutTest
## Zones de déplacement d'un lieu : rectangles et disques, chevauchements, sans doublon.

var map: ZoneMap


func before_each() -> void:
	map = ZoneMap.from_data([
		{"zone": "boue", "centre": [0.0, 0.0], "taille": [4.0, 2.0]},
		{"zone": "gue", "centre": [3.0, 0.0], "rayon": 1.5},
		{"zone": "boue", "centre": [10.0, 0.0], "taille": [2.0, 2.0]},
	])


func test_rectangle_holds_its_inside_only() -> void:
	assert_eq(map.zones_at(Vector2(-1.9, 0.9)), ["boue"] as Array[String])
	assert_eq(map.zones_at(Vector2(0.0, 1.1)), [] as Array[String], "au-delà de la demi-profondeur")


func test_disc_and_overlap() -> void:
	assert_eq(map.zones_at(Vector2(1.8, 0.0)), ["boue", "gue"] as Array[String], "les deux zones")
	assert_eq(map.zones_at(Vector2(4.4, 0.0)), ["gue"] as Array[String])
	assert_eq(map.zones_at(Vector2(4.6, 0.0)), [] as Array[String])


func test_same_zone_twice_is_listed_once() -> void:
	var twice := ZoneMap.from_data([
		{"zone": "boue", "centre": [0.0, 0.0], "taille": [4.0, 4.0]},
		{"zone": "boue", "centre": [1.0, 0.0], "taille": [4.0, 4.0]}])
	assert_eq(twice.zones_at(Vector2(0.5, 0.0)), ["boue"] as Array[String])


func test_empty_place_has_no_zone() -> void:
	assert_eq(ZoneMap.from_data([]).zones_at(Vector2.ZERO), [] as Array[String])
