extends RefCounted
## Une technique, son véritable porteur et trois phases natives ; aucun volume de remplacement.

const CASES := [
	["kame", "frapper_lance", "lance"], ["kame", "percee", "lance"], ["kame", "balayage", "lance"],
	["kame", "danse_des_lames", "sabre"], ["kame", "fracas", "masse"],
	["nafi", "frapper_fronde", "fronde"], ["nafi", "double_jet", "fronde"],
	["chasseur_archer", "fleche", ""], ["fatou", "frapper_couteau", "couteau"],
	["awa", "frapper_dagues", "dagues"],
	["alma", "soin", "baton"], ["alma", "foudre", "baton"],
	["alma", "rempart", "baton"], ["alma", "voile", "baton"],
	["alma", "lien", "baton"], ["alma", "vision", "baton"],
	["alma", "foudre_en_chaine", "baton"],
	["sanglier_noir", "boutoir", ""], ["kame", "lance_d_orage", "lance"],
	["arbaletrier", "tir_arbalete", ""], ["harponneur", "harpon", ""],
	["chasseur_bouclier", "frapper_garde", ""], ["aigle_cretes", "pique", ""],
	["couleuvre_epreuve", "anneaux_d_epreuve", ""],
	["archer_lance", "volee", ""], ["chasseur_archer", "volee_chasse", ""],
	["archer_fleuve", "volee_fleuve", ""], ["archer_col", "volee_du_col", ""],
	["tchami", "tir_precis", ""], ["garde_forge", "coup_de_bouclier", ""],
	["garde_peage", "bouclier_peage", ""], ["soldat_fort", "coup_de_bouclier_fort", ""],
	["porte_bouclier", "mur_de_boucliers", ""]]
const OUT := "res://build/captures/mouvements"
var _clock: float = 0.0


