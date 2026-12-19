class_name SkyOathFx
extends Node3D
## Couronne brisée, circuits, convergence et choc ; tous les effets ont une durée bornée.
var stage: BattleStage
var spear: MeshInstance3D
var eye: Camera3D
var destination: Vector3
var crown: Node3D
var storm: StormSpearFx
var reduced := false
var detail := true
var lights := true
var _spec: Dictionary
var _teeth: Array[Node3D] = []
var _rays: Array[MeshInstance3D] = []
var _rings: Array[MeshInstance3D] = []
var _debris: Array[MeshInstance3D] = []
var _bolts: Array[MeshInstance3D] = []
var _light: OmniLight3D
var _glyphs: Node3D
var _crown_light: OmniLight3D

func build() -> void:
	_spec = SkyOathMotion.spec()
	crown = Node3D.new()
	crown.name = "CouronneBrisee"
	add_child(crown)
	var c: Dictionary = _spec.couronne
	for i in int(c.dents):
		if i in c.manquantes: continue
		var part := Node3D.new()
		crown.add_child(part)
		part.rotation.y = TAU * float(i) / float(c.dents)
		var piece := SkyOathGeometry.mesh(part, SkyOathGeometry.tooth(float(c.rayon_m),
			TAU / float(c.dents) * 0.82, float(c.sommet_m), float(c.epaisseur_m),int(c.segments)), tint("bronze"))
		piece.name = "BronzeCisele"
		var bronze:=SurfaceMaterial.build(_spec.bronze_matiere,"ad7c46",.55,.35)
		bronze.emission_enabled=true
		bronze.emission=tint("bronze")*float(c.emission)
		piece.material_override=bronze
		for y in [.055,.23]:
			var rim := PackedVector3Array()
			for n in 9: rim.append(SkyOathGeometry.polar(float(c.rayon_m)+.014,lerpf(-.22,.22,n/8.0),y))
			SkyOathGeometry.mesh(part,FxMeshes.ribbon(rim,.018,Vector3(0,2,8)),tint("or"),true)
		var r := float(c.rayon_m) + 0.012
		var points := PackedVector3Array([SkyOathGeometry.polar(r,-.15,.12),
			SkyOathGeometry.polar(r,0,.5),SkyOathGeometry.polar(r,.15,.12)])
		SkyOathGeometry.mesh(part,FxMeshes.ribbon(points,.024,Vector3(0,2,8)),tint("foudre")*1.5,true)
		_teeth.append(part)
		_rays.append(SkyOathGeometry.mesh(self,null,tint("foudre")*1.8,true))
	for ray in _rays: ray.material_override=SkyOathGeometry.bolt_material(tint("foudre"))
	if lights:
		_crown_light=OmniLight3D.new()
		_crown_light.light_color=tint("or")
		_crown_light.light_energy=float(c.lumiere)
		_crown_light.omni_range=float(c.rayon_m)*2.5
		_crown_light.shadow_enabled=false
		_crown_light.position=Vector3(0,.35,0)
		crown.add_child(_crown_light)
	_glyphs = Node3D.new()
	add_child(_glyphs)
	for i in 12:
		var angle := TAU*i/12.0
		var points := PackedVector3Array([Vector3(0,0,1.3),Vector3(.18,0,1.55),
			Vector3(0,0,1.8),Vector3(-.18,0,1.55),Vector3(0,0,1.3)])
		var glyph := SkyOathGeometry.mesh(_glyphs,FxMeshes.ribbon(points,.025,Vector3(0,6,0)),tint("or")*1.3,true)
		glyph.rotation.y = angle
	for i in 3:
		_rings.append(SkyOathGeometry.mesh(self,FxMeshes.ring(.92,1,1.08,false,48),tint("or" if i==0 else "foudre")*1.6,true))
	for i in 4:
		_bolts.append(SkyOathGeometry.mesh(self,null,tint("coeur" if i==0 else "foudre")*1.8,true))
	for i in _bolts.size():
		_bolts[i].material_override=SkyOathGeometry.bolt_material(tint("coeur" if i==0 else "foudre"))
	var rock := PrismMesh.new()
	rock.size = Vector3(.10,.18,.12)
	for i in int(_spec.impact.debris if detail else _spec.impact.debris_bas):
		_debris.append(SkyOathGeometry.mesh(self,rock,tint("pierre")))
	if lights:
		_light = OmniLight3D.new()
		_light.light_color = tint("foudre")
		_light.omni_range = float(_spec.impact.portee_m)
		_light.shadow_enabled = false
		add_child(_light)
	storm = StormSpearFx.new()
	storm.spear = spear
	storm.camera = eye
	storm.reduced = reduced
	storm.detail = detail
	storm.lights = false
	add_child(storm)

