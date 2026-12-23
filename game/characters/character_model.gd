class_name CharacterModel
extends Node3D
## Le corps visible d'un personnage autre que Kamé (Alma, Fatou, gardes…) : son GLB rigué par
## Mixamo (`data/personnages/modeles.json`), qui joue en boucle l'animation demandée (repos par
## défaut) avec un fondu court. Kamé garde son animateur de déplacement ([KameModel]).
## Personnage absent des données ou modèle introuvable : [method create] rend null, et l'appelant
## garde son volume neutre (règle 10 : jamais de faux modèle).

const PATH: String = "res://data/personnages/modeles.json"
## Couche de rendu des personnages (comme [constant KameModel.CHARACTER_LAYER]).
const CHARACTER_LAYER: int = 2
## Fondu entre deux animations, en secondes [D].
const BLEND: float = 0.2

static var _entries: Dictionary = {}

var id: String = ""
var entry: Dictionary = {}
## Fichier réellement chargé (`model` de l'entrée, ou sa version `_haut` : [method resolve]).
var model_path: String = ""
var model: Node3D
var player: AnimationPlayer
var skeleton: Skeleton3D
## Ressorts des vêtements (pagne, robe : [SecondaryMotion]), ou null.
var tissues: SpringBoneSimulator3D
## Vrai si la charte des peaux habille ce corps ([SkinLook]).
var skinned: bool = false
## Pieds droits en marche et en course ([FootAligner]) ; null sans squelette Mixamo humain.
var feet: FootAligner
## Souffle et flottement de la tête au repos ([IdleLife]) ; null sans squelette Mixamo humain.
var life: IdleLife
## Base de combat locale au corps ; vide en exploration.
var combat_idle: String = ""


## Entrée de [param character_id] dans `modeles.json`, ou {}.
static func entry_of(character_id: String) -> Dictionary:
	if _entries.is_empty():
		_entries = DataFile.load_dict(PATH)
	var found: Variant = _entries.get(character_id, {})
	return found if found is Dictionary else {}


## Vrai si [param character_id] a un modèle utilisable (donnée et fichier présents).
static func has_model(character_id: String) -> bool:
	var data := entry_of(character_id)
	return not data.is_empty() and ResourceLoader.exists(String(data.get("model", "")))


## Fichier à charger pour le modèle [param path] : sa version `_haut` si le niveau de graphismes
## en cours la demande et qu'elle existe, sinon [param path] ([ModelVariants]). Sans autoload
## `Graphics` (outils lancés par `-s`) : la version légère.
static func resolve(path: String) -> String:
	var tree := Engine.get_main_loop() as SceneTree
	var graphics: Node = tree.root.get_node_or_null("Graphics") if tree != null else null
	var detail := str(graphics.call("model_detail")) if graphics != null else ModelVariants.LIGHT
	return ModelVariants.pick(path, detail)


## Échelle d'une bête ou d'un corps en chaîne pour une variante plus grande que son modèle (le
## Grand Crocodile porte le corps du crocodile, agrandi) ; 1 pour un humain ou sans taille au modèle.
static func size_ratio(character_id: String, height: float) -> float:
	var data := entry_of(character_id)
	if String(data.get("squelette", "mixamo")) == "mixamo" or float(data.get("taille", 0.0)) <= 0.0:
		return 1.0
	return height / float(data["taille"])


## Figure montrée pour [param character_id] à son âge du moment ([CharacterAge] : Kamé et Alma
## adultes après leur saut de sept ans) ; l'enfant tant que le modèle adulte manque.
static func figure_for(character_id: String, flags: Dictionary = HeroNames.flags) -> String:
	var aged := CharacterAge.figure_of(character_id, flags)
	return aged if aged == character_id or has_model(aged) else character_id


## Corps de [param character_id] à son âge du moment ([method figure_for]), prêt à poser dans la
## scène, ou null s'il n'a pas de modèle.
static func create(character_id: String, flags: Dictionary = HeroNames.flags) -> CharacterModel:
	var figure := figure_for(character_id, flags)
	if not has_model(figure):
		return null
	var body := CharacterModel.new()
	body.id = figure
	body.entry = entry_of(figure)
	body.name = character_id
	body._build()
	return body


## Hauteur visée (mètres, donnée), utile aux plaques et aux anneaux de combat.
func height() -> float:
	return float(entry.get("taille", 1.6))


## Joue l'animation de l'usage [param usage] (idle, walk, talk…) en boucle ; usage inconnu :
## repos. Rend le nom du clip joué.
func play(usage: String = "idle") -> String:
	var clips: Dictionary = entry.get("clips", {})
	var clip := String(clips.get(usage, clips.get("idle", "")))
	if usage == "idle" and not combat_idle.is_empty():
		clip = combat_idle
	if player == null or not player.has_animation(clip):
		return ""
	player.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
	player.play(clip, BLEND)
	if feet != null:
		feet.influence = 1.0 if usage in FootAligner.GAIT_USAGES else 0.0
	return clip


