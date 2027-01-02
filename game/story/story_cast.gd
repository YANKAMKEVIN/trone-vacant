class_name StoryCast
extends Node3D
## Les personnages posés dans un lieu pour ses scènes : les « acteurs » du fichier des
## déclencheurs et les déclencheurs « pnj » (on leur parle). Chacun prend son modèle 3D
## ([CharacterModel], `data/personnages/modeles.json`) ; sans modèle, un volume neutre (règle 10 :
## jamais de faux modèle). Chacun n'est là que tant que sa condition « si » tient : la
## distribution se met à jour à la fin de chaque scène.

const NPC_HEIGHT: float = 1.6
const NPC_RADIUS: float = 0.28
const ACTING_PATH := "res://data/recit/interpretation_3d.json"

var director: StoryDirector
## Personnages posés : {"si": condition, "body": StaticBody3D, "who": personnage}.
var members: Array[Dictionary] = []
var _fighting: Array[StaticBody3D] = []
var tableaux: Array[Dictionary] = []


static func attach(target: StoryDirector) -> StoryCast:
	var cast := StoryCast.new()
	cast.name = "Personnages"
	cast.director = target
	cast._attach_later.call_deferred(weakref(target.place))
	target.line_presented.connect(cast._on_line)
	target.scene_finished.connect(func(_id: String) -> void: cast.refresh())
	return cast


## Un voyage peut détruire le lieu avant l'ajout différé : ne pas laisser un acteur orphelin.
func _attach_later(parent_ref: WeakRef) -> void:
	var parent := parent_ref.get_ref() as Node
	if parent == null or not parent.is_inside_tree():
		queue_free()
		return
	parent.add_child(self)


func _ready() -> void:
	var place := director.place
	var actors := StoryCatalog.actors(place.layout.id).duplicate()
	var acting := DataFile.load_dict(ACTING_PATH)
	actors.append_array(acting.get("distribution", {}).get(place.layout.id, []))
	tableaux.assign(acting.get("tableaux_lieux", {}).get(place.layout.id, []))
	for actor: Dictionary in actors:
		_add(str(actor.get("id", "")), str(actor.get("personnage", "")), actor)
	for trigger in director.triggers:
		var npc: Variant = trigger.get("pnj", false)
		if npc is String or npc == true:
			var who := str(npc) if npc is String else str(trigger.get("id", ""))
			_add(str(trigger.get("id", "")), who, trigger)
	refresh()


## Montre les personnages dont la condition tient, retire les autres (corps et collision).
func refresh() -> void:
	var scene_id := director.runner.scene.id if director.runner != null else ""
	for member in members:
		var body: StaticBody3D = member.body
		var during := str(member.get("pendant", ""))
		var after := str(member.get("si_apres", ""))
		var stays := not after.is_empty() and StoryScene.holds(after, director.place.state.flags)
		var here := not body in _fighting and (stays or (StoryScene.holds(str(member.si), director.place.state.flags) \
			and (during.is_empty() or during == scene_id)))
		here = here and _speaker_has_entered(str(member.get("depuis_locuteur", "")))
		body.visible = here
		body.process_mode = Node.PROCESS_MODE_INHERIT if here else Node.PROCESS_MODE_DISABLED
		(body.get_node("Collision") as CollisionShape3D).disabled = not here
		if member.get("pose") != null:
			(member.pose as WorkPose).gesture = str(member.gesture)
	preload("res://game/story/performance_aftermath.gd").refresh(self)


## Une entrée après une voix d'appel se déduit de la scène, sans nouveau drapeau sauvegardé.
func _speaker_has_entered(speaker: String) -> bool:
	if speaker.is_empty(): return true
	if director.runner == null: return false
	for index in director.runner.scene.steps.size():
		if str(director.runner.scene.steps[index].get("dit", "")) == speaker:
			return director.runner.index >= index
	return false


## Vrai si le personnage [param who] (modèle) est posé et visible dans le lieu : ses
## compagnons qui suivent le héros ([PartyFollowers]) s'effacent alors.
func shows(who: String) -> bool:
	for m in members:
		if str(m.get("who", "")) == who and (m.body as Node3D).visible:
			return true
	return false


