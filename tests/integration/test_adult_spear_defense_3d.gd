extends GutTest
class RecordedScene extends BattleScene:
	var impacts: Array[Dictionary]=[]
	func show_impact(events: Array[Dictionary],animate_hits: bool=true) -> void:
		impacts.assign(events)
		super.show_impact(events,animate_hits)
var _flags: Dictionary
var _cap: int
func before_each() -> void:
	_flags=HeroNames.flags.duplicate(true)
	HeroNames.flags={"chapitre1.fini":true}
	_cap=Engine.max_fps
	Engine.max_fps=120
func after_each() -> void:
	HeroNames.flags=_flags
	Engine.max_fps=_cap
	Engine.time_scale=1
func make_scene() -> RecordedScene:
	var battle:=Battle.create(BattleCatalog.shared(),"essai_gardes",17)
	battle.fighters.assign([battle.find("kame"),battle.find("garde_essomba#1")])
	battle.start()
	var stage:=BattleStage.new()
	add_child_autofree(stage)
	stage.build(battle)
	var scene:=RecordedScene.new()
	autofree(scene) # ne pas lancer le _ready de la campagne dans le banc
	scene.battle=battle
	scene.stage=stage
	scene.hud=BattleHud.new()
	add_child_autofree(scene.hud)
	scene.hud.setup(battle,stage)
	scene.director=BattleDirector.new(stage,battle)
	scene.defense_view=DefenseWindow.new()
	add_child_autofree(scene.defense_view)
	scene.defense_view.airy=true
	scene.autoplay=true
	scene.bot_defense="esquive"
	return scene
func test_real_guard_turn_announces_judges_and_resolves_one_dodge_without_damage() -> void:
	var s:=make_scene()
	await BattleApproach.warmed(s.stage)
	s.battle.current=s.battle.find("garde_essomba#1")
	var hp:=s.battle.find("kame").hp
	var home:=s.stage.figure("kame").position
	var announced:=[0]
	var contacts:=[0]
	var reports: Array[Dictionary]=[]
	s.director.impact_ahead.connect(func(_a: String,_t: Array,_s: float) -> void: announced[0]+=1)
	s.director.impact_reached.connect(func(_a: String,_t: Array,_b: int,_at: int) -> void:
		contacts[0]+=1
		assert_eq(s.defense_view.current_anchors().size(),1)
		var model:=AuthoredCombat3D.body(s.stage.figure("kame"))
		var actual:=model.skeleton.to_global(model.skeleton.get_bone_global_pose(DialoguePose.bone_of(model.skeleton,"Head")).origin)
		actual+=Vector3.UP*.12
		assert_almost_eq(s.defense_view.current_anchors()[0],s.stage.camera.unproject_position(actual),Vector2.ONE*.01,
			"le cercle suit la vraie tête abaissée, pas la hauteur théorique"))
	s.defense_view.judged.connect(func(r: Dictionary) -> void: reports.append(r))
	var done:=[false]
	var played:=[false]
	run_defense(s,done,played)
	var observed:=0
	while not done[0]:
		await wait_process_frames(1)
		var clock:=s.stage.figure("kame").get_node_or_null("GesteAdulte") as AdultSpearClock3D
		if clock!=null and not clock.done and clock.clip=="duel_adulte/esquive":
			observed+=1
			assert_eq(s.director.cam.shot,"tour","le plan défensif reste large jusqu’à la fin de la récupération")
	assert_true(played[0])
	assert_gt(observed,5)
	assert_eq(announced[0],1)
	assert_eq(contacts[0],1)
	assert_eq(reports.size(),1)
	assert_eq(reports[0].resultat,"esquive")
	assert_eq(s.battle.find("kame").hp,hp)
	assert_eq(s.impacts.filter(func(e: Dictionary) -> bool: return e.type=="action").size(),1)
	assert_false(s.defense_view.is_open())
	assert_false(s.defense_view.anchor_provider.is_valid(),"le suivi local est libéré après le tour")
	await wait_process_frames(30)
	assert_almost_eq(s.stage.figure("kame").position,home,Vector3.ONE*.0001)
	assert_null(s.stage.figure("kame").get_node_or_null("DefenseAdulte"))
	assert_null(s.stage.figure("kame").get_node_or_null("GesteAdulte"))
