extends RefCounted
## Preuve isolée du vrai Trait du père : aucun geste ou jugement imposé par le banc.
const OUT := "res://build/captures/projection_lance"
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
	tree.process_frame.connect(func() -> void: seconds += root.get_process_delta_time())
	DirAccess.make_dir_recursive_absolute(OUT)
	I18n.set_language("fr")
	Graphics.setup("haut")
	var helper = load("res://tools/capture/capture_mouvements_impl.gd").new()
	var court: Place = helper.make_court(tree)
	HeroNames.flags = {"chapitre1.fini": true}
	battle = Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	var hero := battle.find("kame")
	var guard := battle.find("garde_essomba#1")
	battle.fighters.assign([hero, guard])
	hero.techniques.append("trait_du_pere") # banc seul ; aucun déblocage de campagne
	hero.energy = 100
	guard.hp = 900
	guard.max_hp = 900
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
	var command := BattleAction.make("technique", "kame", "trait_du_pere", [guard.uid])
	var done := [false]
	var events: Array[Dictionary] = []
	var contacts: Array[float] = []
	var origin := stage.figure("kame").position
	var max_drift := 0.0
	var seen := {}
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
		var clock := stage.figure("kame").get_node_or_null("GesteAdulte") as AdultSpearClock3D
		if clock != null and clock.elapsed > 0.3 and not seen.has("preparation"):
			seen.preparation = true
			await photo("preparation")
		var visual := d.fx.get_node_or_null("TraitAncestral") as FxSpearProjection
		if visual != null and visual.progress > 0.35 and not seen.has("projection"):
			seen.projection = true
			await photo("projection")
		if clock != null and clock.elapsed > 1.15 and not seen.has("recuperation"):
			seen.recuperation = true
			await photo("recuperation")
	for i in 15: await tree.process_frame
	hud.ask(hero)
	if not await menu_ready(): return
	await photo("garde_fin")
	var result := {"rendu": not control, "duree_s": seconds, "images": photos,
		"contacts_s": contacts, "derive_max_m": max_drift, "energie": hero.energy,
		"events": events, "graphismes": Graphics.tier, "technique": "trait_du_pere",
		"modele": AuthoredCombat3D.body(stage.figure("kame")).model_path,
		"limites": "Pilote adulte 3D, déblocage réservé au banc ; pas une campagne ni mesure FPS."}
	FileAccess.open(OUT + "/projection.json", FileAccess.WRITE).store_string(JSON.stringify(result, "\t"))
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
	var visual := stage.fx.get_node_or_null("TraitAncestral") as FxSpearProjection
	if visual != null:
		record.progression = visual.progress
		record.points_ecran = []
		for point in [visual.source, visual.target]:
			var world := stage.to_global(point)
			var uv := stage.camera.unproject_position(world) / root.get_visible_rect().size
			record.points_ecran.append([uv.x, uv.y, stage.camera.is_position_behind(world)])
	photos.append(record)
	if not control:
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OUT + "/" + label + ".png")

## Une capture au lancement du fondu montrait des commandes presque invisibles.
func menu_ready() -> bool:
	for i in 60:
		if hud.actions.modulate.a > 0.99: return true
		await tree.process_frame
	push_error("Le menu n'a pas terminé son entrée avant la capture")
	tree.quit(1)
	return false
