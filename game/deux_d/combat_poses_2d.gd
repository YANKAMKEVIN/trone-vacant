class_name CombatPoses2D
extends RefCounted
## Gestes de combat peints du jeu 2D : une planche par personnage et par arme
## (`data/deux_d/figures.json`, « combat » → arme → planche, colonnes, gestes), deux rangées
## (droite, gauche), ou deux fois « lignes » rangées quand les gestes d'un côté tiennent sur
## plusieurs lignes (une lance longue resterait floue sur une seule), l'arme en main dès la garde. Les temps viennent du combat actif
## (`data/personnages/clips_combat.json`, « impacts ») : l'image de l'impact tombe pile quand le
## joueur doit appuyer. Sans planche de combat : la planche de marche ([BattleStage2D]).

const ROWS: Dictionary = {"droite": 0, "gauche": 1}
## Gestes qu'une planche de combat doit avoir (colonne de chacun dans « gestes »).
const POSES: Array[String] = ["garde", "elan", "frappe", "parade", "touche", "victoire"]
## Après l'impact, la frappe tient avant de revenir en garde ; un coup reçu, une parade [D].
const HOLD_STRIKE: float = 0.22
const HOLD_HIT: float = 0.3
const HOLD_GUARD: float = 0.4
## L'image de la frappe arrive un peu avant l'impact, pour qu'on la voie au moment d'appuyer [D].
const LEAD: float = 0.06


## Arme tenue pendant le geste [param usage], vide si elle ne change pas. Un mouvement dit l'arme du
## combattant : son geste de base (« frappe_lance » pour un estoc au sabre) n'est que le corps.
static func weapon_of(usage: String) -> String:
	if BattleMotions.is_motion(usage):
		return str(BattleMotions.recipe(usage).get("arme_visuelle", usage.get_slice(":", 2)))
	return usage.trim_prefix("frappe_") if usage.begins_with("frappe_") else ""


## Planche de combat de [param who] pour [param weapon] (sinon celle de « * »), vide sans planche.
static func sheet(who: String, weapon: String) -> Dictionary:
	var all: Dictionary = Figure2D.entry(who).get("combat", {})
	var own: Dictionary = all.get(weapon, all.get("*", {}))
	if own.is_empty() or not ResourceLoader.exists(str(own.get("planche", ""))):
		return {}
	return own


## Pose la planche [param s] sur [param sprite], tournée vers [param row], geste [param pose].
static func wear(sprite: Sprite3D, s: Dictionary, row: String, pose: String = "garde") -> void:
	sprite.frame = 0
	sprite.hframes = int(s.get("colonnes", POSES.size()))
	sprite.vframes = ROWS.size() * lines(s)
	sprite.texture = load(str(s.planche)) as Texture2D
	sprite.set_meta("rangee_combat", row)
	sprite.set_meta("planche_combat", s)
	# Geste tenu au repos quand la planche le dit (les gardes lèvent la lance au lieu de la croiser).
	if s.has("repos"):
		sprite.set_meta("repos_peint", str(s.repos))
	show(sprite, pose)


## Lignes de gestes par côté sur la planche [param s].
static func lines(s: Dictionary) -> int:
	return maxi(1, int(s.get("lignes", 1)))


## Montre le geste [param pose] (rangée gardée) ; sans ce geste, la garde.
static func show(sprite: Sprite3D, pose: String, token: int = -1) -> void:
	var held := pose
	if pose == "garde":
		pose = str(sprite.get_meta("repos_peint", pose))
	if token < 0:
		sprite.set_meta("pose_terminale", false)
		cancel(sprite)
	elif token != int(sprite.get_meta("geste_peint", 0)):
		return
	var s: Dictionary = sprite.get_meta("planche_combat", {})
	if s.is_empty():
		return
	var extra: Dictionary = s.get("poses_complementaires", {})
	var drawn := extra if extra.get("gestes", {}).has(pose) else s
	for intermediate: Dictionary in s.get("poses_intermediaires", []):
		if intermediate.get("gestes", {}).has(pose):
			drawn = intermediate
			break
	var texture := load(str(drawn.planche)) as Texture2D
	if sprite.texture != texture:
		sprite.frame = 0
		sprite.hframes = int(drawn.get("colonnes", 3))
		sprite.vframes = ROWS.size() * lines(drawn)
		sprite.texture = texture
	var gestures: Dictionary = drawn.get("gestes", {})
	var col := int(gestures.get(pose, gestures.get("garde", 0)))
	var row := int(ROWS.get(str(sprite.get_meta("rangee_combat", "droite")), 0))
	# Un repos dit par la planche reste « la garde » pour la mise en scène : seul le dessin change.
	var own: bool = held == "garde" and pose == str(s.get("repos", ""))
	sprite.set_meta("pose_peinte", held if own else pose)
	SpearReference2D.anchor(sprite, pose)
	sprite.frame = row * lines(drawn) * sprite.hframes + col
	PaintedShadow2D.sync(sprite)



