extends GutTest
## Le décor peint répond aux personnages (Kevin, 14/12 : « ça aurait dû venir de toi »).


func after_each() -> void:
	Audio.stop_music()
	Audio.current_music = ""


func _place(id: String, light: String = "nuit") -> Place2D:
	var state := GameState.new()
	state.place = id
	state.flags["eclairage"] = light
	var place := Place2D.create(state)
	add_child_autofree(place)
	place.story.set_physics_process(false)
	return place


func _reactions(place: Place2D) -> Reactions2D:
	return place.get_node("Reactions") as Reactions2D


func test_torch_lights_the_body_and_casts_its_shadow_away() -> void:
	var place := _place("salle_du_trone")
	var ambience := place.get_node("Ambiance") as Ambience2D
	var flame := (ambience.get_node("Lueur_0") as Sprite2D).position
	place.hero.position = flame + Vector2(90, 20)
	_reactions(place)._process(0.016)
	var body := place.hero.figure
	assert_gt(body.sprite.self_modulate.r, 1.05, "éclairé")
	assert_gt(body.sprite.self_modulate.r, body.sprite.self_modulate.b, "d'une lumière chaude")
	var shade := body.get_node("OmbreDeFlamme") as Sprite2D
	assert_true(shade.visible)
	assert_gt(-shade.transform.y.x, 0.0, "l'ombre part à l'opposé de la flamme")
	place.hero.position = flame + Vector2(5000, 0)
	_reactions(place)._process(0.016)
	assert_almost_eq(body.sprite.self_modulate.r, 1.0, 0.001, "loin : rien")
	assert_false(shade.visible)


func test_mist_opens_around_the_walker() -> void:
	var place := _place("portes_veilleuses", "aube")
	_reactions(place)._process(0.016)
	var mat := (place.get_node("Ambiance/Brume_esplanade") as Polygon2D).material as ShaderMaterial
	var at: Vector4 = mat.get_shader_parameter("walker")
	var painting := load(str(place.layout.layers[0].image)) as Texture2D
	assert_almost_eq(at.x, place.hero.position.x * painting.get_size().x / place.layout.size.x, 0.5)


func test_each_step_raises_dust_on_earth_only() -> void:
	var forest := _place("foret_brumes")
	var reactions := _reactions(forest)
	assert_eq(reactions._puffs.size(), Reactions2D.PUFF_POOL)
	var figure := forest.hero.figure
	figure.set_motion(Vector2.RIGHT, true)
	figure.advance(figure.stride() * 1.1)
	reactions._process(0.016)
	assert_true(reactions._puffs[0].emitting)
	assert_eq(reactions._puffs[0].position, forest.hero.position)
	assert_eq(_reactions(_place("salle_du_trone"))._puffs.size(), 0, "pas de poussière sur le marbre")


## Défaut vu le 14/12 : sous la teinte de nuit, les flammes de la grande cour viraient au gris bleu.
func test_flames_keep_their_colour_at_night() -> void:
	var place := _place("grande_cour")
	var tint := (place.get_node("Eclairage") as CanvasModulate).color
	var fire := place.get_node("Ambiance/Feu_0") as Polygon2D
	var ambient: Vector3 = (fire.material as ShaderMaterial).get_shader_parameter("ambient")
	assert_almost_eq(ambient.x, tint.r, 0.001, "la vasque prend la nuit, la flamme non")
	var glow := (place.get_node("Ambiance/Lueur_0") as Sprite2D).material as CanvasItemMaterial
	assert_eq(glow.light_mode, CanvasItemMaterial.LIGHT_MODE_UNSHADED)
