extends RefCounted
const OUT := "res://build/captures/serment_du_ciel"
var tree: SceneTree
var control := false
var photos: Array[Dictionary] = []
var clock := 0.0
var events: Array[Dictionary] = []
var resolutions := 0

func run(target: SceneTree) -> void:
	tree=target
	control="--controle" in OS.get_cmdline_user_args()
	RenderingServer.render_loop_enabled=not control
	tree.process_frame.connect(func() -> void: clock+=tree.root.get_process_delta_time())
	DirAccess.make_dir_recursive_absolute(OUT)
	I18n.set_language("fr")
	Graphics.setup("haut")
	var helper=load("res://tools/capture/capture_mouvements_impl.gd").new()
	var court: Place=helper.make_court(tree)
	HeroNames.flags={"chapitre1.fini":true}
	var battle:=Battle.create(BattleCatalog.shared(),"essai_gardes",17)
	var hero:=battle.find("kame")
	var guard:=battle.find("garde_essomba#1")
	battle.fighters.assign([hero,guard])
	battle.start()
	battle.current=hero
	hero.energy=100
	hero.imprint="foudre"
	guard.max_hp=int(SkyOathMotion.spec().banc.pv_cible)
	guard.hp=guard.max_hp
	var stage:=BattleStage.new()
	stage.process_mode=Node.PROCESS_MODE_ALWAYS
	court.add_child(stage)
	stage.build(battle,false)
	Graphics.apply_to_scene(court)
	var layer:=CanvasLayer.new()
	layer.process_mode=Node.PROCESS_MODE_ALWAYS
	court.add_child(layer)
	var hud:=BattleHud.new()
	layer.add_child(hud)
	hud.setup(battle,stage)
	await frames(int(SkyOathMotion.spec().banc.attente_images))
	hud.ask(hero)
	await frames(15)
	await photo("menu",stage,null)
	hud.hide_actions()
	hud.reaction(true)
	var proto:=SkyOathPrototype.new()
	proto.stage=stage
	proto.battle=battle
	proto.hud=hud
	stage.add_child(proto)
	var home:=stage.figure("kame").transform
	var camera_home:=stage.camera.transform
	var done:=[false]
	observe(proto,stage,done)
	var begin:=clock
	await proto.run(func() -> void:
		resolutions+=1
		var action:=BattleAction.make("technique","kame","percee",["garde_essomba#1"])
		events.assign(battle.perform(action))
		var presenter:=BattleScene.new()
		presenter.stage=stage
		presenter.hud=hud
		presenter.battle=battle
		presenter.show_impact(events,false)
		presenter.free())
	var attack_time:=clock-begin
	done[0]=true
	hud.reaction(false)
	hud.refresh()
	hud.ask(hero)
	await frames(10)
	await photo("garde",stage,proto)
	var result:={"prototype":true,"rendu":not control,"graphismes":Graphics.tier,
		"duree_s":clock,"attaque_s":attack_time,"phases":proto.phases,"contacts":proto.contacts,
		"resolutions":resolutions,"energie":hero.energy,"evenements":events,"images":photos,
		"adulte":CharacterAge.is_adult("kame"),"modele":AuthoredCombat3D.body(stage.figure("kame")).model_path,
		"derive_m":stage.figure("kame").position.distance_to(home.origin),
		"camera_restauree":stage.camera.transform.is_equal_approx(camera_home),
		"catalogue_inchange":not battle.catalog.techniques.has("serment_du_ciel"),
		"banc":"cinématique prototype isolée ; une Percée existante au choc final, cible 900 PV ; aucune attribution en campagne"}
	proto.queue_free()
	await frames(20)
	result.duree_s=clock
	FileAccess.open(OUT+"/serment.json",FileAccess.WRITE).store_string(JSON.stringify(result,"\t"))
	print("SERMENT DU CIEL : ",resolutions," résolution, ",photos.size()," images, ",clock," s")
	tree.quit()

func observe(proto: SkyOathPrototype,stage: BattleStage,done: Array) -> void:
	var marks: Dictionary={"preparation":.85,"approche":1.55,"resistance":2.1,"elevation":2.9,
		"couronne":3.9,"convergence":5.1,"plongeon":5.65,"impact":5.9,"recul":6.0,
		"reception":6.4,"retour":7.9}
	var taken: Dictionary={}
	while not done[0]:
		await frames(1)
		if done[0] or not is_instance_valid(proto): return
		for key: String in marks:
			if proto.clock>=float(marks[key]) and not taken.has(key):
				taken[key]=true
				await photo(key,stage,proto)

func frames(count: int) -> void:
	for i in count: await tree.process_frame

func photo(label: String,stage: BattleStage,proto: SkyOathPrototype) -> void:
	var hero:=stage.figure("kame")
	var victim:=stage.figure("garde_essomba#1").position
	var record:={"cible":[victim.x,victim.y,victim.z],"nom":label,"temps_s":clock,"hero":[hero.position.x,hero.position.y,hero.position.z],
		"camera":[stage.camera.position.x,stage.camera.position.y,stage.camera.position.z]}
	if proto!=null:
		record["attaque_s"]=proto.clock
		if proto.fx!=null and is_instance_valid(proto.fx): record["couronne_visible"]=proto.fx.crown.visible
		if proto.fx!=null and is_instance_valid(proto.fx):
			var tip:=stage.to_local(proto.fx.storm.tip_world())
			record["pointe"]=[tip.x,tip.y,tip.z]
	if proto!=null and label in ["couronne","convergence","impact"]:
		var points: Array[Vector3]=[hero.position,hero.position+Vector3.UP*1.8,
			stage.figure("garde_essomba#1").position,stage.figure("garde_essomba#1").position+Vector3.UP*1.8]
		if label!="impact":
			var c: Dictionary=SkyOathMotion.spec().couronne
			for x in [-1,1]:
				for z in [-1,1]: points.append(stage.figure("garde_essomba#1").position+Vector3(x*float(c.rayon_m),float(c.hauteur_m)+float(c.sommet_m),z*float(c.rayon_m)))
		var extent:=tree.root.get_visible_rect().size
		record["cadre"]=points.map(func(p: Vector3) -> Array:
			var uv:=stage.camera.unproject_position(stage.to_global(p))/extent
			return [uv.x,uv.y,stage.camera.is_position_behind(stage.to_global(p))])
	photos.append(record)
	if not control:
		await RenderingServer.frame_post_draw
		tree.root.get_texture().get_image().save_png(OUT+"/"+label+".png")