## Centre de la flamme peinte du geste montré, en part de l'image (« flamme » de la planche, relevé
## sur la rangée droite, en miroir sur la gauche) ; (-1, -1) sans flamme peinte.
static func flame_of(sprite: Sprite3D) -> Vector2:
	var s: Dictionary = sprite.get_meta("planche_combat", {})
	var spots: Dictionary = s.get("flamme", {})
	var gestures: Dictionary = s.get("gestes", {})
	var pose := ""
	for name_: String in gestures:
		if int(gestures[name_]) == sprite.frame % (lines(s) * sprite.hframes):
			pose = name_
	if not spots.has(pose):
		return -Vector2.ONE
	var at: Array = spots[pose]
	var mirrored := str(sprite.get_meta("rangee_combat", "droite")) == "gauche"
	return Vector2(1.0 - float(at[0]) if mirrored else float(at[0]), float(at[1]))


## Joue le geste de combat [param usage] ; rend le temps (s, ×1) jusqu'à l'impact, -1 sans planche
## ou pour un geste que la peinture laisse au metteur en scène (chute : le corps s'affaisse).
static func play(sprite: Sprite3D, usage: String, speed: float) -> float:
	if sprite == null or not sprite.has_meta("planche_combat"):
		return -1.0
	if bool(sprite.get_meta("pose_terminale", false)) and not usage in ["chute", "victoire"]:
		return -1.0
	if usage == "coup_recu" and PaintedKameReception2D.play(sprite, speed):
		return CombatClips.impact_of(usage)
	sprite.set_meta("pose_terminale", usage in ["chute", "victoire"])
	var tree := sprite.get_tree()
	cancel(sprite)
	var token := int(sprite.get_meta("geste_peint", 0))
	sprite.set_meta("frappe_peinte", "frappe")
	sprite.set_meta("reprise_peinte_s", HOLD_STRIKE + float(SpearReference2D.data().reprise_s))
	if usage.begins_with("frappe") or usage == "tir" or usage == "incantation":
		var impact := impact_of(usage)
		show(sprite, "elan", token)
		_later(tree, maxf(0.0, impact - LEAD) / speed, sprite, "frappe", token)
		var recovery := float(SpearReference2D.data().reprise_s) \
			if not SpearReference2D.profile(sprite).is_empty() else 0.0
		if recovery > 0.0:
			_later(tree, (impact + HOLD_STRIKE) / speed, sprite, "parade", token)
		_later(tree, (impact + HOLD_STRIKE + recovery) / speed, sprite, "garde", token)
		return impact
	if usage == "parade" or usage == "esquive":
		show(sprite, "parade", token)
		_later(tree, HOLD_GUARD / speed, sprite, "garde", token)
		return CombatClips.impact_of(usage)
	if usage == "coup_recu":
		show(sprite, "touche", token)
		_later(tree, HOLD_HIT / speed, sprite, "garde", token)
		return CombatClips.impact_of(usage)
	if usage == "victoire":
		show(sprite, "victoire", token)
		return 0.0
	if usage == "chute":
		show(sprite, "touche", token)
	return -1.0


## Marqueur de la pose sans la lancer : même résultat que play, pour annoncer le contact.
static func impact_of(usage: String) -> float:
	if usage.begins_with("frappe") or usage in ["tir", "incantation"]:
		var impact := CombatClips.impact_of(usage)
		return impact if impact > 0.0 else CombatClips.impact_of("frappe")
	return CombatClips.impact_of(usage) if usage in ["parade", "esquive", "coup_recu"] else -1.0


## Toute nouvelle intention invalide les rappels de l'ancienne : frappe, parade, chute, arme.
static func cancel(sprite: Sprite3D) -> void:
	sprite.set_meta("geste_peint", int(sprite.get_meta("geste_peint", 0)) + 1)


static func _later(tree: SceneTree, seconds: float, sprite: Sprite3D, pose: String,
		token: int) -> void:
	if tree == null:
		show(sprite, pose, token)
		return
	var id := sprite.get_instance_id()
	tree.create_timer(seconds, false).timeout.connect(func() -> void:
		var alive := instance_from_id(id) as Sprite3D
		if alive != null:
			show(alive, pose, token))