## Personnage posé sous l'identifiant [param id] (null s'il n'y en a pas).
func member(id: String) -> StaticBody3D:
	for m in members:
		if (m.body as Node).name == "Pnj_" + id:
			return m.body
	return null


func _add(id: String, who: String, data: Dictionary) -> void:
	var at: Array = data.get("position", [0, 0])
	var body := StaticBody3D.new()
	body.name = "Pnj_" + id
	body.position = Vector3(float(at[0]), director.place.layout.ground_y(float(at[0]), float(at[1])),
		float(at[1]))
	body.rotation.y = deg_to_rad(float(data.get("orientation_deg", 0.0)))
	var model := CharacterModel.create(str(data.get("corps", who)))
	var pose: WorkPose = null
	if model != null and data.has("geste"):
		pose = WorkPose.attach(model.skeleton, str(data.geste))
		if pose != null:
			pose.gesture = str(data.geste)
			if bool(data.get("geste_pendant_dialogue", false)): pose.hold(str(data.geste))
	if model != null:
		model.play(str(data.get("anim", "idle")))
		body.add_child(model)
	else:
		body.add_child(_volume())
	var shape := CapsuleShape3D.new()
	shape.radius = NPC_RADIUS
	shape.height = NPC_HEIGHT
	var collider := CollisionShape3D.new()
	collider.name = "Collision"
	collider.shape = shape
	collider.position.y = NPC_HEIGHT / 2.0
	body.add_child(collider)
	add_child(body)
	if model != null and not str(data.get("arme", "")).is_empty():
		BattleEquipment.equip(body, str(data.arme), str(data.get("corps", who)))
	members.append({"si": str(data.get("si_3d", data.get("si", ""))), "pendant": str(data.get("pendant", "")),
		"depuis_locuteur": str(data.get("depuis_locuteur", "")),
		"si_apres": str(data.get("si_3d_apres", "")), "body": body, "who": who, "id": id, "pose": pose, "gesture": str(data.get("geste", "")),
		"geste_pendant_dialogue": bool(data.get("geste_pendant_dialogue", false)), "combat": str(data.get("combat", ""))})


func _volume() -> MeshInstance3D:
	var capsule := CapsuleMesh.new()
	capsule.radius = NPC_RADIUS
	capsule.height = NPC_HEIGHT
	var mesh := MeshInstance3D.new()
	mesh.name = "Volume"
	mesh.mesh = capsule
	mesh.position.y = NPC_HEIGHT / 2.0
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("3a4a7a")
	mesh.material_override = material
	return mesh


## Le travail s’interrompt quand une conversation commence, puis reprend à sa fin.
func _on_line(_step: Dictionary) -> void:
	refresh()
	for member in members:
		if member.get("pose") != null and not bool(member.get("geste_pendant_dialogue", false)):
			(member.pose as WorkPose).gesture = ""


## Le corps de récit cède sa place à son double de combat, puis revient après le bilan.
func suspend_for_battle(group: Dictionary, battle: Battle = null) -> void:
	var catalog := BattleCatalog.shared()
	var participants: Array[String] = []
	if battle != null:
		for fighter in battle.fighters:
			if fighter.active:
				participants.append(str(catalog.fighters.get(fighter.base_id, {}).get("personnage_recit", fighter.base_id)))
	else:
		var encounter: Dictionary = catalog.encounters.get(str(group.get("rencontre", "")), {})
		for entry: Dictionary in encounter.get("ennemis", []) + encounter.get("equipe", []):
			var id := str(entry.get("id", ""))
			participants.append(str(catalog.fighters.get(id, {}).get("personnage_recit", id)))
	for member in members:
		var participant := str(member.combat) == str(group.get("id", "")) and not str(member.combat).is_empty()
		participant = participant or str(member.who) in participants
		if participant and not (member.body as StaticBody3D) in _fighting:
			_fighting.append(member.body)
	refresh()


func restore_after_battle() -> void:
	_fighting.clear()
	refresh()
