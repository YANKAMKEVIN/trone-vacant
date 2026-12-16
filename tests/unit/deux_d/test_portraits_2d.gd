extends GutTest
## Portraits des dialogues en 2D : Kamé à gauche, les autres à droite, une expression par humeur.


func test_every_mood_has_a_painted_expression() -> void:
	var settings := PortraitData2D.data()
	for mood: String in DialogueCut.shared().get("humeurs", {}):
		assert_true((settings["humeurs"] as Dictionary).has(mood), "humeur %s sans expression" % mood)
	assert_eq(PortraitData2D.problems(), PackedStringArray())


func test_kame_speaks_on_the_left_and_the_others_on_the_right() -> void:
	assert_true(PortraitData2D.is_left("kame"))
	assert_true(PortraitData2D.is_left("kame_adulte"))
	assert_false(PortraitData2D.is_left("fatou"))
	assert_false(PortraitData2D.is_left("sekou"))


func test_expression_cell_follows_the_grid_order() -> void:
	assert_eq(PortraitData2D.cell_of("neutre"), 0)
	assert_eq(PortraitData2D.cell_of(PortraitData2D.expression_of("colere")), 2)
	assert_eq(PortraitData2D.expression_of("inconnue"), "neutre")


func test_no_portrait_without_a_painting() -> void:
	assert_eq(PortraitData2D.file_of("personne"), "")


## Demande de Kevin (14/12) : le visage de celui qui parle est toujours là. Les voix encore à peindre
## sont nommées dans `sans_visage` ; une nouvelle voix sans visage fait échouer ce test.
func test_every_speaker_of_the_2d_story_has_a_face() -> void:
	var settings := PortraitData2D.data()
	for file in DirAccess.get_files_at("res://data/recit/scenes"):
		if not (file.begins_with("prologue") or file.begins_with("ch1_") or file.begins_with("ch2_")):
			continue
		for who: String in _voices(DataFile.load_dict("res://data/recit/scenes/" + file)):
			if who in (settings.sans_visage as Array):
				continue
			assert_ne(PortraitData2D.file_of(PortraitData2D.figure_of(who, {})), "", "%s : %s sans visage" % [file, who])


func test_grown_ups_show_their_grown_face() -> void:
	var after := {"chapitre1.fini": true}
	assert_eq(PortraitData2D.figure_of("kame", {}), "kame")
	assert_eq(PortraitData2D.figure_of("kame", after), "kame_adulte")
	assert_eq(PortraitData2D.figure_of("tidiane", after), "tidiane_adulte")


func test_the_face_sits_on_the_panel_on_the_speaker_side() -> void:
	var rig := await _rig()
	var panel: DialoguePanel = rig[0]
	var portrait: DialoguePortrait = rig[1]
	var middle := panel.box.position.x + panel.box.size.x / 2.0
	portrait.present({"dit": "soldat_lance", "texte": "Frappe."})
	await wait_seconds(0.4)
	assert_true(portrait.visible)
	assert_gt(portrait._frame.position.x, middle, "sans buste, le visage carré est à droite")
	assert_almost_eq(portrait._frame.position.y + portrait._frame.size.y, panel.box.position.y, 4.0)
	portrait.present({"dit": "", "texte": "La nuit tombe."})
	assert_false(portrait._frame.visible, "une narration n'a pas de visage")
	assert_false(portrait._plate.visible, "ni de cartouche")


func test_bust_data_is_consistent() -> void:
	var busts: Dictionary = PortraitData2D.data()["bustes"]
	assert_eq((busts.expressions as Array).size(), int(busts.colonnes) * int(busts.lignes))
	for mood: String in DialogueCut.shared().get("humeurs", {}):
		assert_true((busts.humeurs as Dictionary).has(mood), "humeur %s sans buste" % mood)
	assert_eq(PortraitData2D.bust_cell_of("joie"), 1)
	assert_eq(PortraitData2D.bust_cell_of("colere"), 6)
	assert_eq(PortraitData2D.bust_cell_of("inconnue"), 0)
	assert_true(PortraitData2D.is_cinema({"texte": "Prête.", "humeur": "solennel"}))
	assert_false(PortraitData2D.is_cinema({"texte": "Bonjour.", "humeur": "joie"}))
	assert_true(PortraitData2D.is_cinema({"texte": "Bonjour.", "cinema": true}))


