class_name BattleFigure
## Fabrique du corps d'un combattant en combat et en exploration.
const HEIRLOOMS = preload("res://game/story/story_heirlooms.gd")


## Corps de l'exemplaire [param uid] (« deserteur#2 ») : son tour dans `figures`, pour que quatre
## déserteurs ne soient pas quatre fois le même homme ; sinon `figure`.
static func pick(uid: String, profile: Dictionary) -> String:
	var choices: Array = profile.get("figures", [])
	if choices.is_empty():
		return String(profile.get("figure", ""))
	return String(choices[maxi(0, uid.get_slice("#", 1).to_int() - 1) % choices.size()])


## Corps visible d'un combattant (aussi celui des ennemis qui montent la garde dans un lieu) :
## Kamé, une nuée ([SwarmBody]), un modèle ([CharacterModel]) ou, à défaut, un volume neutre.
static func make(c: Combatant, profile: Dictionary) -> Node3D:
	var figure_id := pick(c.uid, profile)
	var height := float(profile.get("taille", 1.6))
	# Kamé et Alma adultes après leur saut de sept ans, si leur modèle adulte existe ([CharacterAge]).
	if figure_id != "" and CharacterModel.figure_for(figure_id) != figure_id:
		height = CharacterAge.height_of(figure_id, height)
	var root := Node3D.new()
	root.name = c.uid.replace("#", "_")
	root.set_meta("taille", height)
	root.set_meta("combattant", c.base_id)
	if figure_id == "kame":
		var kame := KameModel.new()
		kame.loco = Locomotion.load_hero("kame")
		root.add_child(kame)
		root.ready.connect(func() -> void: HEIRLOOMS.dress(kame, "kame", HeroNames.flags), CONNECT_ONE_SHOT)
		return root
	var swarm := SwarmBody.create(figure_id)
	if swarm != null:
		root.add_child(swarm)
		return root
	var model := CharacterModel.create(figure_id) if figure_id != "" else null
	if model != null:
		model.scale = Vector3.ONE * CharacterModel.size_ratio(figure_id, height)
		root.add_child(model)
		if figure_id == "alma":
			root.ready.connect(func() -> void: HEIRLOOMS.dress(model, "alma", HeroNames.flags), CONNECT_ONE_SHOT)
		return root
	var body := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.height = height
	capsule.radius = 0.24 if c.is_ally() else 0.3
	body.mesh = capsule
	body.position.y = height / 2.0
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("6d6252") if c.is_ally() else Color("4a2a26")
	mat.roughness = 0.85
	body.material_override = mat
	root.add_child(body)
	return root