func test_defense_and_hurt_clips_preserve_the_grip_and_fall_cancels_their_root_motion() -> void:
	var s:=make_scene()
	var f:=s.stage.figure("kame")
	var model:=AuthoredCombat3D.body(f)
	var right:=DialoguePose.bone_of(model.skeleton,"RightHand")
	var left:=DialoguePose.bone_of(model.skeleton,"LeftHand")
	for kind in ["esquive","parade","encaisser"]:
		var clip:=model.player.get_animation("duel_adulte/"+kind)
		var maximum:=0.0
		for frame in 61:
			var fk:=CombatArmPose.sample(clip,model.skeleton,clip.length*frame/60.0)
			maximum=maxf(maximum,(fk[left].origin-fk[right].origin).cross(fk[right].basis.x.normalized()).length())
		assert_lt(maximum,.025)
	assert_true(AdultSpearDefense3D.defend(s.stage,"esquive","kame"))
	await wait_process_frames(12)
	s.stage.play_fall("kame")
	var at:=f.position
	await wait_process_frames(100)
	assert_eq(f.position,at)
	assert_null(f.get_node_or_null("DefenseAdulte"))
	assert_null(f.get_node_or_null("GesteAdulte"))

func test_movie_draw_clock_never_fabricates_the_defense_judgement() -> void:
	var view=load("res://tools/capture/duel_defense_view.gd").new()
	add_child_autofree(view)
	view.open([Vector2(300,200)] as Array[Vector2],.6)
	view._process(.2)
	assert_true(view.is_open())
	view.press("esquive")
	var pressed: int=view._press_us
	view._process(.2)
	assert_eq(view._press_us,pressed)
	var report: Dictionary=await view.resolve()
	assert_eq(report.resultat,"esquive")
	assert_lt(absf(float(report.ecart_s)),.01)


func test_perfect_parry_keeps_its_slow_motion_and_both_feet_return_home() -> void:
	var s:=make_scene()
	var f:=s.stage.figure("kame")
	var home:=f.position
	assert_true(AdultSpearDefense3D.defend(s.stage,"parade_parfaite","kame"))
	assert_almost_eq(Engine.time_scale,.35,.0001)
	await wait_seconds(1.4)
	assert_eq(Engine.time_scale,1.0)
	assert_almost_eq(f.position,home,Vector3.ONE*.0001)
	assert_null(f.get_node_or_null("DefenseAdulte"))
	assert_false(BattleFootwork.of(f).active)

func test_real_offensive_windows_judge_the_three_adult_contacts_once_at_both_speeds() -> void:
	var s:=make_scene()
	s.autoplay=false
	s.defense_mode="normale"
	s.attack_view=AttackWindow.new()
	add_child_autofree(s.attack_view)
	s.director.impact_reached.connect(func(_a: String,_t: Array,_b: int,_at: int) -> void: s.attack_view.press())
	s.battle.find("garde_essomba#1").hp=2000
	s.battle.find("garde_essomba#1").max_hp=2000
	var reports: Array[Dictionary]=[]
	s.attack_view.judged.connect(func(r: Dictionary) -> void: reports.append(r))
	for speed in [1.0,2.0]:
		s.stage.speed=speed
		for id in ["frapper_lance","percee","balayage"]:
			s.battle.current=s.battle.find("kame")
			s.battle.find("kame").energy=100
			var command:=BattleAction.make("technique","kame",id,["garde_essomba#1"])
			var count:=reports.size()
			var hp:=s.battle.find("garde_essomba#1").hp
			assert_true(await AttackTurn.new(s).play(command))
			assert_eq(command.timing,"parfait")
			assert_eq(reports.size(),count+1)
			assert_lt(s.battle.find("garde_essomba#1").hp,hp)
			assert_eq(s.impacts.filter(func(e: Dictionary) -> bool: return e.type=="action").size(),1)
			assert_false(s.attack_view.is_open())
			assert_almost_eq(s.stage.figure("kame").position,s.stage.home_of("kame").origin,Vector3.ONE*.0001)


func run_defense(s: RecordedScene,done: Array,played: Array) -> void:
	played[0]=await DefenseTurn.new(s,17).play(BattleAction.make("technique","garde_essomba#1","frapper_garde",["kame"]))
	done[0]=true

func test_fallen_attacker_does_not_cut_the_defender_camera_recovery_short() -> void:
	var s:=make_scene()
	s.battle.current=s.battle.find("garde_essomba#1")
	var d:=s.director
	d.partition=PartitionPlay.new(d,"frapper_garde")
	d.impact_gate=func(_a: String,_t: Array) -> void:
		assert_true(AdultSpearDefense3D.defend(s.stage,"parade_parfaite","kame"))
		# Déclenche le chemin de chute pendant que la parade physique se termine.
		s.battle.find("garde_essomba#1").hp=0
		s.stage.play_fall("garde_essomba#1")
	await d.play(BattleDefense.preview(s.battle,BattleAction.make("technique","garde_essomba#1","frapper_garde",["kame"])),[] as Array[Dictionary],func() -> void: pass)
	await wait_process_frames(2)
	assert_almost_eq(s.stage.figure("kame").position,s.stage.home_of("kame").origin,Vector3.ONE*.0001)
	assert_null(s.stage.figure("kame").get_node_or_null("DefenseAdulte"))
	assert_null(s.stage.figure("kame").get_node_or_null("GesteAdulte"))
	assert_eq(d.cam.shot,"large")
