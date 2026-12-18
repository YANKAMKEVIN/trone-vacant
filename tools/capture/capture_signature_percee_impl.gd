extends RefCounted
const OUT := "res://build/captures/signature_percee"
var tree: SceneTree
var control := false
var clock := 0.0
var photos: Array[Dictionary] = []
var actions: Array[Dictionary] = []

func run(target: SceneTree) -> void:
	tree = target
	control = "--controle" in OS.get_cmdline_user_args()
	RenderingServer.render_loop_enabled = not control
	tree.process_frame.connect(func() -> void: clock += tree.root.get_process_delta_time())
	DirAccess.make_dir_recursive_absolute(OUT)
	I18n.set_language("fr")
	Graphics.setup("haut")
	var helper = load("res://tools/capture/capture_mouvements_impl.gd").new()
	var court: Place = helper.make_court(tree)
	for adult in [false, true]:
		HeroNames.flags = {"chapitre1.fini": true} if adult else {}
		var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
		var hero := battle.find("kame")
		var guard := battle.find("garde_essomba#1")
		battle.fighters.assign([hero, guard])
		battle.start()
		guard.max_hp = int(SpearStorm3D.data().banc.pv_cible)
		guard.hp = guard.max_hp
		var stage := BattleStage.new()
		stage.process_mode = Node.PROCESS_MODE_ALWAYS
		court.add_child(stage)
		stage.build(battle, false)
		Graphics.apply_to_scene(court)
		var layer := CanvasLayer.new()
		layer.process_mode = Node.PROCESS_MODE_ALWAYS
		court.add_child(layer)
		var hud := BattleHud.new()
		layer.add_child(hud)
		hud.setup(battle, stage)
		await frames(int(SpearStorm3D.data().banc.attente_images))
		if not adult:
			await action(stage, battle, hud, "frapper_lance", "ordinaire", 1.0)
			await action(stage, battle, hud, "percee", "foudre_enfant", 1.0)
		else:
			await action(stage, battle, hud, "percee", "foudre_adulte", 1.0)
			await action(stage, battle, hud, "percee", "foudre_adulte_x2", 2.0)
		stage.queue_free()
		layer.queue_free()
		await frames(2)
	var result := {"rendu": not control, "graphismes": Graphics.tier, "duree_s": clock,
		"camera": "jeu, sans remplacement", "actions": actions, "images": photos,
		"banc": "présentation isolée, cible à 900 PV pour lire les réactions ; aucun déblocage de campagne"}
	FileAccess.open(OUT + "/signature.json", FileAccess.WRITE).store_string(JSON.stringify(result, "\t"))
	print("SIGNATURE PERCÉE : ", actions.size(), " actions, durée=", clock)
	tree.quit()

func action(stage: BattleStage, battle: Battle, hud: BattleHud, id: String,
		label: String, rate: float) -> void:
	stage.speed = rate
	var hero := battle.find("kame")
	hero.energy = 100
	hero.imprint = "" if id == "frapper_lance" else "foudre"
	battle.current = hero
	hud.refresh()
	hud.ask(hero)
	await frames(18)
	await photo(label + "_menu")
	hud.hide_actions()
	var figure := stage.figure(hero.uid)
	var body := AuthoredCombat3D.body(figure)
	var home := figure.transform
	var d := BattleDirector.new(stage, battle)
	var command := BattleAction.make("technique", hero.uid, id, ["garde_essomba#1"])
	var done := [false]
	var saved: Array[Dictionary] = []
	var contacts: Array[float] = []
	var begin := clock
	var motion := []
	observe(stage, figure, label, done, motion)
	d.impact_reached.connect(func(_a: String, _v: Array, _k: int, _t: int) -> void:
		contacts.append(clock - begin)
		photo(label + "_contact")
		recoil(stage, label))
	play(d, BattleDefense.preview(battle, command), command, hud, done, saved)
	while not done[0]:
		await frames(1)
	await photo(label + "_garde")
	actions.append({"nom": label, "technique": id, "adulte": CharacterAge.is_adult("kame"),
		"vitesse": rate, "contacts_s": contacts, "debut_s": begin, "fin_s": clock,
		"phases": figure.get_meta("signature_phases", []), "moments": motion,
		"corps_id": str(body.get_instance_id()), "derive_m": figure.position.distance_to(home.origin),
		"modele": body.model_path,
		"energie": hero.energy, "consequences": saved.map(func(e: Dictionary) -> String: return str(e.type)),
		"degats": saved.filter(func(e: Dictionary) -> bool: return e.type == "degats"),
		"nettoye": stage.get_node_or_null("PerceeFoudre") == null})
	await frames(18)

func play(d: BattleDirector, intent: Dictionary, command: BattleAction,
		hud: BattleHud, done: Array, saved: Array[Dictionary]) -> void:
	await d.play(intent, [] as Array[Dictionary], func() -> void:
		saved.assign(d.battle.perform(command))
		var presenter := BattleScene.new()
		presenter.battle = d.battle
		presenter.stage = d.stage
		presenter.hud = hud
		presenter.show_impact(saved)
		presenter.free())
	done[0] = true

func observe(stage: BattleStage, figure: Node3D, label: String, done: Array, saved: Array) -> void:
	var taken := {}
	while not done[0]:
		await frames(1)
		var storm := stage.get_node_or_null("PerceeFoudre") as SpearStorm3D
		if storm == null:
			continue
		var phase := ""
		if storm.phases == ["preparation"] and storm.visual.power > 0.55:
			phase = "preparation"
		elif "execution" in storm.phases and not "contact" in storm.phases \
				and figure.position.distance_to(stage.home_of("kame").origin) > 0.5:
			phase = "execution"
		elif "recuperation" in storm.phases:
			phase = "recuperation"
		if phase != "" and not taken.has(phase):
			taken[phase] = true
			saved.append({"phase": phase, "t": clock})
			await photo(label + "_" + phase)

func recoil(stage: BattleStage, label: String) -> void:
	await frames(3)
	await photo(label + "_recul")

func frames(count: int) -> void:
	for i in count:
		await tree.process_frame

func photo(label: String) -> void:
	photos.append({"nom": label, "temps_s": clock})
	if not control:
		await RenderingServer.frame_post_draw
		tree.root.get_texture().get_image().save_png(OUT + "/" + label + ".png")
