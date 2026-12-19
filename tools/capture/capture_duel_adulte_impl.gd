extends RefCounted
## Banc adulte reproductible : ne corrige jamais les poses, déplacements ou marqueurs du jeu.
class NoFx extends BattleFx:
	func spawn(_kind: String,_at: Vector3,_color: Color,_height: float=1.6,
			_toward: Vector3=Vector3.ZERO,_strength: float=1.0) -> void: pass
	func screen_flash(_color: Color,_alpha: float=.22) -> void: pass
class PlainStage extends BattleStage:
	func _new_fx() -> BattleFx: return NoFx.new()

class RecordedScene extends BattleScene:
	var saved: Array[Dictionary]=[]
	func show_impact(events: Array[Dictionary],animate_hits: bool=true) -> void:
		saved.assign(events)
		super.show_impact(events,animate_hits)

const OUT := "res://build/captures/duel_adulte"
var output := OUT
var sword := false
var mass := false
var mass_effects := false
var tree: SceneTree
var control := false
var complete := false
var clock := 0.0
var photos: Array[Dictionary] = []
var actions: Array[Dictionary] = []
var stage: BattleStage
var battle: Battle
var hud: BattleHud
var defense_view: DefenseWindow

func run(target: SceneTree) -> void:
	tree=target
	control="--controle" in OS.get_cmdline_user_args()
	complete="--complet" in OS.get_cmdline_user_args()
	sword="--sabre" in OS.get_cmdline_user_args()
	mass="--masse" in OS.get_cmdline_user_args()
	mass_effects=mass and "--effets" in OS.get_cmdline_user_args()
	if sword or mass:
		output="res://build/captures/duel_masse" if mass else "res://build/captures/duel_sabre"
		complete=false
		if control:
			tree.root.content_scale_aspect=Window.CONTENT_SCALE_ASPECT_KEEP
			tree.root.content_scale_size=Vector2i(1280,720)
	RenderingServer.render_loop_enabled=not control
	tree.process_frame.connect(func() -> void: clock+=tree.root.get_process_delta_time())
	DirAccess.make_dir_recursive_absolute(output)
	I18n.set_language("fr")
	Graphics.setup("haut")
	var helper=load("res://tools/capture/capture_mouvements_impl.gd").new()
	var court: Place=helper.make_court(tree)
	HeroNames.flags={"chapitre1.fini":true}
	var spec:=DataFile.load_dict("res://data/battle/banc_duel_adulte.json")
	battle=Battle.create(BattleCatalog.shared(),"essai_gardes",int(spec.graine))
	var hero:=battle.find("kame")
	if sword: hero.weapon="sabre"
	if mass:
		hero.weapon="masse"
		for id in AdultMasseDuel3D.IDS:
			if not id in hero.techniques: hero.techniques.append(id)
	var guard:=battle.find("garde_essomba#1")
	battle.fighters.assign([hero,guard])
	battle.start()
	hero.energy=100
	guard.max_hp=900 if mass else int(spec.pv_complet if complete else spec.pv_reference)
	guard.hp=guard.max_hp
	stage=BattleStage.new() if complete or mass_effects else PlainStage.new()
	stage.process_mode=Node.PROCESS_MODE_ALWAYS
	court.add_child(stage)
	stage.build(battle,false)
	Graphics.apply_to_scene(court)
	var layer:=CanvasLayer.new()
	layer.process_mode=Node.PROCESS_MODE_ALWAYS
	court.add_child(layer)
	hud=BattleHud.new()
	layer.add_child(hud)
	hud.setup(battle,stage)
	await frames(int(spec.attente_images))
	hud.ask(hero)
	await frames(12)
	await photo("menu")
	await frames(30)
	await photo("garde_debut")
	var sequence: Array=[["kame","frapper_sabre","sabre"]] if sword else (spec.actions_complet if complete else spec.actions)
	if mass: sequence=[["kame","frapper_masse","masse"],["kame","fracas","fracas"],["kame","coup_de_tambour","tambour"]]
	for row: Array in sequence:
		if battle.outcome!="": break
		await action(str(row[0]),str(row[1]),str(row[2]),bool(row[3]) if row.size()>3 else false)
		await frames(12)
	await frames(15)
	if battle.outcome=="victoire": hud.banner(I18n.t("VICTOIRE"),"OR",1.0)
	else: hud.ask(hero)
	await frames(15)
	await photo("garde_fin")
	var result:={"rendu":not control,"adulte":CharacterAge.is_adult("kame"),
		"modele":AuthoredCombat3D.body(stage.figure("kame")).model_path,"sans_effets":not complete and not sword and not mass,"sans_particules":not complete and not mass_effects,"effets_masse":mass_effects,"arme":hero.weapon,
		"camera_sabre_version":2 if sword else 0,"camera_masse_version":2 if mass else 0,
		"garde_adverse":GuardLivingDuel3D.body(stage.figure("garde_essomba#1")).combat_idle,"complet":complete,"graphismes":Graphics.tier,"duree_s":clock,"actions":actions,
		"images":photos,"issue":battle.outcome,"banc":"présentation isolée, pas un parcours de campagne",
		"pv_cible":guard.max_hp}
	FileAccess.open(output+"/duel.json",FileAccess.WRITE).store_string(JSON.stringify(result,"\t"))
	print("DUEL ADULTE : ",actions.size()," actions ; ",clock," s ; issue=",battle.outcome)
	tree.quit()

