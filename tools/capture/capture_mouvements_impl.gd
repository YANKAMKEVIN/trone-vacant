extends RefCounted
## Une technique, son véritable porteur et trois phases natives ; aucun volume de remplacement.

const CASES := [
	["kame", "frapper_lance", "lance"], ["kame", "balayage", "lance"],
	["kame", "danse_des_lames", "sabre"], ["kame", "fracas", "masse"],
	["nafi", "frapper_fronde", "fronde"], ["nafi", "double_jet", "fronde"],
	["chasseur_archer", "fleche", ""], ["fatou", "frapper_couteau", "couteau"],
	["awa", "frapper_dagues", "dagues"],
	["alma", "soin", "baton"], ["alma", "foudre", "baton"],
	["alma", "rempart", "baton"], ["alma", "voile", "baton"],
	["alma", "lien", "baton"], ["alma", "vision", "baton"],
	["sanglier_noir", "boutoir", ""], ["kame", "lance_d_orage", "lance"]]
const OUT := "res://build/captures/mouvements"


func run(tree: SceneTree) -> void:
	HeroNames.flags = {"chapitre1.fini": true, "chapitre3.fini": true}
	DirAccess.make_dir_recursive_absolute(OUT)
	var manifest: Array = []
	var selected: PackedStringArray = []
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--techniques="):
			selected = arg.get_slice("=", 1).split(",")
	for item in CASES:
		if not selected.is_empty() and not item[1] in selected:
			continue
		var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
		var profile: Dictionary = battle.catalog.fighters[item[0]]
		var actor := Combatant.from_profile(item[0], profile, Combatant.ALLY, 0)
		actor.weapon = item[2]
		battle.fighters[0] = actor
		var stage := BattleStage.new()
		tree.root.add_child(stage)
		stage.build(battle)
		var director := BattleDirector.new(stage, battle)
		var plan := director.plan_of({"uid": actor.uid, "technique": item[1]})
		var tech := battle.catalog.technique(item[1])
		var target := "garde_essomba#1" \
			if String(tech.get("cible", "ennemi")).begins_with("ennemi") \
			else actor.uid
		var impact := [0.0]
		director.impact_ahead.connect(func(_a: String, _t: Array, t: float) -> void: impact[0] = t)
		var done := [false]
		var targets: Array[String] = [target]
		if String(tech.get("categorie", "")) == "liee":
			_play(director, plan, actor.uid, targets, done, true)
			# Sans saisie, le contact aligné reste lisible dans le corps du duo.
			var beats := LinkedPlay.aligned_beats(director, plan, actor.uid, "alma", targets)
			for beat in beats:
				if beat.get("impact", false):
					impact[0] = float(beat.a)
					break
		else:
			_play(director, plan, actor.uid, targets, done, false)
		var elapsed := 0.0
		for n in 3:
			var at := maxf(0.05, impact[0] + [-0.2, 0.04, 0.3][n])
			while elapsed < at:
				await tree.process_frame
				elapsed += tree.root.get_process_delta_time()
			await RenderingServer.frame_post_draw
			tree.root.get_texture().get_image().save_png("%s/%s_%d.png" % [OUT, item[1], n])
		while not done[0]:
			await tree.process_frame
		for frame in 12:
			await tree.process_frame
		manifest.append({"acteur": actor.uid, "technique": item[1], "arme": item[2],
			"impact_s": impact[0]})
		stage.queue_free()
		await tree.process_frame
		print("MOUVEMENT CAPTURÉ ", item[1])
	var file := FileAccess.open(OUT + "/mouvements.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(manifest, "\t"))
	tree.quit()


func _play(d: BattleDirector, plan: Dictionary, actor: String, targets: Array[String],
		done: Array, linked: bool) -> void:
	if linked:
		await d._cinematic(plan, actor, "alma", targets, func() -> void: pass)
	else:
		await d._action(plan, actor, targets, func() -> void: pass)
	done[0] = true
