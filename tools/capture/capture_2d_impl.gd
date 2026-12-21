extends RefCounted
## Corps de [code]capture_2d.gd[/code] (chargé après les autoloads).


func run(tree: SceneTree) -> void:
	var start := "prologue"
	var out := "res://build/captures/deux_d.png"
	var hide_story := false
	var at := Vector2.INF
	var place_id := ""
	var flags := {}
	var fight := ""
	var alert := ""
	var moment := ""
	var show_map := false
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--depart="):
			start = arg.get_slice("=", 1)
		elif arg.begins_with("--sortie="):
			out = arg.get_slice("=", 1)
		elif arg.begins_with("--heros="):
			var xy := arg.get_slice("=", 1).split(",")
			at = Vector2(float(xy[0]), float(xy[1]))
		elif arg.begins_with("--lieu="):
			place_id = arg.get_slice("=", 1)
		elif arg.begins_with("--drapeaux="):
			# --drapeaux=eclairage:nuit,recit.prologue_05 : texte après « : », sinon vrai.
			for pair in arg.get_slice("=", 1).split(","):
				flags[pair.get_slice(":", 0)] = pair.get_slice(":", 1) if pair.contains(":") else true
		elif arg.begins_with("--moment="):
			moment = arg.get_slice("=", 1)
		elif arg.begins_with("--combat="):
			fight = arg.get_slice("=", 1)
		elif arg.begins_with("--alerte="):
			alert = arg.get_slice("=", 1)
		elif arg.begins_with("--langue="):
			I18n.set_language(arg.get_slice("=", 1))
		elif arg == "--carte":
			show_map = true  # la carte du royaume (voyage), posée sur le lieu
		elif arg == "--sans-recit":
			hide_story = true
	var state: GameState = Boot.debug_state(start)
	if not place_id.is_empty():
		state.place = place_id
		state.position = Vector3.ZERO
	state.flags.merge(flags, true)
	if not moment.is_empty():
		state.moment = moment
	var place := Place2D.create(state)
	tree.root.add_child(place)
	if at != Vector2.INF:
		place.hero.position = at
	for i in 120:
		await tree.process_frame
	if hide_story or not fight.is_empty():
		# Les animations d'ouverture d'un chapitre (motion design) sont passées, l'une après l'autre.
		for i in 240:
			if is_instance_valid(place.story.motion):
				place.story.motion.skip()
			await tree.process_frame
	if not fight.is_empty():
		# --combat=<groupe> : le combat du lieu, l'IA joue l'équipe, capture au premier tour.
		var field := place.get_node("Rencontres") as EncounterField2D
		place.story.layer.visible = false
		field.autoplay = true
		field.with_curtain = false  # sinon le combat s'ouvre après la prise
		var g := field.group(fight)
		if g.is_empty():  # combat du récit (pas un groupe du lieu) : la rencontre par son id
			g = {"id": fight, "rencontre": fight}
		field.engage(g, "normal")
		field.battle_scene.stage.speed = 1.0
		for i in 25:
			await tree.process_frame
	if show_map:
		place.story.layer.visible = false
		place.scenes.release()
		var layer := CanvasLayer.new()
		layer.layer = 20
		place.add_child(layer)
		layer.add_child(JourneyScreen.create(place.state, true))
		for i in 60:
			await tree.process_frame
		await tree.create_timer(2.0).timeout  # l'ouverture de la carte se fait au temps, pas aux images
	if hide_story:
		place.story.layer.visible = false
		# Le cadre d'une scène en cours (levé pour laisser place au panneau, ombre basse) : la caméra
		# revient à la marche, comme pendant l'exploration.
		place.scenes.release()
		for i in 150:
			await tree.process_frame
	if not alert.is_empty():
		# --alerte=<groupe> : le temps d'alerte des gardes du poste, pris quand les « ! » sont posés.
		var posts := (place.get_node("Rencontres") as EncounterField2D).posts
		posts.alert(alert)
		for i in 20:
			await tree.process_frame
	await tree.process_frame
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out.get_base_dir()))
	tree.root.get_viewport().get_texture().get_image().save_png(out)
	print("Capture : ", out)
	tree.quit(0)
