class_name DefenseSignature
extends RefCounted
## Point 43 : parade, parade parfaite, esquive et saut ne se ressemblent plus à l'écran. En
## plus du mot, du son et du geste, chaque défense réussie laisse sa propre trace : gerbe
## d'étincelles dorées sur l'arme pour une parade (plus une onde au sol pour la parfaite),
## poussière basse et claire là où le pied a glissé pour une esquive ou un saut. Un coup reçu
## garde l'éclat rouge de la technique : on lit d'un coup d'œil qui a paré, qui a esquivé, qui a
## encaissé. Absent en 2D (les planches peintes portent déjà le geste). Réglages [D] :
## `presentation.json` → « signature_defense ».


static func settings() -> Dictionary:
	return BattleSettings.presentation().get("signature_defense", {})


## Effets (liste de `{effet, couleur}`) de la défense [param type] ; vide si aucune.
static func effects_of(type: String) -> Array:
	var spec := settings()
	if not bool(spec.get("actif", true)):
		return []
	return spec.get("par_defense", {}).get(type, [])


## Joue la trace de la défense [param type] de [param uid] ; rend le nombre d'effets lancés.
static func play(stage: BattleStage, type: String, uid: String) -> int:
	if stage == null or stage is BattleStage2D or stage.fx == null:
		return 0
	var f := stage.figure(uid)
	if f == null:
		return 0
	var count := 0
	for entry: Variant in effects_of(type):
		var e := entry as Dictionary
		stage.fx.spawn(String(e.get("effet", "")), f.global_position,
			Color(String(e.get("couleur", "f4eedd"))), float(e.get("hauteur", 1.6)))
		count += 1
	return count