func test_a_bust_stands_in_its_corner_behind_the_text_box() -> void:
	var rig := await _rig()
	var panel: DialoguePanel = rig[0]
	var portrait: DialoguePortrait = rig[1]
	var screen := portrait.get_viewport_rect().size
	portrait.present({"dit": "kame", "texte": "Alma !", "humeur": "joie"})
	await wait_seconds(0.4)
	var bust := portrait._bust._bust
	assert_true(portrait.visible)
	assert_false(portrait._frame.visible, "un buste remplace le visage carré")
	assert_gte(bust.position.x, 0.0, "Kamé : le buste n'est pas coupé à gauche")
	assert_lt(bust.position.x + bust.size.x, screen.x / 2.0)
	var capped := is_equal_approx(bust.size.x, screen.x * DialogueBust.MAX_WIDTH)  # écran étroit : buste borné
	assert_true(capped or bust.position.y + bust.size.y > panel.box.position.y, "le pied passe derrière la boîte")
	assert_lt(bust.position.y, panel.box.position.y, "la tête est au-dessus de la boîte")
	assert_true(bust.position.y >= -4.0, "la tête n'est pas coupée par le haut de l'écran")
	assert_false(portrait._bust.cinema)
	portrait.present({"dit": "alma", "texte": "Viens.", "humeur": "tristesse"})
	await wait_seconds(0.4)
	assert_gt(bust.position.x, screen.x / 2.0, "Alma : le buste est à droite")
	assert_lte(bust.position.x + bust.size.x, screen.x, "et n'est pas coupé à droite")


func test_a_strong_line_switches_to_the_cinema_close_up() -> void:
	var rig := await _rig()
	var panel: DialoguePanel = rig[0]
	var portrait: DialoguePortrait = rig[1]
	var screen := portrait.get_viewport_rect().size
	portrait.present({"dit": "alma", "texte": "Je jure de le retrouver.", "humeur": "solennel"})
	await wait_seconds(0.4)
	var bust: DialogueBust = portrait._bust
	assert_true(bust.cinema)
	assert_true(bust._frame.visible)
	assert_false(bust._bust.visible)
	assert_true(bust._bar_top.visible and bust._bar_bottom.visible, "bandes noires")
	assert_lt(bust._frame.position.y + bust._frame.size.y, panel.box.position.y, "le cadre reste au-dessus de la boîte")
	assert_gt(bust._frame.position.y, bust._bar_top.size.y, "le cadre ne mord pas sur la bande du haut")
	assert_lt(bust._frame.position.x + bust._frame.size.x, screen.x)
	portrait.present({"dit": "alma", "texte": "Allons-y.", "humeur": "neutre"})
	await wait_seconds(0.4)
	assert_false(bust.cinema)
	assert_false(bust._bar_top.visible, "les bandes partent avec la scène forte")


## Maquette 1 de Codex : celui qui écoute reste à l'écran, de l'autre côté, un peu assombri.
func test_the_listener_stays_on_screen_on_the_other_side() -> void:
	var rig := await _rig()
	var portrait: DialoguePortrait = rig[1]
	var screen := portrait.get_viewport_rect().size
	portrait.present({"dit": "alma", "texte": "Viens.", "humeur": "joie"})
	await wait_seconds(0.4)
	var bust: DialogueBust = portrait._bust
	assert_true(bust._other.visible, "Alma parle à Kamé, qui reste là")
	assert_lt(bust._other.position.x + bust._other.size.x, screen.x / 2.0, "Kamé écoute, à gauche")
	assert_gt(bust._bust.position.x, screen.x / 2.0)
	portrait.present({"dit": "kame", "texte": "J'arrive.", "humeur": "neutre"})
	await wait_seconds(0.4)
	assert_gt(bust._other.position.x, screen.x / 2.0, "Alma écoute à son tour, à droite")
	assert_lt(bust._other.modulate.r, 1.0, "l'auditeur est assombri")


