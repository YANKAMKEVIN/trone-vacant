extends GutTest
## Le bot 2D choisit son prochain déclencheur : le plus proche, sauf ceux de `en_dernier`.


func _trigger(id: String, x: float, z: float) -> Dictionary:
	return {"id": id, "position": [x, z]}


func test_takes_the_nearest_available_trigger() -> void:
	var triggers: Array[Dictionary] = [_trigger("loin", 10.0, 0.0), {}, _trigger("pres", 1.0, 0.0)]
	assert_eq(Bot2D.nearest(triggers, Vector2.ZERO, []), 2)


func test_none_available() -> void:
	var triggers: Array[Dictionary] = [{}, {}]
	assert_eq(Bot2D.nearest(triggers, Vector2.ZERO, []), -1)


func test_last_ones_wait_for_the_others() -> void:
	# Bug du bot 2D (veille à l'École, chapitre 2) : l'alerte de Sékou, plus proche, passait avant
	# la quête des apprentis et les indices de Tidiane, qu'elle ferme.
	var triggers: Array[Dictionary] = [_trigger("sekou_veille", -2.0, -3.0), _trigger("tidiane_1", -4.0, 2.0)]
	var at := Vector2(-2.0, -2.5)
	assert_eq(Bot2D.nearest(triggers, at, []), 0)
	assert_eq(Bot2D.nearest(triggers, at, ["sekou_veille"]), 1)
	var alone: Array[Dictionary] = [triggers[0], {}]
	assert_eq(Bot2D.nearest(alone, at, ["sekou_veille"]), 0)
