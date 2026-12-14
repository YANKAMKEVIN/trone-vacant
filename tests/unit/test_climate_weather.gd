extends GutTest
## Les nappes de brume vivent ([ClimateWeather]) : elles dérivent avec le vent, se gonflent et
## s'éclaircissent au fil du temps (règle de Kevin : l'environnement est vivant).


func _weather() -> ClimateWeather:
	var effects: Array[Dictionary] = [{"famille": "nappes", "nappes": 4, "hauteur": 1.0,
		"taille": 10.0, "couleur": "#D8DCD6", "opacite": 0.4}]
	var weather := ClimateWeather.create(effects, Color("a0a8a0"))
	var target := Node3D.new()
	add_child_autofree(target)
	weather.target = target
	add_child_autofree(weather)
	return weather


func _mists(weather: Node) -> Array[MeshInstance3D]:
	var found: Array[MeshInstance3D] = []
	for node in weather.get_children():
		if node is MeshInstance3D and node.name.begins_with("Nappe"):
			found.append(node)
	return found


func test_mists_drift_and_breathe() -> void:
	var weather := _weather()
	var mists := _mists(weather)
	assert_eq(mists.size(), 4)
	var start_x: Array[float] = []
	var start_alpha: Array[float] = []
	for mist in mists:
		start_x.append(float(mist.get_meta("monde").x))
		start_alpha.append(mist.transparency)
	for i in 600:
		weather._process(0.1)
	var moved := 0
	var changed := 0
	for i in mists.size():
		if absf(float(mists[i].get_meta("monde").x) - start_x[i]) > 1.0:
			moved += 1
		if absf(mists[i].transparency - start_alpha[i]) > 0.01 or not is_equal_approx(mists[i].scale.x, 1.0):
			changed += 1
	assert_eq(moved, mists.size(), "toutes les nappes dérivent (60 s de vent)")
	assert_gt(changed, 0, "les nappes se gonflent ou s'éclaircissent")


func test_mists_have_their_own_pace() -> void:
	var mists := _mists(_weather())
	var paces := {}
	for mist in mists:
		paces[snappedf(float(mist.get_meta("allure")), 0.01)] = true
	assert_gt(paces.size(), 1, "les nappes ne vont pas toutes à la même allure")
