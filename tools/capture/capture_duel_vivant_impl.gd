extends RefCounted
## Banc de présentation : un duel isolé dans la vraie cour, règles et corps du jeu.
const OUT := "res://build/captures/duel_vivant"
var _tree: SceneTree
var _control: bool
var _clock := 0.0
var _shots: Array[Dictionary] = []
var _actions: Array[Dictionary] = []


func run(tree: SceneTree) -> void:
	_tree = tree
	_control = "--controle" in OS.get_cmdline_user_args()
	RenderingServer.render_loop_enabled = not _control
	DirAccess.make_dir_recursive_absolute(OUT)
	_tree.process_frame.connect(func() -> void: _clock += _tree.root.get_process_delta_time())
	HeroNames.flags = {}
	I18n.set_language("fr")
	var helper = load("res://tools/capture/capture_mouvements_impl.gd").new()
	var court: Place = helper.make_court(tree)
	var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	var hero := battle.find("kame")
	var guard := battle.find("garde_essomba#1")
	battle.fighters.assign([hero, guard])
	battle.start()
	var stage := BattleStage.new()
	stage.process_mode = Node.PROCESS_MODE_ALWAYS
	court.add_child(stage)
	stage.build(battle, false)
	var layer := CanvasLayer.new()
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	court.add_child(layer)
	var hud := BattleHud.new()
	layer.add_child(hud)
	hud.setup(battle, stage)
	hud.ask(hero)
	await _frames(8)
	var body := AuthoredCombat3D.body(stage.figure(hero.uid))
	var body_id := str(body.get_instance_id())
	var spine := body.skeleton.find_bone("mixamorig_Spine2")
	var initial := body.skeleton.get_bone_global_pose(spine).origin
	var excursion := 0.0
	for frame in 240:
		await _frames(1)
		excursion = maxf(excursion, initial.distance_to(body.skeleton.get_bone_global_pose(spine).origin))
		if frame in [0, 24, 96, 192, 239]:
			await _photo("garde_%03d" % frame)
	hud.hide_actions()
	await _action(stage, battle, hud, hero.uid, guard.uid, "estoc_1")
	await _frames(30)
	await _action(stage, battle, hud, guard.uid, hero.uid, "riposte")
	await _frames(30)
	await _action(stage, battle, hud, hero.uid, guard.uid, "estoc_2")
	hud.ask(hero)
	await _frames(96)
	await _photo("garde_finale")
	var same := body_id == str(AuthoredCombat3D.body(stage.figure(hero.uid)).get_instance_id())
	var result := {"banc": "duel isolé de présentation, pas un parcours de campagne",
		"duree_s": _clock, "vitesse": stage.speed, "corps_id": body_id, "meme_corps": same,
		"excursion_buste_m": excursion, "actions": _actions, "images": _shots,
		"rendu": not _control, "camera": "jeu, sans remplacement dans le banc"}
	var file := FileAccess.open(OUT + "/duel.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(result, "\t"))
	file.close()
	var ok := same and excursion > 0.005 and _actions.size() == 3
	print("DUEL VIVANT : réussi=", ok, " durée=", _clock)
	_tree.quit(0 if ok else 1)


func _action(stage: BattleStage, battle: Battle, hud: BattleHud, actor: String,
		target: String, label: String) -> void:
	var d := BattleDirector.new(stage, battle)
	var id := battle.find(actor).strike_technique()
	var action := BattleAction.make("technique", actor, id, [target] as Array[String])
	var intent := BattleDefense.preview(battle, action)
	var contacts: Array[float] = []
	var travel: Array = []
	var done := [false]
	var start := _clock
	var figure := stage.figure(actor)
	var home := figure.transform
	d.impact_reached.connect(func(_a: String, _t: Array, _k: int, _at: int) -> void:
		contacts.append(_clock - start)
		_photo(label + "_contact"))
	var helper = load("res://tools/capture/capture_mouvements_impl.gd").new()
	if not _control:
		helper._travel_frames(_tree, figure, done, contacts, OUT, label, travel)
	_play(d, intent, action, actor, target, hud, done)
	while not done[0]:
		await _frames(1)
	await _photo(label + "_retour")
	_actions.append({"acteur": actor, "technique": id, "debut_s": start,
		"fin_s": _clock, "contacts_s": contacts, "trajet": travel,
		"derive_racine_m": figure.position.distance_to(home.origin)})


func _play(d: BattleDirector, intent: Dictionary, action: BattleAction,
		actor: String, target: String, hud: BattleHud, done: Array) -> void:
	await d.play(intent, [] as Array[Dictionary], func() -> void:
		var events := d.battle.perform(action)
		for event: Dictionary in events:
			if event.type == "degats":
				d.stage.play_hit(target, bool(event.get("critique", false)), actor)
				hud.float_text(target, str(event.montant), "degats")
		hud.refresh())
	done[0] = true


func _frames(count: int) -> void:
	for i in count:
		await _tree.process_frame


func _photo(label: String) -> void:
	_shots.append({"nom": label, "temps_s": _clock})
	if not _control:
		await RenderingServer.frame_post_draw
		_tree.root.get_texture().get_image().save_png(OUT + "/" + label + ".png")
