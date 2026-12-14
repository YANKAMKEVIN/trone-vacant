extends SceneTree
## Captures de l'écran titre, du menu du royaume, d'Équipe, de la Maîtrise, du Sac, des Chroniques, des Serments et des Réglages pour relecture (PR), à la
## taille d'écran du S24 (2340 × 1080). Usage :
##   xvfb-run -a godot --path . --rendering-driver opengl3 --resolution 2340x1080 \
##       -s tools/capture/capture_menus.gd -- [--graphismes=haut]
## Emplacement de sauvegarde « capture » et réglages à part : rien du joueur n'est touché.

var boot: Node


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var tier := "haut"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--graphismes="):
			tier = arg.get_slice("=", 1)
	root.get_node("Settings").open("user://reglages_capture.json")
	var saves: Node = root.get_node("Saves")
	saves.open("capture")
	saves.reset(GameState.new())  # emplacement « capture » seulement
	boot = load("res://game/boot/boot.tscn").instantiate()
	boot.slot_override = "capture"
	root.add_child(boot)
	root.get_node("Graphics").apply(tier)
	DirAccess.make_dir_recursive_absolute("res://build/captures")
	await _until(func() -> bool: return boot.title != null and boot.title.is_shown())
	_save("titre_nouvelle")
	# Partie dans la salle du trône (le prologue d'une nouvelle partie ouvre sur une scène de récit).
	saves.state = GameState.new()
	saves.save_now()
	boot.start_place()
	await _until(func() -> bool: return boot.menu_layer != null and boot.warmup == null)
	await _wait(0.5)
	saves.state.play_time = 18 * 60.0
	var party: PartyState = saves.state.party
	party.add_member("alma")
	party.set_member_value("kame", "pv", 152)
	party.add_item("grand_baume", 1)
	party.add_item("sel_de_reveil", 2)
	party.add_item("tonique", 1)
	party.add_cauris(140)
	saves.state.flags["objet.demi_cle_aube"] = true
	# Au milieu du chapitre 1 : les Chroniques sont ouvertes et ont de quoi raconter.
	saves.state.flags["prologue.fini"] = true
	for id in ["prologue_01", "prologue_01_lit", "prologue_02", "prologue_03", "prologue_04",
			"prologue_05", "prologue_06", "prologue_07", "prologue_08", "ch1_01_porte", "ch1_02_foyer",
			"ch1_03_lance", "ch1_03_cour", "ch1_04_berger", "ch1_04_depart"]:
		saves.state.flags["recit." + id] = true
	saves.state.flags.merge({"ch1.tidiane": "sauve", "ch1.aveu": true, "secret.roi_01": true,
		"objectif": "Balayer le Cercle des Rois", "serments.ouverts": true, "province.hautes_savanes": true})
	var savanes := ProvinceAllegiance.load_province("hautes_savanes")
	for act in ["puits_muet", "fils_potiere", "jugement_mere"]:
		savanes.apply_act(saves.state.flags, act)
	# La Maîtrise (chapitre 2) : lance et sabre ouverts, Kamé au niveau 10, un cran pris.
	saves.state.flags.merge({"deblocage.maitrise": true, "deblocage.lance": true,
		"deblocage.sabre": true, "deblocage.feu": true})
	party.set_member_value("kame", "xp", 2430)
	party.set_mastery("kame", ["lance_1", "feu_1"] as Array[String])
	saves.save_now()
	boot.menu_layer.open()
	await _until(func() -> bool: return boot.menu_layer.menu.shown)
	_save("menu_royaume")
	await _screen("equipe")
	_save("equipe")
	var team = boot.menu_layer.menu.screen
	team.cards["alma"].pressed.emit(team.cards["alma"])
	await _wait(0.2)
	_save("equipe_choix")
	team.open_mastery("kame")
	await _wait(0.3)
	_save("maitrise")
	team.mastery_screen.touch("lance_2")
	await _wait(0.2)
	_save("maitrise_lecture")
	team.mastery_screen.leave()
	await _wait(0.2)
	await _back()
	await _screen("sac")
	_save("sac")
	var bag = boot.menu_layer.menu.screen
	bag.detail.use_button.pressed.emit()
	await _wait(0.2)
	_save("sac_cible")
	bag.show_tab("histoire")
	await _wait(0.2)
	_save("sac_histoire")
	await _back()
	await _screen("chroniques")
	_save("chroniques")
	var chronicles = boot.menu_layer.menu.screen
	chronicles.choose("prologue")
	await _wait(0.2)
	_save("chroniques_prologue")
	chronicles.show_tab("secrets")
	await _wait(0.2)
	_save("chroniques_secret")
	chronicles.show_tab("visages")
	chronicles.choose("ndoumbe")
	await _wait(0.2)
	_save("chroniques_visage")
	chronicles.choose("alma")
	await _wait(0.2)
	_save("chroniques_visage_alma")
	chronicles.show_tab("lexique")
	chronicles.choose("cle_aube")
	await _wait(0.2)
	_save("chroniques_lexique")
	await _back()
	await _screen("serments")
	_save("serments")
	await _back()
	boot.menu_layer.menu.open_entry("reglages")
	await _wait(0.6)
	_save("menu_ouverture")
	await _until(func() -> bool: return not boot.menu_layer.menu.busy)
	await _wait(0.3)
	_save("reglages")
	boot.menu_layer.menu.screen.controls["ecran_titre"].pressed.emit()
	await _until(func() -> bool: return boot.title != null and boot.title.is_shown())
	_save("titre_continuer")
	boot.title.press("nouvelle_partie")
	await _wait(0.3)
	_save("titre_confirmation")
	quit(0)


func _screen(id: String) -> void:
	boot.menu_layer.menu.open_entry(id)
	await _until(func() -> bool: return boot.menu_layer.menu.screen != null and not boot.menu_layer.menu.busy)
	await _wait(0.3)


func _back() -> void:
	boot.menu_layer.menu.go_back()
	await _until(func() -> bool: return boot.menu_layer.menu.screen == null and not boot.menu_layer.menu.busy)


func _until(done: Callable) -> void:
	while not done.call():
		await process_frame
	for i in 3:
		await process_frame


func _wait(seconds: float) -> void:
	await create_timer(seconds, true, false, true).timeout


func _save(name: String) -> void:
	var image := root.get_viewport().get_texture().get_image()
	image.save_png("res://build/captures/%s.png" % name)
	print("Capture : build/captures/%s.png" % name)