func action(uid: String,id: String,label: String,defended: bool=false) -> void:
	var target:="garde_essomba#1" if uid=="kame" else "kame"
	battle.current=battle.find(uid)
	hud.refresh()
	hud.hide_actions()
	var director:=BattleDirector.new(stage,battle)
	var command:=BattleAction.make("technique",uid,id,[target])
	var begin:=clock
	var done:=[false]
	var events: Array[Dictionary]=[]
	var contacts: Array[float]=[]
	var blade_distances: Array[float]=[]
	var torso_distances: Array[float]=[]
	var fx_contacts: Array=[]
	var figure:=stage.figure(uid)
	var home:=figure.transform
	var travel: Array[String]=[]
	observe(figure,label,contacts,done,travel)
	director.impact_reached.connect(func(_a: String,_t: Array,_b: int,_at: int) -> void:
		contacts.append(clock-begin)
		var beat_label:=label+"_%d" % _b if sword else label
		if sword: blade_distances.append(blade_distance(target))
		if mass:
			blade_distances.append(mass_distance(target))
			torso_distances.append(mass_distance(target,true))
			fx_contacts.append(mass_impacts())
		photo(beat_label+"_contact")
		recoil(beat_label,target))
	var reports: Array[Dictionary]=[]
	var hp_before:=battle.find(target).hp
	if sword or mass: attack(director,command,done,events,reports)
	elif defended: defend(director,command,done,events,reports,label)
	else: play(director,command,done,events)
	var defense_frames: Array[Dictionary]=[]
	while not done[0]:
		await frames(1)
		if defended:
			var sample:=defense_sample(director)
			if not sample.is_empty(): defense_frames.append(sample)
	await photo(label+"_retour")
	actions.append({"acteur":uid,"technique":id,"nom":label,"debut_s":begin,"fin_s":clock,
		"contacts_s":contacts,"trajets":travel,"derive_m":figure.position.distance_to(home.origin),
		"events":events,"energie":battle.find(uid).energy,"defenses":reports if defended else [],
		"offense":reports if sword or mass else [],"distances_lame_m":blade_distances if sword else [],
		"distances_tete_m":blade_distances if mass else [],"distances_torse_reel_m":torso_distances,"fx_contacts":fx_contacts,
		"pv_avant":hp_before,"pv_apres":battle.find(target).hp,"images_defense":defense_frames})

func play(d: BattleDirector,command: BattleAction,done: Array,saved: Array[Dictionary]) -> void:
	await d.play(BattleDefense.preview(battle,command),[] as Array[Dictionary],func() -> void:
		saved.assign(battle.perform(command))
		var presenter:=BattleScene.new()
		presenter.battle=battle
		presenter.stage=stage
		presenter.hud=hud
		presenter.show_impact(saved)
		presenter.free())
	done[0]=true

func observe(figure: Node3D,label: String,contacts: Array,done: Array,travel: Array) -> void:
	var taken:=false
	while not done[0]:
		await frames(1)
		if done[0] or not is_instance_valid(figure): return
		var kind:=str(figure.get_meta("trajet_combat","pas"))
		if not kind in travel and figure.position.distance_to(stage.home_of("kame" if figure==stage.figure("kame") else "garde_essomba#1").origin)>.01:
			travel.append(kind)
		if not taken and contacts.is_empty() and figure.position.distance_to(stage.home_of("kame" if figure==stage.figure("kame") else "garde_essomba#1").origin)>.6:
			taken=true
			await photo(label+"_approche")

