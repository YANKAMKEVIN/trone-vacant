extends GutTest
## La caméra des scènes 2D et le rideau du combat (demande de Kevin du 14/12 : transitions et
## caméras de scène plus soignées ; accroc de l'entrée en combat mesuré le même jour).

const STEP: float = 1.0 / 30.0


func after_each() -> void:
	Settings.values.switches["mouvements_reduits"] = false


func _place(start: String = "prologue") -> Place2D:
	var place := Place2D.create(Boot.debug_state(start))
	place.set_meta("test", true)
	add_child_autofree(place)
	await wait_physics_frames(2)
	return place


func _run(place: Place2D, seconds: float) -> void:
	for i in int(seconds / STEP):
		place._process(STEP)


## Un personnage posé à côté du héros, qui parle.
func _partner(place: Place2D, offset: Vector2) -> Figure2D:
	var body := Figure2D.create("fatou", place.layout.scale.x, place.layout.figure_size)
	body.position = place.hero.position + offset
	place.world.add_child(body)
	return body


func test_the_camera_closes_in_on_the_talk_then_comes_back() -> void:
	var place := await _place()
	place.scenes.release()  # la première réplique du lieu est déjà cadrée
	_partner(place, Vector2(120, 0))
	_run(place, 3.0)
	var walk := place.camera.zoom.x
	place.scenes.frame_line({"dit": "fatou", "texte": "Viens."})
	_run(place, 3.0)
	var wide := place.camera.zoom.x
	assert_gt(wide, walk, "on se rapproche")
	place.scenes.frame_line({"dit": "fatou", "texte": "Vite."})
	_run(place, 3.0)
	assert_gt(place.camera.zoom.x, wide, "plus près de qui garde la parole")
	place.scenes.release()
	_run(place, 4.0)
	assert_almost_eq(place.camera.zoom.x, walk, walk * 0.01, "retour à l'exploration")


func test_the_camera_never_shows_past_the_painting() -> void:
	for start: String in ["prologue", "prologue_couloir", "chapitre1", "prologue_foret"]:
		var place := await _place(start)
		for corner: Vector2 in [Vector2.ZERO, place.layout.size, Vector2(place.layout.size.x, 0)]:
			place.hero.position = corner
			place.scenes.frame_line({"dit": "", "texte": "…"})
			_run(place, 3.0)
			var view := place.get_viewport_rect().size / place.camera.zoom.x
			var frame := place.layout.frame
			for axis in 2:
				if frame.size[axis] >= view[axis]:
					assert_gt(place.camera.position[axis] - view[axis] / 2.0, frame.position[axis] - 2.0, start)
					var beyond := place.camera.position[axis] + view[axis] / 2.0 - frame.end[axis]
					assert_lt(beyond, 2.0 if axis == 0 else SceneCamera2D.UNDER * view.y + 2.0, start)
					if beyond > 2.0:
						assert_gt(place.scenes._shade_rect.modulate.a, 0.95, "%s : bord caché par l'ombre" % start)


func test_reduced_motion_frames_without_zoom() -> void:
	var place := await _place()
	Settings.values.switches["mouvements_reduits"] = true
	place.scenes.release()
	_run(place, 2.0)
	var walk := place.camera.zoom.x
	place.scenes.arrive()
	place.scenes.frame_line({"dit": "kame", "texte": "Non !", "humeur": "colere"})
	_run(place, 2.0)
	assert_almost_eq(place.camera.zoom.x, walk, 0.001)


func test_the_fight_is_built_behind_the_ink_curtain() -> void:
	var place := await _place("chapitre1")
	var field := EncounterField2D.attach(place)
	field.autoplay = true
	field.with_curtain = true
	var opened: Array = []
	field.engaged.connect(func(id: String, _o: String) -> void: opened.append(id))
	field.engage({"id": "essai", "rencontre": "essai_gardes"}, "normal")
	assert_true(field.busy)
	assert_null(field.battle_scene, "rien ne se construit tant que l'écran n'est pas couvert")
	assert_false(place.hero.is_physics_processing(), "Kamé s'arrête tout de suite")
	field.engage({"id": "essai2", "rencontre": "essai_gardes"}, "normal")
	await wait_for_signal(field.engaged, 3.0)
	assert_eq(opened, ["essai"], "un seul combat part")
	assert_not_null(field.battle_scene)
	assert_almost_eq(float((field.curtain.sheet.material as ShaderMaterial).get_shader_parameter("amount")), 1.0, 0.001)
	var gone := field.curtain
	await wait_seconds(1.2)
	assert_false(is_instance_valid(gone), "le rideau est parti")


func test_the_paintings_of_the_fights_are_loaded_ahead() -> void:
	var state := Boot.debug_state("chapitre1")
	var ids: Array[String] = ["essai_gardes"]
	var found := BattleLoader2D.needed(ids, "res://assets/deux_d/combat/foret_brumes.webp", state)
	assert_has(found, "res://assets/deux_d/combat/foret_brumes.webp")
	assert_true(found.any(func(p: String) -> bool: return p.contains("garde_essomba")), "les ennemis")
	assert_true(found.any(func(p: String) -> bool: return p.contains("kame")), "l'équipe")
	var none: Array[String] = []
	assert_eq(BattleLoader2D.needed(none, "x", state).size(), 0, "rien sans combat")


