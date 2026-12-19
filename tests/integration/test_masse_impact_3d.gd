extends GutTest
class NoFx extends BattleFx:
	func spawn(_kind: String,_at: Vector3,_color: Color,_height: float=1.6,
			_toward: Vector3=Vector3.ZERO,_strength: float=1.0) -> void: pass
class PlainStage extends BattleStage:
	func _new_fx() -> BattleFx: return NoFx.new()

var _flags: Dictionary

func before_each() -> void:
	_flags=HeroNames.flags.duplicate(true)
	HeroNames.flags={"chapitre1.fini":true}

func after_each() -> void:
	HeroNames.flags=_flags

func make_director(plain: bool=false) -> BattleDirector:
	var b:=Battle.create(BattleCatalog.shared(),"essai_gardes",17)
	b.find("kame").weapon="masse"
	b.fighters.assign([b.find("kame"),b.find("garde_essomba#1")])
	b.start()
	var stage:=PlainStage.new() if plain else BattleStage.new()
	add_child_autofree(stage)
	stage.build(b)
	return BattleDirector.new(stage,b)

func test_three_impacts_have_different_material_shapes_without_geometry_rebuilds() -> void:
	var d:=make_director()
	d.fx.load={"detail":true,"lumieres":true}
	var random_state:=d.battle.rng.state
	for kind in FxMasseImpact.KINDS:
		assert_true(kind in BattleStaging.EFFECTS)
		d.fx.spawn(kind,Vector3.ZERO,Color.GOLD,1.7,Vector3(1,1,1))
		var found:=d.fx.get_children().filter(func(n: Node) -> bool: return n is FxMasseImpact)
		var node:=found.back() as FxMasseImpact
		assert_eq(node.kind,kind)
		assert_eq(node.shards.size(),int(node.spec.fragments))
		assert_eq(node.rings.size(),2 if kind=="tambour_masse" else 0)
		assert_not_null(node.light)
		for shape in node.shards+node.rings:
			var mesh:=shape.mesh
			assert_gt((mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size(),0)
			assert_false((shape.material_override as StandardMaterial3D).no_depth_test)
			node.advance(.5)
			assert_eq(shape.mesh,mesh,"les maillages ne sont pas reconstruits par image")
			for point: Vector3 in mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]: assert_true(point.is_finite())
		if kind=="fracture_masse":
			assert_gt(node.shards[0].mesh.get_aabb().size.z,0.0,"fragments facettés d’armure")
	assert_eq(d.battle.rng.state,random_state,"les effets ne changent pas les jets du combat")
	assert_false(FxMasseImpact.dispatch(d.fx,"inconnu",Vector3.ZERO,Vector3.ONE,Color.GOLD))

func test_low_reduced_impacts_cap_their_shapes_alpha_and_light_and_disappear() -> void:
	var d:=make_director()
	d.fx.load={"detail":false,"lumieres":true}
	d.fx.reduced_motion=true
	for kind in FxMasseImpact.KINDS:
		d.fx.spawn(kind,Vector3.ZERO,Color.GOLD)
	for node in d.fx.get_children():
		if not node is FxMasseImpact: continue
		assert_lte(node.shards.size(),3)
		assert_lte(node.rings.size(),1)
		assert_null(node.light)
		for k in [0.0,.25,.5,.75,1.0]:
			node.advance(k)
			for shape in node.shards+node.rings:
				assert_lte((shape.material_override as StandardMaterial3D).albedo_color.a,.270001)
				assert_true(shape.position.is_finite())
	await wait_seconds(.5)
	assert_eq(d.fx.get_children().filter(func(n: Node) -> bool: return n is FxMasseImpact).size(),0)

func test_real_weapon_head_is_the_origin_and_animation_only_capture_suppresses_every_impact() -> void:
	for plain in [false,true]:
		var d:=make_director(plain)
		var model:=AuthoredCombat3D.body(d.stage.figure("kame"))
		var mesh:=d.stage.figure("kame").find_child("Arme_masse",true,false) as MeshInstance3D
		for id in AdultMasseDuel3D.IDS:
			d._motion_id=id
			var plan:=d.plan_of({"uid":"kame","technique":id})
			var random_state:=d.battle.rng.state
			assert_true(AdultMasseDuel3D.contact_fx(d,plan,"kame","garde_essomba#1"))
			assert_eq(d.battle.rng.state,random_state)
			var effects:=d.fx.get_children().filter(func(n: Node) -> bool: return n is FxMasseImpact)
			if plain:
				assert_eq(effects.size(),0,"la preuve sans particules reste fidèle")
			else:
				model.skeleton.force_update_all_bone_transforms()
				var actual:=d.stage.to_local(mesh.to_global(AdultMasseDuel3D.head_local()))
				assert_almost_eq((effects.back() as FxMasseImpact).position,actual,Vector3.ONE*.0001)
				assert_eq((effects.back() as FxMasseImpact).kind,str(plan.impact[0]))
