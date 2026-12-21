extends RefCounted
## Corps de [code]trailer_2d.gd[/code] (chargé après les autoloads) ; plans dans `data/boutique/bande_annonce.json`.


func run(tree: SceneTree) -> void:
	var plan_id := ""
	var out := "res://build/trailer/depart.txt"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--plan="):
			plan_id = arg.get_slice("=", 1)
		elif arg.begins_with("--sortie="):
			out = arg.get_slice("=", 1)
		elif arg.begins_with("--langue="):
			I18n.set_language(arg.get_slice("=", 1))
	var plan := {}
	var doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/boutique/bande_annonce.json"))
	for p in doc["plans"]:
		if str(p["id"]) == plan_id:
			plan = p
	if plan.is_empty():
		push_error("Plan inconnu : " + plan_id)
		tree.quit(2)
		return
	var fps := float(doc.get("fps", 30))
	var state: GameState = Boot.debug_state(str(plan.get("depart", "prologue")))
	if plan.has("lieu"):
		state.place = str(plan["lieu"])
		state.position = Vector3.ZERO
	var place := Place2D.create(state)
	tree.root.add_child(place)
	if plan.has("heros"):
		place.hero.position = Vector2(float(plan["heros"][0]), float(plan["heros"][1]))
	for i in int(plan.get("attente", 120)):  # « attente » court : la prise commence avec l'arrivée (carton de chapitre)
		await tree.process_frame
	if place.coach != null:
		place.coach.visible = false  # pas d'aide contextuelle dans la bande-annonce
	var hide_story := bool(plan.get("sans_recit", false))
	var fight := str(plan.get("combat", ""))
	if hide_story or not fight.is_empty():
		for i in 240:
			if is_instance_valid(place.story.motion):
				place.story.motion.skip()
			await tree.process_frame
	if hide_story:
		place.story.layer.visible = false
		place.scenes.release()
		for i in 150:
			await tree.process_frame
	if not fight.is_empty():
		var field := place.get_node("Rencontres") as EncounterField2D
		place.story.layer.visible = false
		field.autoplay = true
		field.with_curtain = false
		var g := field.group(fight)
		if g.is_empty():
			g = {"id": fight, "rencontre": fight}
		field.engage(g, "normal")
		field.battle_scene.stage.speed = 1.0
		for i in 25:
			await tree.process_frame
	if bool(plan.get("carte", false)):
		place.story.layer.visible = false
		place.scenes.release()
		var layer := CanvasLayer.new()
		layer.layer = 20
		place.add_child(layer)
		layer.add_child(JourneyScreen.create(place.state, true))
		for i in 60:
			await tree.process_frame
		await tree.create_timer(2.0).timeout  # l'ouverture de la carte se fait au temps : la prise commence carte posée
	# La prise commence ici : l'image de départ est notée pour le montage.
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out.get_base_dir()))
	var f := FileAccess.open(out, FileAccess.WRITE)
	f.store_string(str(Engine.get_frames_drawn()))
	f.close()
	var frames := int(round(float(plan["duree"]) * fps))
	var walk: Array = plan.get("marche", [])
	var seg := 0
	var seg_end := 0
	for i in frames:
		if i >= seg_end and seg < walk.size():
			var s: Array = walk[seg]
			place.hero.forced_input = Vector2(float(s[0]), float(s[1])).normalized()
			seg_end += int(round(float(s[2]) * fps))
			seg += 1
		await tree.process_frame
	place.hero.forced_input = Vector2.ZERO
	print("Prise : ", plan_id, " ", frames, " images")
	tree.quit(0)
