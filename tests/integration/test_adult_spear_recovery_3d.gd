extends GutTest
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
func make_director() -> BattleDirector:
	var battle:=Battle.create(BattleCatalog.shared(),"essai_gardes",17)
	battle.fighters.assign([battle.find("kame"),battle.find("garde_essomba#1")])
	battle.start()
	battle.find("kame").energy=100
	battle.find("garde_essomba#1").hp=900
	var stage:=BattleStage.new()
	add_child_autofree(stage)
	stage.build(battle)
	return BattleDirector.new(stage,battle)
func test_real_actions_withdraw_the_spear_before_retreat_and_resolve_once() -> void:
	var d:=make_director()
	var f:=d.stage.figure("kame")
	var home:=f.transform
	for speed in [1.0,2.0]:
		d.stage.speed=speed
		for id in ["frapper_lance","percee","balayage"]:
			d.battle.current=d.battle.find("kame")
			d.battle.find("kame").energy=100
			var command:=BattleAction.make("technique","kame",id,["garde_essomba#1"])
			var done:=[false]
			var events: Array[Dictionary]=[]
			var contacts:=[0]
			var capture:=func(_a: String,_t: Array,_b: int,_at: int) -> void: contacts[0]+=1
			d.impact_reached.connect(capture)
			run_action(d,command,done,events)
			var seen:=false
			var from:=Vector3.ZERO
			while not done[0]:
				await wait_process_frames(1)
				var clock:=f.get_node_or_null("GesteAdulte") as AdultSpearClock3D
				if clock!=null and not clock.done:
					if not seen: from=f.position
					seen=true
					assert_almost_eq(f.position,from,Vector3.ONE*.0001,"pas de retrait pendant la récupération")
			d.impact_reached.disconnect(capture)
			assert_true(seen)
			assert_eq(contacts[0],1)
			assert_eq(events.filter(func(e: Dictionary) -> bool: return e.type=="action").size(),1)
			assert_false(events.any(func(e: Dictionary) -> bool: return e.type=="refus"))
			assert_almost_eq(f.position,home.origin,Vector3.ONE*.0001)
			assert_null(f.get_node_or_null("GesteAdulte"))
			assert_false(BattleFootwork.of(f).active)
			var model:=AuthoredCombat3D.body(f)
			assert_eq(model.tree.callback_mode_process,AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_PHYSICS)
			assert_eq((model.tree.tree_root as AnimationNodeBlendTree).get_node("guard_clip").animation,"duel_adulte/garde")
func run_action(d: BattleDirector,command: BattleAction,done: Array,events: Array[Dictionary]) -> void:
	await d.play(BattleDefense.preview(d.battle,command),[] as Array[Dictionary],func() -> void: events.assign(d.battle.perform(command)))
	done[0]=true
func test_dead_actor_never_returns_to_guard_or_retreats() -> void:
	var d:=make_director()
	d._motion_id="percee"
	await BattleApproach.warmed(d.stage)
	AdultSpearDuel3D.play(d,"kame")
	d.battle.find("kame").hp=0
	d.stage.play_fall("kame")
	assert_false(await AdultSpearDuel3D.finish(d,"kame"))
	await wait_process_frames(3)
	assert_null(d.stage.figure("kame").get_node_or_null("GesteAdulte"))