func tint(key: String) -> Color:
	return Color(str(_spec.couleurs[key]))

func update(t: float, origin: Vector3) -> void:
	var p: Dictionary = _spec.phases
	var appear := smoothstep(float(p.elevation),float(p.couronne)+.3,t)
	var collapse := smoothstep(float(p.convergence),float(p.plongeon),t)
	crown.visible = t >= float(p.elevation) and t < float(p.impact)+.18
	crown.position = destination + Vector3.UP*float(_spec.couronne.hauteur_m)
	crown.scale = Vector3.ONE * maxf(.01,appear * (1.0-collapse*.38))
	if _crown_light!=null:
		_crown_light.light_energy=float(_spec.couronne.lumiere)*appear*(1-collapse)
	crown.rotation.y = .10*t if not reduced else 0.0
	for i in _teeth.size():
		_teeth[i].position.y = (1-appear)*(.3 if i%2 else -.3)+sin(t*1.6+i)*.04
	var tip := to_local(storm.tip_world())
	var visible_charge := t < float(p.impact)
	storm.power = smoothstep(0,float(p.approche),t) if visible_charge else \
		1.0-smoothstep(float(p.reception),float(p.retour),t)
	storm.tracing = t >= float(p.approche) and t < float(p.resistance) or \
		t >= float(p.plongeon) and t < float(p.impact)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(t*18)+83
	for i in _rays.size():
		var ray := _rays[i]
		ray.visible = t >= float(p.convergence) and t < float(p.impact) and not reduced
		if ray.visible:
			var a := crown.transform * (_teeth[i].transform * Vector3(0,.3,float(_spec.couronne.rayon_m)))
			ray.mesh = FxMeshes.ribbon(FxMeshes.bolt_points(a,tip,18,.065,rng),.07,to_local(eye.global_position))
	_glyphs.position = (origin if t < float(p.resistance) else destination)+Vector3.UP*.03
	_glyphs.visible = t < float(p.impact) and t > .4
	_glyphs.scale = Vector3.ONE * (.7+appear*.6)
	var age := t-float(p.impact)
	var pulse := clampf(age/float(_spec.impact.duree_s),0,1)
	for i in _rings.size():
		var ring := _rings[i]
		ring.visible = age >= 0 and pulse < 1
		ring.position = destination+Vector3.UP*(.035+i*.015)
		ring.scale = Vector3.ONE*(.3+pulse*float(_spec.impact.rayon_m)*(1.0-i*.22))
		(ring.material_override as StandardMaterial3D).albedo_color.a = (1-pulse)*(.3 if reduced else .8)
	for i in _bolts.size():
		var bolt := _bolts[i]
		bolt.visible = age >= 0 and age < .32
		if bolt.visible:
			var a := destination+Vector3.UP*(float(_spec.couronne.hauteur_m)+.8)
			if i>0: a += Vector3(cos(i*2.1),0,sin(i*2.1))*1.6
			var b := destination+Vector3.UP*1.0
			bolt.mesh=FxMeshes.ribbon(FxMeshes.bolt_points(a,b,int(_spec.eclairs.segments),
				float(_spec.eclairs.jitter_m),rng),float(_spec.eclairs.halo_m)*(1.0 if i==0 else .65),to_local(eye.global_position))
			(bolt.material_override as ShaderMaterial).set_shader_parameter("opacity",(.3 if reduced else 1.0)*(1.0-age/.32))
	for i in _debris.size():
		var rock := _debris[i]
		var a := TAU*i/maxf(1,_debris.size())
		rock.visible = age >= 0 and age < .8
		var r := .5+maxf(age,0)*(1.8+(i%3)*.4)
		rock.position = destination+Vector3(cos(a)*r,maxf(0,age*(2.5+(i%4)*.3)-4.5*age*age),sin(a)*r)
		rock.rotation = Vector3(i*.4+t*2,t+i,i*.3)
	if _light != null:
		_light.position = destination+Vector3.UP*1.3
		_light.light_energy = (float(_spec.impact.lumiere)*(1-pulse) if age>=0 else collapse*1.2) * (.25 if reduced else 1.0)