## Défaut vu le 14/12 : aux jardins, Kamé et Alma disparaissaient derrière le panneau, les deux
## soldats l'un derrière l'autre.
func test_the_talkers_stay_above_the_panel_at_the_bottom_of_the_map() -> void:
	var place := await _place("chapitre1")
	place.scenes.release()
	place.hero.position = Vector2(place.layout.spawn.x, place.layout.frame.end.y - 60.0)
	place.story.panel.visible = true
	place.scenes.frame_line({"dit": "", "texte": "Halte."})
	_run(place, 4.0)
	var view := place.get_viewport_rect().size.y
	var feet := (place.hero.position.y - place.camera.position.y) * place.camera.zoom.y + view / 2.0
	assert_lt(feet, view * 0.78, "les pieds au-dessus du panneau")
	assert_gt(place.scenes._shade_rect.modulate.a, 0.95, "le bord de la carte est caché par l'ombre")
	place.scenes.release()
	for i in 90:
		place._process(STEP)
		var low := place.camera.position.y + view / place.camera.zoom.y / 2.0 - place.layout.frame.end.y
		assert_true(low < 1.0 or place.scenes.shade > 0.5, "jamais le bord sans l'ombre")


func test_two_guards_of_a_post_stand_side_by_side() -> void:
	var state := Boot.debug_state("prologue")
	state.place = "jardins_fleuve"
	state.flags["prologue.en_cours"] = true
	var place := Place2D.create(state)
	add_child_autofree(place)
	await wait_physics_frames(3)
	var field := place.get_node("Rencontres") as EncounterField2D
	var post := field.posts.find("soldats_porte")
	assert_false(post.is_empty())
	var a: Figure2D = post.figures[0]
	var b: Figure2D = post.figures[1]
	assert_gt(absf(a.position.x - b.position.x), a.height_px * 0.55)


## Défaut vu le 14/12 : l'ombre du dialogue restait sur les combats ouverts par le récit.
func test_the_dialogue_shade_never_covers_a_battle() -> void:
	var place := await _place("chapitre1")
	var field := EncounterField2D.attach(place) if place.get_node_or_null("Rencontres") == null else place.get_node("Rencontres")
	place.story.panel.visible = true
	place.scenes.frame_line({"dit": "", "texte": "En garde."})
	_run(place, 1.0)
	assert_gt(place.scenes.shade, 0.0)
	var battle := BattleScene.new()
	field.set("battle_scene", battle)
	place.scenes._process(STEP)
	assert_eq(place.scenes.shade, 0.0)
	assert_false(place.scenes._layer.visible)
	field.set("battle_scene", null)
	battle.free()


func test_the_shade_leaves_when_nobody_speaks() -> void:
	var place := await _place("chapitre1")
	place.scenes.frame_line({"dit": "", "texte": "Halte."})
	place.story.panel.visible = false
	_run(place, 3.0)
	assert_eq(place.scenes.shade, 0.0)


## Défaut vu le 14/12 : dans la cour d'armes, Sékou parlait de loin et Kamé passait sous le panneau.
func test_the_camera_keeps_both_talkers_above_the_panel() -> void:
	var state := Boot.debug_state("chapitre1")
	state.place = "cour_armes"
	state.position = Vector3.ZERO
	ChapterCards.mark_seen(state.flags)
	var screen_box := SubViewport.new()  # un écran de téléphone en paysage
	screen_box.size = Vector2i(2340, 1080)
	add_child_autofree(screen_box)
	var place := Place2D.create(state)
	screen_box.add_child(place)
	await wait_physics_frames(3)
	place.scenes.release()
	var view := place.get_viewport_rect().size / place.scenes.base_zoom
	var other := Figure2D.create("sekou", place.layout.scale.x, place.layout.figure_size)
	place.hero.position = place.layout.frame.get_center() + Vector2(0, view.y * 0.2)
	other.position = place.hero.position - Vector2(view.x * 0.2, view.y * 0.45)
	place.world.add_child(other)
	for body: Figure2D in get_tree().get_nodes_in_group(Figure2D.GROUP):
		if body.who == "sekou" and body != other:
			body.remove_from_group(Figure2D.GROUP)
	place.scenes.frame_line({"dit": "sekou", "texte": "Frappe ce poteau."})
	assert_true(place.scenes._both, "les deux dans le même plan")
	place.story.panel.visible = true
	_run(place, 5.0)
	var screen := place.get_viewport_rect().size
	for at: Vector2 in [place.hero.position, other.position]:
		var y := (at.y - place.camera.position.y) * place.camera.zoom.y + screen.y / 2.0
		assert_between(y, 0.0, screen.y * 0.78)


## Vu le 14/12 dans la forêt du fleuve : un liseré noir pendant que le cadre recule.
func test_no_black_edge_while_the_frame_moves_back() -> void:
	var place := await _place("prologue_foret")
	place.hero.position = Vector2(0, place.layout.size.y / 2.0)
	place.scenes.frame_line({"dit": "", "texte": "…"})
	place.scenes.push = 1.4
	place.scenes._apply_zoom()
	place.camera.position = place.camera_target()
	place.scenes.release()
	for i in 60:
		place._process(STEP)
		var half := place.get_viewport_rect().size.x / place.camera.zoom.x / 2.0
		assert_gt(place.camera.position.x - half, place.layout.frame.position.x - 0.5, "image %d" % i)
		if is_failing():
			return