## Maquette 3 : l'auditeur est une silhouette noire en face du cadre doré.
func test_the_cinema_listener_is_a_dark_silhouette() -> void:
	var rig := await _rig()
	var portrait: DialoguePortrait = rig[1]
	var screen := portrait.get_viewport_rect().size
	portrait.present({"dit": "kame", "texte": "Je le jure.", "humeur": "neutre"})
	portrait.present({"dit": "alma", "texte": "Je jure de le retrouver.", "humeur": "solennel"})
	await wait_seconds(0.5)
	var bust: DialogueBust = portrait._bust
	assert_true(bust.cinema and bust._other.visible)
	assert_lt(bust._other.modulate.r, 0.1, "silhouette sombre")
	assert_lt(bust._other.position.x + bust._other.size.x, screen.x / 2.0, "à l'opposé du cadre")
	assert_gt(bust.frame_rect().position.x, screen.x / 2.0)


func test_the_nameplate_carries_the_name_and_the_mood() -> void:
	var rig := await _rig()
	var panel: DialoguePanel = rig[0]
	var portrait: DialoguePortrait = rig[1]
	portrait.present({"dit": "alma", "texte": "Méfie-toi.", "humeur": "doute"})
	panel.show_line("Alma", "Méfie-toi.")
	await wait_process_frames(3)
	var plate := portrait._plate
	assert_true(plate.visible)
	assert_eq(plate._name.text, "Alma")
	assert_eq(plate._mood.text, "Méfiante", "l'humeur s'accorde au féminin")
	assert_almost_eq(plate.position.y + plate.size.y * 0.58, panel.box.position.y, 3.0, "à cheval sur la boîte")
	portrait.present({"dit": "kame", "texte": "Oui.", "humeur": "neutre"})
	panel.show_line("Kamé", "Oui.")
	await wait_process_frames(3)
	assert_false(plate._mood.visible, "humeur neutre : pas d'étiquette")
	portrait.present({"dit": "", "texte": "La nuit tombe."})
	panel.show_line("", "La nuit tombe.")
	await wait_process_frames(3)
	assert_false(plate.visible, "une narration n'a pas de cartouche")


func test_scene_box_is_wide_navy_and_uses_big_serif_text() -> void:
	var rig := await _rig()
	var panel: DialoguePanel = rig[0]
	var screen := panel.get_viewport_rect().size
	assert_gt(panel.box.size.x, screen.x * 0.95)
	assert_true(panel.rim.visible)
	assert_gt(panel.text_label.get_theme_font_size("font_size"), UiTokens.font_size("dialogue"))
	panel.cinema_look = true
	assert_false(panel.rim.visible, "au cinéma, le texte se lit sur la bande noire")


## Demande de Kevin (15/12) : le personnage de gauche regarde vers la droite, celui de droite vers la gauche.
func test_busts_look_toward_the_middle_of_the_screen() -> void:
	assert_true(PortraitData2D.mirrored("seydou", true), "Seydou est peint tourné à gauche : à gauche, on le retourne")
	assert_false(PortraitData2D.mirrored("seydou", false), "à droite, il regarde déjà vers le centre")
	assert_false(PortraitData2D.mirrored("kame", true), "un visage de face reste tel quel")
	var settings := {"bustes": {"regard": {"x": "droite"}}}
	assert_true(PortraitData2D.mirrored("x", false, settings), "peint tourné à droite : à droite, on le retourne")
	var rig := await _rig()
	var portrait: DialoguePortrait = rig[1]
	portrait.present({"dit": "tidiane", "texte": "Non.", "humeur": "neutre"})
	await wait_seconds(0.3)
	assert_false(portrait._bust._bust.flip_h, "Tidiane à droite regarde déjà à gauche")
	assert_false(portrait._bust._other.flip_h, "Kamé, de face, écoute à gauche sans être retourné")


func test_conversation_listener_is_the_previous_voice() -> void:
	var talk := Conversation2D.new()
	assert_eq(talk.hear("kame"), "", "Kamé seul : personne n'écoute encore")
	assert_eq(talk.hear("alma"), "kame")
	assert_eq(talk.hear("alma"), "kame", "la même voix garde son auditeur")
	assert_eq(talk.hear("tidiane"), "alma", "la voix d'avant écoute")
	assert_eq(talk.hear("kame"), "tidiane")
	talk.reset()
	assert_eq(talk.hear("fatou"), "kame", "au début, si ce n'est pas Kamé qui parle, c'est lui qui écoute")


