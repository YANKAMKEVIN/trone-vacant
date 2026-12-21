extends GutTest
## Tension de la discrétion en 2D ([TensionLayer2D]) et sous-titres des sons ([SoundCaptionBar]) :
## la tension monte quand un garde approche ou cherche Kamé et redescend quand il s'éloigne ; les
## pas d'un garde proche sont entendus et sous-titrés ; la mention s'affiche en haut, dans le style
## de la bible UI/UX. Aucun son réel (headless) : le niveau se lit sur la logique.

const GUET: Dictionary = {"portee": 5.0, "demi_angle_deg": 35.0, "balayage_deg": 0.0,
	"contact": 1.4, "dos_deg": 110.0, "repit": 4.0}
## Sans récit d'arrivée en cours (une scène en cours fait taire la couche).
const CALM: Dictionary = {"eclairage": "nuit"}
const FLAGS: Dictionary = {"eclairage": "nuit", "prologue.en_cours": true, "recit.prologue_05": true}

var captions: Array[String] = []


func before_each() -> void:
	captions.clear()
	SoundCaptions.reset()


func after_each() -> void:
	SoundCaptions.sink = Callable()
	SoundCaptions.clock = Callable()
	SoundCaptions.enabled = Callable()
	SoundCaptions.reset()
	Settings.values.switches["mouvements_reduits"] = false


func _place(id: String, flags: Dictionary = FLAGS) -> Place2D:
	var state := GameState.new()
	state.place = id
	state.flags = flags.duplicate()
	var place := Place2D.create(state)
	add_child_autofree(place)
	await wait_physics_frames(3)
	return place


func _layer(place: Place2D) -> TensionLayer2D:
	var layer := place.get_node("Tension") as TensionLayer2D
	layer.with_sound = false
	return layer


func test_every_place_has_a_tension_layer_that_starts_silent() -> void:
	var place := await _place("couloir_servantes")
	var layer := _layer(place)
	assert_not_null(layer)
	assert_eq(layer.mix.level, 0.0, "rien n'a encore monté")
	assert_false(layer.mix.audible())


func test_tension_rises_behind_a_patrolling_guard_and_falls_when_far() -> void:
	var place := await _place("couloir_servantes")
	var layer := _layer(place)
	var patrol: Patrol = place.stealth.stealth.guards[0]
	var now: Dictionary = patrol.state_at(place.stealth.stealth.time)
	# À deux mètres dans le dos du garde : proche, mais pas dans son regard.
	place.hero.position = place.layout.to_px((now.at as Vector2) - (now.look as Vector2) * 2.0)
	var level := layer.tick(5.0)
	assert_gt(level, 0.5, "garde tout près : la tension est montée")
	assert_true(layer.mix.audible())
	place.hero.position = Vector2(100000, 100000)
	var later := layer.tick(1.0)
	assert_lt(later, level, "elle redescend quand il s'éloigne")
	assert_gt(later, 0.0, "mais pas d'un coup")
	layer.tick(30.0)
	assert_eq(layer.mix.level, 0.0)
	assert_false(layer.mix.audible())


func test_posted_guards_far_in_the_gaze_cone_raise_tension_and_a_chase_keeps_a_floor() -> void:
	var place := await _place("jardins_fleuve", CALM)
	var layer := _layer(place)
	var field := place.get_node("Rencontres") as EncounterField2D
	field.posts.settings = GUET
	field.posts.post({"id": "essai", "rencontre": "prologue_jardins", "regard_deg": 0.0,
		"terrain": {"centre": [0.0, 0.0]}})
	var list := layer.guards()
	assert_false(list.is_empty())
	var watch: EncounterWatch = field.posts.find("essai")["watch"]
	# Hors du regard (derrière le poste, à 8 m pour une portée de 5 m) : tension moyenne.
	var behind := watch.position - EncounterWatch.direction(watch.base_yaw) * 8.0
	place.hero.position = place.layout.to_px(behind)
	# Le niveau se lit sur la cible : un récit d'arrivée peut faire taire `tick` (couvert avec la ronde).
	var level := layer.mix.target(layer.guards(), place.hero.meters())
	assert_between(level, 0.05, 0.99, "ni nulle ni pleine à 1,6 fois la portée")
	# Il a perdu Kamé de vue (fuite) : il cherche, la tension garde un plancher même de loin.
	field.posts.rest("essai")
	place.hero.position = place.layout.to_px(watch.position + Vector2(0, 90))
	assert_almost_eq(layer.mix.target(layer.guards(), place.hero.meters()), float(TensionMix.data().plancher_recherche), 0.001)