func recoil(label: String,_uid: String) -> void:
	await frames(3)
	await photo(label+"_recul")

func frames(count: int) -> void:
	for i in count: await tree.process_frame

func photo(label: String) -> void:
	var poses: Dictionary={}
	for uid in ["kame","garde_essomba#1"]:
		var figure:=stage.figure(uid)
		var sk:=BattleEquipment.skeleton_of(figure)
		var spear:=figure.find_child("Arme_masse" if mass and uid=="kame" else "Arme_lance",true,false) as MeshInstance3D
		var pose: Dictionary={"racine":[figure.position.x,figure.position.y,figure.position.z]}
		if spear!=null:
			var tip:=stage.to_local(spear.to_global(Vector3(0,spear.get_aabb().end.y,0)))
			pose.pointe=[tip.x,tip.y,tip.z]
			var axis:=spear.global_basis.y.normalized()
			var hand:=sk.to_global(sk.get_bone_global_pose(DialoguePose.bone_of(sk,"LeftHand")).origin)
			pose.ecart_main_m=(hand-spear.global_position).cross(axis).length()
		var feet:=BattleFootwork.of(figure)
		var extent:=tree.root.get_visible_rect().size
		var foot_frame: Array=[]
		for i in 2:
			var at:=sk.to_global(sk.get_bone_global_pose(DialoguePose.bone_of(sk,"LeftFoot" if i==0 else "RightFoot")).origin)
			if feet!=null and feet.active and feet.last_feet.size()==2: at=feet.last_feet[i]
			var uv:=stage.camera.unproject_position(at)/extent
			foot_frame.append([uv.x,uv.y,stage.camera.is_position_behind(at)])
		pose.cadre_pieds=foot_frame
		var torso:=sk.to_global(sk.get_bone_global_pose(DialoguePose.bone_of(sk,"Spine2")).origin)
		var torso_uv:=stage.camera.unproject_position(torso)/extent
		pose.torse_ecran=[torso_uv.x,torso_uv.y,stage.camera.is_position_behind(torso)]
		var body:=AuthoredCombat3D.body(figure)
		if body!=null:
			pose.clip=(body.tree.tree_root as AnimationNodeBlendTree).get_node("combat_clip").animation
			pose.clip_actif=bool(body.tree.get("parameters/combat/active"))
		poses[uid]=pose
	var record:={"nom":label,"temps_s":clock,"poses":poses}
	if is_instance_valid(defense_view) and defense_view.visible:
		var extent:=tree.root.get_visible_rect().size
		record.cercles_defense=defense_view.current_anchors().map(func(p: Vector2) -> Array: return [p.x/extent.x,p.y/extent.y])
		var model:=AuthoredCombat3D.body(stage.figure("kame"))
		var bone:=DialoguePose.bone_of(model.skeleton,"Head")
		var actual_head:=model.skeleton.to_global(model.skeleton.get_bone_global_pose(bone).origin)
		var bare:=stage.camera.unproject_position(actual_head)/extent
		record.tete_defense=[bare.x,bare.y]
		record.ancrage_defense="os_tete"
		var head_world:=actual_head+Vector3.UP*float(AdultSpearClips3D.data().camera_defense.cercle_levee_m)
		var head:=stage.camera.unproject_position(head_world)/extent
		record.cible_defense=[head.x,head.y]
	photos.append(record)
	if not control:
		await RenderingServer.frame_post_draw
		tree.root.get_texture().get_image().save_png(output+"/"+label+".png")