## Joue une fois l'animation de l'usage [param usage] (attack…), puis reprend le repos en boucle.
## Rend le clip joué, ou "" si le modèle n'a pas cet usage (l'appelant garde son seul élan).
func play_once(usage: String) -> String:
	var clips: Dictionary = entry.get("clips", {})
	var clip := String(clips.get(usage, ""))
	if player == null or clip == "" or not player.has_animation(clip):
		return ""
	player.get_animation(clip).loop_mode = Animation.LOOP_NONE
	player.play(clip, BLEND)
	if feet != null:
		feet.influence = 0.0
	var idle := String(clips.get("idle", ""))
	if not combat_idle.is_empty():
		idle = combat_idle
	if player.has_animation(idle):
		player.queue(idle)
	return clip


## Nage (compagnon dans l'eau) : joue en boucle le clip d'exploration [param clip] (« nage »,
## « sur_place_eau »), reciblé à la première demande ([ExplorationClips]). Rend faux sans clip.
func play_exploration(clip: String) -> bool:
	if player == null or skeleton == null:
		return false
	var full := ExplorationClips.full_name(clip)
	if not player.has_animation(full):
		ExplorationClips.attach(player, skeleton, model_path)
	if not player.has_animation(full):
		return false
	player.get_animation(full).loop_mode = Animation.LOOP_LINEAR
	if player.current_animation != full:
		player.play(full, BLEND)
	if feet != null:
		feet.influence = 0.0
	return true


func _build() -> void:
	model_path = resolve(String(entry.get("model", "")))
	var scene: PackedScene = load(model_path)
	model = scene.instantiate()
	model.name = "Modele"
	model.rotation.y = deg_to_rad(float(entry.get("yaw_offset_deg", 0.0)))
	add_child(model)
	var players := model.find_children("*", "AnimationPlayer", true, false)
	player = players[0] if not players.is_empty() else null
	var skeletons := model.find_children("*", "Skeleton3D", true, false)
	skeleton = skeletons[0] if not skeletons.is_empty() else null
	for mesh: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		mesh.set_layer_mask_value(CHARACTER_LAYER, true)
	if String(entry.get("squelette", "mixamo")) == "mixamo":
		CombatClips.attach(player, skeleton)
	if entry.has("corps"):
		# Corps partagé : même squelette, à la taille de celui qui le porte.
		model.scale *= height() / float(entry_of(str(entry.corps)).get("taille", height()))
	if entry.has("tenue"):
		CharacterOutfit.dress(model, load(str(entry.tenue)), 0.825 if entry.get("garder_tete", false) else 0.0)
	CharacterOutfit.wear(self, entry.get("accessoires", []))
	tissues = SecondaryMotion.attach(skeleton, model, id, SecondaryMotion.tier_allows())
	skinned = SkinLook.apply(model, id) > 0
	FaceLife.attach(model, model_path)
	set_process(skinned)
	if skeleton != null:
		feet = FootAligner.attach(skeleton, entry.get("pieds", {}))
		life = IdleLife.attach(skeleton, player, id, entry)
	play("idle")


func _process(_delta: float) -> void:
	SkinLook.sync_fog(get_viewport())


## Joue une fois le geste de combat [param usage] ([CombatClips]) puis reprend le repos ; rend
## sa durée en secondes, ou 0 s'il n'existe pas (le geste garde son seul élan du corps).
func play_combat(usage: String, rate: float = 1.0) -> float:
	var clip := CombatMotionLibrary.prepare(usage, player, skeleton, entry)
	if clip.is_empty():
		return 0.0
	player.set_meta("mouvement_actif", clip.get_slice("/", 1))
	player.play(clip, BLEND, rate)
	var idle := String((entry.get("clips", {}) as Dictionary).get("idle", ""))
	if not combat_idle.is_empty():
		idle = combat_idle
	if player.has_animation(idle) and usage != "chute":
		player.queue(idle)
	return player.get_animation(clip).length / maxf(rate, 0.01)


func combat_impact(usage: String) -> float:
	return CombatMotionLibrary.marker(usage, entry) \
		if CombatMotionLibrary.supports(usage, player, entry) else -1.0


func prepare_combat(usage: String) -> void:
	CombatMotionLibrary.prepare(usage, player, skeleton, entry)


func set_battle_guard(usage: String) -> void:
	combat_idle = BattleGuardPose.prepare(usage, player, skeleton)
	if combat_idle.is_empty():
		return
	if life != null and not combat_idle in life.clip_names:
		life.clip_names.append(combat_idle)
	play("idle")
	player.advance(0.0)