func test_the_layer_is_silent_during_a_fight() -> void:
	var place := await _place("jardins_fleuve", CALM)
	var layer := _layer(place)
	var field := place.get_node("Rencontres") as EncounterField2D
	field.posts.settings = GUET
	var g := field.posts.post({"id": "essai", "rencontre": "prologue_jardins", "regard_deg": 0.0,
		"terrain": {"centre": [0.0, 0.0]}})
	place.hero.position = place.layout.to_px((g["watch"] as EncounterWatch).position + Vector2(0, 2))
	layer.mix.level = 1.0
	field.busy = true
	layer.tick(60.0)
	assert_eq(layer.mix.level, 0.0, "le combat a sa musique")
	field.busy = false


func test_a_walking_guard_nearby_is_heard_and_captioned() -> void:
	var place := await _place("couloir_servantes")
	var layer := _layer(place)
	SoundCaptions.sink = func(text: String, _s: float) -> void: captions.append(text)
	SoundCaptions.enabled = func() -> bool: return true
	var hero := place.hero.meters()
	var close := {"at": hero + Vector2(1, 0), "range": 6.0, "moving": true}
	var far := {"at": hero + Vector2(6, 0), "range": 6.0, "moving": true}
	layer._hear_steps(0.0, [far], hero)
	var far_db := layer.last_step_db
	layer._step_clock = 0.0
	layer._hear_steps(0.0, [close], hero)
	assert_eq(layer.steps_heard, 2)
	assert_gt(layer.last_step_db, far_db, "plus fort en approchant")
	assert_eq(captions, ["Des pas de garde se rapprochent"] as Array[String], "une seule mention (délai de grâce)")
	layer._hear_steps(0.1, [close], hero)
	assert_eq(layer.steps_heard, 2, "pas de nouveau pas avant la cadence")
	layer._hear_steps(0.0, [{"at": hero + Vector2(1, 0), "range": 6.0, "moving": false}], hero)
	assert_eq(layer.steps_heard, 2, "un garde immobile ne fait pas de pas")


func test_the_caption_bar_shows_a_short_mention_in_the_ui_style() -> void:
	var bar := SoundCaptionBar.attach(self)
	autofree(bar)
	await wait_physics_frames(2)
	Settings.values.switches["mouvements_reduits"] = true
	assert_true(SoundCaptions.announce("alerte"))
	var panel := bar.stack.get_child(0).get_node("Mention") as PanelContainer
	var label := panel.get_node("Texte") as Label
	assert_eq(label.text, "(La cloche d'alerte sonne)")
	assert_gte(label.get_theme_font_size("font_size"), 24, "texte ≥ 24 px (bible UI/UX)")
	assert_eq(panel.mouse_filter, Control.MOUSE_FILTER_IGNORE, "jamais de toucher")
	var style := panel.get_theme_stylebox("panel") as StyleBoxFlat
	assert_eq(style.bg_color, UiTokens.color("NUIT"))
	assert_eq(style.border_color, UiTokens.color("LAITON"))
	assert_almost_eq(bar.stack.position.y, bar.root.size.y * SoundCaptionBar.TOP_SHARE, 0.01, "en haut de l'écran")


func test_the_caption_bar_keeps_at_most_the_configured_number_of_mentions() -> void:
	var bar := SoundCaptionBar.attach(self)
	autofree(bar)
	await wait_physics_frames(2)
	for legend in ["alerte", "porte_ouvre", "sceau", "pont_levis"]:
		SoundCaptions.announce(legend)
	assert_eq(bar.stack.get_child_count(), int(SoundCaptions.data().max))


func test_leaving_the_bar_unplugs_the_captions() -> void:
	var bar := SoundCaptionBar.attach(self)
	await wait_physics_frames(2)
	assert_true(SoundCaptions.sink.is_valid())
	bar.free()
	assert_false(SoundCaptions.sink.is_valid())