func defend(d: BattleDirector,command: BattleAction,done: Array,saved: Array[Dictionary],reports: Array[Dictionary],label: String) -> void:
	var presenter:=RecordedScene.new()
	presenter.saved=saved
	presenter.battle=battle
	presenter.stage=stage
	presenter.hud=hud
	presenter.director=d
	presenter.autoplay=true
	presenter.bot_defense="esquive"
	presenter.defense_view=load("res://tools/capture/duel_defense_view.gd").new()
	defense_view=presenter.defense_view
	hud.get_parent().add_child(presenter.defense_view)
	presenter.defense_view.airy=not stage is BattleStage2D
	d.impact_ahead.connect(func(_a: String,_t: Array,_s: float) -> void: defense_photo(label+"_annonce",3))
	presenter.defense_view.judged.connect(func(r: Dictionary) -> void:
		reports.append(r)
		defense_photo(label+"_defense",6))
	assert(await DefenseTurn.new(presenter,17).play(command))
	presenter.defense_view.queue_free()
	defense_view=null
	presenter.free()
	done[0]=true

func defense_photo(label: String,count: int) -> void:
	await frames(count)
	await photo(label)


func defense_sample(d: BattleDirector) -> Dictionary:
	var figure:=stage.figure("kame")
	var gesture:=figure.get_node_or_null("GesteAdulte") as AdultSpearClock3D
	if gesture==null or gesture.done or gesture.clip!="duel_adulte/esquive": return {}
	var sk:=BattleEquipment.skeleton_of(figure)
	var feet:=BattleFootwork.of(figure)
	var extent:=tree.root.get_visible_rect().size
	var points: Array=[]
	for i in 2:
		var at:=sk.to_global(sk.get_bone_global_pose(DialoguePose.bone_of(sk,"LeftFoot" if i==0 else "RightFoot")).origin)
		if feet!=null and feet.active and feet.last_feet.size()==2: at=feet.last_feet[i]
		var uv:=stage.camera.unproject_position(at)/extent
		points.append([uv.x,uv.y,stage.camera.is_position_behind(at)])
	return {"temps_s":clock,"geste_s":gesture.elapsed,"plan":d.cam.shot,"pieds":points}

func blade_distance(target: String) -> float:
	var blade:=stage.figure("kame").find_child("Arme_sabre",true,false) as MeshInstance3D
	var point:=stage.to_global(stage.figure(target).position+Vector3.UP*float(stage.figure(target).get_meta("taille"))*.6)
	return point.distance_to(Geometry3D.get_closest_point_to_segment(point,
		blade.to_global(Vector3(0,.13,0)),blade.to_global(Vector3(0,blade.get_aabb().end.y,0))))

func attack(d: BattleDirector,command: BattleAction,done: Array,saved: Array[Dictionary],reports: Array[Dictionary]) -> void:
	var presenter:=RecordedScene.new()
	presenter.saved=saved
	presenter.battle=battle
	presenter.stage=stage
	presenter.hud=hud
	presenter.director=d
	presenter.autoplay=false
	presenter.defense_mode="normale"
	presenter.attack_view=AttackWindow.new()
	hud.get_parent().add_child(presenter.attack_view)
	var press:=func(_a: String,_t: Array,_b: int,_at: int) -> void: presenter.attack_view.press()
	d.impact_reached.connect(press)
	presenter.attack_view.judged.connect(func(report: Dictionary) -> void: reports.append(report))
	assert(await AttackTurn.new(presenter).play(command))
	d.impact_reached.disconnect(press)
	presenter.attack_view.queue_free()
	presenter.free()
	done[0]=true

func mass_distance(target: String,real_torso: bool=false) -> float:
	var mesh:=stage.figure("kame").find_child("Arme_masse",true,false) as MeshInstance3D
	var point:=stage.to_global(stage.figure(target).position+Vector3.UP*float(stage.figure(target).get_meta("taille"))*.6)
	if real_torso:
		var enemy:=GuardLivingDuel3D.body(stage.figure(target))
		point=enemy.skeleton.to_global(enemy.skeleton.get_bone_global_pose(DialoguePose.bone_of(enemy.skeleton,"Spine2")).origin)
	return mesh.to_global(AdultMasseDuel3D.head_local()).distance_to(point)


func mass_impacts() -> Array[Dictionary]:
	var found: Array[Dictionary]=[]
	var mesh:=stage.figure("kame").find_child("Arme_masse",true,false) as MeshInstance3D
	var point:=stage.to_local(mesh.to_global(AdultMasseDuel3D.head_local()))
	for node in stage.fx.get_children():
		if node is FxMasseImpact:
			found.append({"type":node.kind,"distance_tete_m":node.position.distance_to(point),
				"fragments":node.shards.size(),"anneaux":node.rings.size(),"lumiere":node.light!=null})
	return found
