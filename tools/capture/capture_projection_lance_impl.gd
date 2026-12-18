extends RefCounted
## Preuve isolée du vrai Trait du père : aucun geste ou jugement imposé par le banc.
const OUT := "res://build/captures/projection_lance"
var output := OUT
var technique := "trait_du_pere"
var targets: Array[String] = []
var stage: BattleStage
var battle: Battle
var hud: BattleHud
var seconds := 0.0
var control := false
var photos: Array[Dictionary] = []

var tree: SceneTree
var root: Window

func run(target_tree: SceneTree) -> void:
	tree = target_tree
	root = tree.root
	control = "--controle" in OS.get_cmdline_user_args()
	RenderingServer.render_loop_enabled = not control
	if "--cercle" in OS.get_cmdline_user_args():
		technique = "cercle_de_lance"
		output = "res://build/captures/cercle_lance"
	if "--garde" in OS.get_cmdline_user_args():
		technique = "garde_lointaine"
		output = "res://build/captures/garde_lointaine"
	if control:
		root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
		root.content_scale_size = Vector2i(1280, 720)
	tree.process_frame.connect(func() -> void: seconds += root.get_process_delta_time())
	DirAccess.make_dir_recursive_absolute(output)
	I18n.set_language("fr")
	Graphics.setup("haut")
	var helper = load("res://tools/capture/capture_mouvements_impl.gd").new()
	var court: Place = helper.make_court(tree)
	HeroNames.flags = {"chapitre1.fini": true}
	battle = Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	var hero := battle.find("kame")
	battle.fighters.assign([hero])
	hero.techniques.append(technique) # banc seul ; aucun déblocage de campagne
	hero.energy = 100
	for i in (1 if technique == "trait_du_pere" else 4):
		var guard := Combatant.from_profile("garde_essomba", battle.catalog.fighters.garde_essomba,
			Combatant.ENEMY, i)
		guard.uid = "garde_essomba#%d" % (i + 1)
		guard.display_name += " " + String.chr(65 + i)
		guard.row = "avant" if i < 2 else "arriere"
		guard.hp = 900
		guard.max_hp = 900
		battle.fighters.append(guard)
		targets.append(guard.uid)
	battle.start()
	battle.current = hero
	stage = BattleStage.new()
	stage.process_mode = Node.PROCESS_MODE_ALWAYS
	court.add_child(stage)
	stage.build(battle, false)
	Graphics.apply_to_scene(court)
	var layer := CanvasLayer.new()
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	court.add_child(layer)
	hud = BattleHud.new()
	layer.add_child(hud)
	hud.setup(battle, stage)
	for i in 35: await tree.process_frame
	hud.ask(hero)
	if not await menu_ready(): return
	await photo("menu")
	hud.hide_actions()
	var d := BattleDirector.new(stage, battle)
	var command := BattleAction.make("technique", "kame", technique, targets)
	var done := [false]
	var events: Array[Dictionary] = []
	var contacts: Array[float] = []
	var origin := stage.figure("kame").position
	var max_drift := 0.0
	var recovery_after := float(SpearProjection3D.data(technique).geste.get("recuperation_s", 1.15))
	var seen := {}
	var homes := {}
	var reactions := {}
	for uid in targets:
		homes[uid] = stage.figure(uid).position
		reactions[uid] = 0.0
	d.impact_reached.connect(func(_a: String, _t: Array, _beat: int, _at: int) -> void:
		contacts.append(seconds)
		photo("impact"))
	play(d, command, done, events)
	while not done[0]:
		await tree.process_frame
		if seconds > 12:
			push_error("Le pilote de projection n'a pas terminé son action")
			tree.quit(1)
			return
		max_drift = maxf(max_drift, stage.figure("kame").position.distance_to(origin))
		for uid in targets:
			reactions[uid] = maxf(float(reactions[uid]), stage.figure(uid).position.distance_to(homes[uid]))
		var clock := stage.figure("kame").get_node_or_null("GesteAdulte") as AdultSpearClock3D
		if clock != null and clock.elapsed > 0.3 and not seen.has("preparation"):
			seen.preparation = true
			await photo("preparation")
		var visuals := projected()
		if not visuals.is_empty() and float(visuals[0].get("progress")) > 0.35 and not seen.has("projection"):
			seen.projection = true
			await photo("projection")
		if clock != null and clock.elapsed > recovery_after and not seen.has("recuperation"):
			seen.recuperation = true
			await photo("recuperation")
	for i in 15: await tree.process_frame
	hud.ask(hero)
	if not await menu_ready(): return
	await photo("garde_fin")
	var returns := {}
	for uid in targets: returns[uid] = stage.figure(uid).position.distance_to(homes[uid])
	var result := {"cibles": targets, "reactions_m": reactions, "retours_cibles_m": returns,
		"rendu": not control, "duree_s": seconds, "images": photos,
		"contacts_s": contacts, "derive_max_m": max_drift, "energie": hero.energy,
		"events": events, "graphismes": Graphics.tier, "technique": technique,
		"modele": AuthoredCombat3D.body(stage.figure("kame")).model_path,
		"limites": "Pilote adulte 3D, déblocage réservé au banc ; pas une campagne ni mesure FPS."}
	FileAccess.open(output + "/projection.json", FileAccess.WRITE).store_string(JSON.stringify(result, "\t"))
	print("PROJECTION LANCE : ", seconds, " s ; dérive=", max_drift, " ; énergie=", hero.energy)
	tree.quit()