func run(tree: SceneTree) -> void:
	tree.process_frame.connect(func() -> void: _clock += tree.root.get_process_delta_time())
	var child := "--enfant" in OS.get_cmdline_user_args()
	HeroNames.flags = {} if child else {"chapitre1.fini": true, "chapitre3.fini": true}
	DirAccess.make_dir_recursive_absolute(OUT)
	var control := "--controle" in OS.get_cmdline_user_args()
	var film := "--film" in OS.get_cmdline_user_args()
	var manifest: Array = []
	var cases: Array = CASES.duplicate()
	var chained := "--originaux" in OS.get_cmdline_user_args()
	var shared_stage: BattleStage
	var shared_battle: Battle
	var shared_court: Place
	var out := OUT + "/enfant" if child else OUT
	if chained:
		out = "res://build/captures/lance_originaux"
		var originals: Array = []
		for item in cases:
			if item[0] == "kame" and item[1] in AuthoredCombatClips.data().figures.kame.techniques:
				originals.append(item)
		cases = originals
	DirAccess.make_dir_recursive_absolute(out)
	RenderingServer.render_loop_enabled = film
	if "--catalogue" in OS.get_cmdline_user_args():
		cases = DataFile.load_dict("res://build/qualite_catalogue.json").cas
		out = "res://build/captures/catalogue_qualite"
		DirAccess.make_dir_recursive_absolute(out)
	if control:
		out = "res://build/controle_mouvements"
		DirAccess.make_dir_recursive_absolute(out)
	var selected: PackedStringArray = []
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--techniques="):
			selected = arg.get_slice("=", 1).split(",")
	for item in cases:
		if not selected.is_empty() and not item[1] in selected:
			continue
		var catalog := BattleCatalog.shared()
		catalog.techniques.merge(PracticeFormation.data().techniques)
		var battle := shared_battle if shared_battle != null else Battle.create(catalog, "essai_gardes", 17)
		var profile: Dictionary = battle.catalog.fighters[item[0]]
		var actor := battle.find(String(item[0]))
		if actor == null:
			actor = Combatant.from_profile(item[0], profile, Combatant.ALLY, 0)
			battle.fighters[0] = actor
		actor.weapon = item[2]
		var stage := shared_stage if shared_stage != null else BattleStage.new()
		var court: Place = shared_court
		if shared_stage == null:
			if "--cour" in OS.get_cmdline_user_args():
				court = make_court(tree)
				stage.process_mode = Node.PROCESS_MODE_ALWAYS
				court.add_child(stage)
			else:
				tree.root.add_child(stage)
			stage.build(battle, court == null)
			if chained:
				shared_stage = stage
				shared_battle = battle
				shared_court = court
		var director := BattleDirector.new(stage, battle)
		var plan := director.plan_of({"uid": actor.uid, "technique": item[1]})
		var tech := battle.catalog.technique(item[1])
		var targets := _targets(battle, actor.uid, String(tech.get("cible", "ennemi")))
		var started := _clock
		var impact := [-1.0]
		director.impact_ahead.connect(func(_a: String, _t: Array, t: float) -> void:
			impact[0] = _clock - started + t)
		director.impact_retimed.connect(func(t: float) -> void:
			if impact[0] < 0.0:
				impact[0] = _clock - started + t)
		if tech.has("puissance"):
			director.impact_reached.connect(func(attacker: String, hit: Array, _k: int, _at: int) -> void:
				for uid: String in hit:
					stage.play_hit(uid, false, attacker))
		var done := [false]
		var contacts: Array[float] = []
		var travel: Array = []
		if chained and not control:
			_travel_frames(tree, stage.figure(actor.uid), done, contacts, out, item[1], travel)
		director.impact_reached.connect(func(_a: String, _t: Array, _k: int, _at: int) -> void:
			contacts.append(_clock - started))
		if String(tech.get("categorie", "")) == "liee":
			_play(director, plan, actor.uid, targets, done, true)
		else:
			_play(director, plan, actor.uid, targets, done, false)
		while impact[0] < 0.0 and not done[0]:
			await tree.process_frame
		var phases: Array[float] = []
		for n in 3:
			var at := maxf(0.05, impact[0] + [-0.2, 0.04, 0.3][n])
			while _clock - started < at:
				await tree.process_frame
			if not control:
				RenderingServer.render_loop_enabled = true
				await RenderingServer.frame_post_draw
				tree.root.get_texture().get_image().save_png("%s/%s_%d.png" % [out, item[1], n])
				RenderingServer.render_loop_enabled = film
			phases.append(_clock - started)
		while not done[0]:
			await tree.process_frame
		if not chained:
			for frame in 12:
				await tree.process_frame
		var model := AuthoredCombat3D.body(stage.figure(actor.uid))
		var original := "" if model == null else AuthoredCombatClips.name_of(
			BattleMotions.usage(str(item[1]), str(item[2]), str(plan.geste)), model.player)
		manifest.append({"clip_original": original, "acteur": actor.uid, "technique": item[1], "arme": item[2],
			"figure": CharacterModel.figure_for(String(profile.get("figure", ""))),
			"impact_s": impact[0], "contacts_s": contacts, "phases_s": phases, "trajet": travel,
			"meme_corps": chained, "corps_id": str(stage.figure(actor.uid).get_instance_id()),
			"preuve": item[3] if item.size() > 3 else "personnage",
			"rendu": not control})
		if not chained:
			if court != null:
				court.queue_free()
			else:
				stage.queue_free()
			await tree.process_frame
		print("MOUVEMENT CONTRÔLÉ " if control else "MOUVEMENT CAPTURÉ ", item[1])
	if shared_stage != null:
		if shared_court != null:
			shared_court.queue_free()
		else:
			shared_stage.queue_free()
		await tree.process_frame
	var file := FileAccess.open(out + "/mouvements.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(manifest, "\t"))
	RenderingServer.render_loop_enabled = true
	tree.quit()


## Preuve du déplacement complet : deux appuis d'avance et deux de retrait, sans raccourci.
func _travel_frames(tree: SceneTree, actor: Node3D, done: Array, contacts: Array[float],
		out: String, technique: String, frames: Array) -> void:
	var feet := BattleFootwork.of(actor)
	var home := actor.position
	var next := 0
	# Première pose du nouvel équipement : ne pas masquer un ancien retour encore actif.
	await tree.process_frame
	await RenderingServer.frame_post_draw
	tree.root.get_texture().get_image().save_png("%s/%s_raccord.png" % [out, technique])
	while not done[0]:
		await tree.process_frame
		var returning := not contacts.is_empty()
		if next < 2 and returning:
			break  # approche absente : le validateur doit refuser cette preuve
		if returning and not _retreat_started(actor):
			continue  # l'appui du contact peut rester actif avant le vrai retrait
		if next >= 4 or returning != (next >= 2) or not feet.active:
			continue
		if feet.progress < [0.3, 0.7][next % 2] or actor.position.distance_to(home) < 0.05:
			continue
		await RenderingServer.frame_post_draw
		var label: String = ["avance_1", "avance_2", "retrait_1", "retrait_2"][next]
		tree.root.get_texture().get_image().save_png("%s/%s_%s.png" % [out, technique, label])
		frames.append({"phase": label, "progression": feet.progress,
			"distance_depart_m": actor.position.distance_to(home)})
		next += 1


func _retreat_started(actor: Node3D) -> bool:
	if not actor.has_meta("retour_combat"):
		return false
	var retreat := actor.get_meta("retour_combat") as Tween
	return retreat != null and retreat.is_running()


func make_court(tree: SceneTree) -> Place:
	Saves.open("capture_lance_originale")
	var state := Boot.debug_state("chapitre1")
	state.place = "cour_armes"
	state.moment = "matin"
	# L'arrivée différée du récit ne doit pas créer un nouveau voile après notre masquage.
	ChapterCards.mark_seen(state.flags)
	Saves.reset(state)
	var court := Place.create(state)
	court.process_mode = Node.PROCESS_MODE_DISABLED
	tree.root.add_child(court)
	court.player.visible = false
	# Le carton de chapitre a son propre calque noir, distinct du dialogue.
	for layer: CanvasLayer in court.find_children("*", "CanvasLayer", true, false):
		layer.visible = false
	return court


func _play(d: BattleDirector, plan: Dictionary, actor: String, targets: Array[String],
		done: Array, linked: bool) -> void:
	if linked:
		await d._cinematic(plan, actor, "alma", targets, func() -> void: pass)
	else:
		await d._action(plan, actor, targets, func() -> void: pass)
	done[0] = true


func _targets(battle: Battle, actor: String, kind: String) -> Array[String]:
	var enemies: Array[String] = []
	var allies: Array[String] = []
	for c in battle.fighters:
		if c.active:
			(allies if c.is_ally() else enemies).append(c.uid)
	var result: Array[String] = []
	if kind == "soi":
		result.append(actor)
	elif kind.begins_with("allie"):
		result.assign(allies if kind == "allies" else allies.slice(0, 1))
	elif kind in ["ennemis", "ennemis_rebond", "ennemis_arriere"]:
		result.assign(enemies)
	elif kind in ["deux_ennemis", "ennemi_adjacent"]:
		result.assign(enemies.slice(0, 2))
	else:
		result.assign(enemies.slice(0, 1))
	return result
