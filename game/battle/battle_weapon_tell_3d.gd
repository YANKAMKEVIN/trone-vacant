class_name BattleWeaponTell3D
extends Node
## Lecture de préparation sur l'arme réelle, sans effacer la peau et les vêtements.
const PATH := "res://data/battle/lecture_arme_3d.json"
var weapon: MeshInstance3D
var previous: Material
var overlay: StandardMaterial3D
var elapsed := 0.0
var duration := 0.0
var alpha := 0.0

static func show(stage: BattleStage, uid: String, seconds: float) -> bool:
	if stage is BattleStage2D: return false
	var figure := stage.figure(uid)
	if figure == null: return false
	var held := String(figure.get_meta("arme_combat", ""))
	var mesh := figure.find_child("Arme_" + held, true, false) as MeshInstance3D
	if held.is_empty() or mesh == null: return false
	var old := figure.get_node_or_null("LectureArme3D")
	if old != null:
		figure.remove_child(old)
		old.queue_free()
	var spec := DataFile.load_dict(PATH)
	var node := BattleWeaponTell3D.new()
	node.name = "LectureArme3D"
	node.weapon = mesh
	node.previous = mesh.material_overlay
	node.duration = maxf(float(spec.duree_min_s), seconds)
	node.alpha = float(spec.alpha_reduit if stage.reduced_motion else spec.alpha)
	node.overlay = StandardMaterial3D.new()
	node.overlay.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	node.overlay.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	node.overlay.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	node.overlay.albedo_color = Color(str(spec.couleur))
	node.overlay.albedo_color.a = 0.0
	figure.add_child(node)
	mesh.material_overlay = node.overlay
	return true

## Réussite d’un timing : souligner l’arme, jamais repeindre peau/tenue en blanc opaque.
static func flare(stage: BattleStage, uid: String, seconds: float) -> bool:
	if stage is BattleStage2D: return false
	var figure := stage.figure(uid)
	if figure == null or BattleEquipment.skeleton_of(figure) == null: return false
	if not show(stage, uid, seconds / stage.speed):
		stage.fx.spawn("motes", figure.position, UiTokens.color("OR"), float(figure.get_meta("taille", 1.7)))
	return true

func _process(delta: float) -> void:
	elapsed += delta
	if not is_instance_valid(weapon) or elapsed >= duration:
		queue_free()
		return
	overlay.albedo_color.a = sin(PI * clampf(elapsed / duration, 0.0, 1.0)) * alpha

func _exit_tree() -> void:
	# Une parade/chute plus récente garde la priorité sur cette simple préparation.
	if is_instance_valid(weapon) and weapon.material_overlay == overlay:
		weapon.material_overlay = previous