func play(d: BattleDirector, command: BattleAction, done: Array, events: Array[Dictionary]) -> void:
	await d.play(BattleDefense.preview(battle, command), [] as Array[Dictionary], func() -> void:
		events.assign(battle.perform(command))
		var presenter := BattleScene.new()
		presenter.battle = battle
		presenter.stage = stage
		presenter.hud = hud
		presenter.show_impact(events)
		presenter.free())
	done[0] = true

func photo(label: String) -> void:
	var record := {"nom": label, "temps_s": seconds}
	if label in ["menu", "garde_fin"]:
		record.alpha_menu = hud.actions.modulate.a
		var figure := stage.figure("kame")
		var skeleton := BattleEquipment.skeleton_of(figure)
		skeleton.force_update_all_bone_transforms()
		var points := {}
		for bone in ["LeftFoot", "RightFoot", "Hips", "Head", "LeftHand"]:
			points[bone] = skeleton.to_global(skeleton.get_bone_global_pose(
				DialoguePose.bone_of(skeleton, bone)).origin)
		var spear := figure.find_child("Arme_lance", true, false) as MeshInstance3D
		var shaft := spear.global_basis.y.normalized()
		record.posture = {"ecart_pieds_m": points.LeftFoot.distance_to(points.RightFoot),
			"bassin_y_m": points.Hips.y - figure.global_position.y,
			"tete_y_m": points.Head.y - figure.global_position.y,
			"taille_m": float(figure.get_meta("taille", 1.6)),
			"prise_main_m": (points.LeftHand - spear.global_position).cross(shaft).length()}
	if label == "projection":
		record.projectiles = []
		record.fronts = 0
		for visual in projected():
			if visual is FxSpearFront:
				record.fronts += 1
				record.front_version = 2
				record.zone_front = (visual as FxSpearFront).zone.duplicate(true)
			var points: Array = (visual as FxSpearFront).targets if visual is FxSpearFront else [visual.get("target")]
			for target: Vector3 in points:
				var ray := projectile_record(visual, target)
				if visual is FxSpearFront: ray.couvert = (visual as FxSpearFront).contains(target)
				record.projectiles.append(ray)
		if not record.projectiles.is_empty():
			record.progression = record.projectiles[0].progression
			record.points_ecran = record.projectiles[0].points_ecran
	photos.append(record)
	if not control:
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(output + "/" + label + ".png")

## Une capture au lancement du fondu montrait des commandes presque invisibles.
func menu_ready() -> bool:
	for i in 60:
		if hud.actions.modulate.a > 0.99: return true
		await tree.process_frame
	push_error("Le menu n'a pas terminé son entrée avant la capture")
	tree.quit(1)
	return false

func projected() -> Array[Node3D]:
	var out: Array[Node3D] = []
	for child in stage.fx.get_children():
		if child is FxSpearProjection or child is FxSpearArc or child is FxSpearFront: out.append(child)
	return out

func projectile_record(visual: Node3D, target: Vector3) -> Dictionary:
	var victim := ""
	for uid in targets:
		var chest := stage.figure(uid).position + Vector3.UP * float(stage.figure(uid).get_meta("taille")) * .6
		if target.distance_to(chest) < .001: victim = uid
	var points: Array = []
	for point: Vector3 in [visual.get("source"), target]:
		var world := stage.to_global(point)
		var uv := stage.camera.unproject_position(world) / root.get_visible_rect().size
		points.append([uv.x, uv.y, stage.camera.is_position_behind(world)])
	var from: Vector3 = visual.get("source")
	return {"cible": victim, "progression": visual.get("progress"), "points_ecran": points,
		"source_m":[from.x,from.y,from.z], "cible_m":[target.x,target.y,target.z]}