func test_mood_labels_follow_the_gender_and_every_mood_has_one() -> void:
	assert_eq(MoodLabels2D.label("solennel", false), "Résolu")
	assert_eq(MoodLabels2D.label("solennel", true), "Résolue")
	assert_eq(MoodLabels2D.label("neutre", false), "")
	for mood: String in (PortraitData2D.data()["bustes"]["humeurs"] as Dictionary):
		if mood != "neutre":
			assert_ne(MoodLabels2D.label(mood, false), "", "humeur %s sans étiquette" % mood)
	assert_true(MoodLabels2D.is_feminine("alma"))
	assert_false(MoodLabels2D.is_feminine("kame"))


func _rig() -> Array:
	var layer := CanvasLayer.new()
	add_child_autofree(layer)
	var panel := DialoguePanel.new()
	layer.add_child(panel)
	var portrait := DialoguePortrait.new(panel)
	layer.add_child(portrait)
	await wait_process_frames(2)
	panel.width_share = float(PortraitData2D.data()["bustes"]["largeur_boite"])
	panel.scene_look = true
	panel.visible = true
	return [panel, portrait]


func _voices(node: Variant) -> Array[String]:
	var out: Array[String] = []
	if node is Dictionary:
		if (node as Dictionary).get("dit", "") is String and not str((node as Dictionary).get("dit", "")).is_empty():
			out.append(str(node["dit"]))
		for value: Variant in (node as Dictionary).values():
			out.append_array(_voices(value))
	elif node is Array:
		for value: Variant in node:
			out.append_array(_voices(value))
	return out


func test_nale_bust_faces_the_centre_on_both_sides() -> void:
	# Retour de Kevin : à gauche, Nalé regardait vers le bord de l'écran. Son visage peint regarde à
	# gauche : retourné quand elle est à gauche, tel quel quand elle est à droite.
	assert_true(PortraitData2D.mirrored("nale", true), "à gauche : retournée, elle regarde vers la droite")
	assert_false(PortraitData2D.mirrored("nale", false), "à droite : telle quelle, elle regarde vers la gauche")


func test_listener_is_the_other_voice_of_the_scene_not_kame() -> void:
	# Retour de Kevin : Ndoumbé parlait à Essomba devant le visage de Kamé.
	var talk := Conversation2D.new()
	talk.set_cast(["ndoumbe", "essomba", "kame"])
	assert_eq(talk.hear("ndoumbe"), "essomba", "le premier auditeur est l'autre voix de la scène")
	assert_eq(talk.hear("essomba"), "ndoumbe", "puis chacun écoute le précédent")
	var alone := Conversation2D.new()
	assert_eq(alone.hear("alma"), "kame", "sans scène connue : Kamé, comme avant")


func test_king_and_essomba_look_toward_the_centre() -> void:
	for who in ["ndoumbe", "essomba"]:
		assert_true(PortraitData2D.mirrored(who, true), "%s à gauche : retourné" % who)
		assert_false(PortraitData2D.mirrored(who, false), "%s à droite : tel quel" % who)


func test_sika_has_her_painted_bust() -> void:
	# QA 2D (M1) : la voix la plus bavarde n'avait aucun visage.
	var busts: Dictionary = PortraitData2D.data()["bustes"]
	assert_true(ResourceLoader.exists(str((busts.personnages as Dictionary).get("sika", ""))))
	assert_true((busts.feminins as Array).has("sika"))


func test_ndeye_has_her_painted_bust() -> void:
	var busts: Dictionary = PortraitData2D.data()["bustes"]
	assert_true(ResourceLoader.exists(str((busts.personnages as Dictionary).get("ndeye", ""))))
	assert_true((busts.feminins as Array).has("ndeye"))


func test_the_team_women_have_their_painted_busts() -> void:
	var busts: Dictionary = PortraitData2D.data()["bustes"]
	for who: String in ["nafi", "coumba", "abena"]:
		assert_true(ResourceLoader.exists(str((busts.personnages as Dictionary).get(who, ""))), who)
		assert_true((busts.feminins as Array).has(who), who)
