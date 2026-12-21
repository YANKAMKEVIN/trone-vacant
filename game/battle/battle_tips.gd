class_name BattleTips
extends RefCounted
## Point 72 : explications contextuelles temporaires. La première fois qu'une faiblesse est
## touchée, qu'un coup est esquivé ou paré dans la partie, une phrase courte dit ce qui vient de
## se passer, en bas de l'écran, puis s'efface. Vue une fois, marquée dans la sauvegarde
## (drapeau), elle ne revient plus. Seulement dans les combats du récit (`teach`), jamais en
## démonstration ni en entraînement. Textes et durées [D] : `data/battle/astuces.json`.

const PATH := "res://data/battle/astuces.json"
const NODE_NAME := "Astuce"


static func data() -> Dictionary:
	return DataFile.load_dict(PATH)


## Astuce à montrer pour l'événement [param type] (vide : aucune, ou déjà vue).
static func pending(type: String, flags: Dictionary) -> Dictionary:
	var tip: Dictionary = data().get("astuces", {}).get(type, {})
	if tip.is_empty() or bool(flags.get(String(tip.get("drapeau", "")), false)):
		return {}
	return tip


## Montre l'astuce de [param type] si c'est la première fois ; rend le label posé (ou null).
static func maybe(scene: BattleScene, type: String) -> Label:
	if not scene.teach or scene.autoplay or scene.practice_mode or scene.hud == null:
		return null
	var tip := pending(type, scene.teach_flags)
	if tip.is_empty() or scene.hud.get_node_or_null(NODE_NAME) != null:
		return null
	scene.teach_flags[String(tip.drapeau)] = true
	return show(scene.hud, String(tip.texte))


## Pose la phrase [param text] en bas du [param hud], qui s'efface seule (durée de lecture,
## indépendante de la vitesse du combat).
static func show(hud: Control, text: String) -> Label:
	var spec := data()
	var l := UiStyle.label(text, "texte")
	l.name = NODE_NAME
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	CombatUi.outlined(l)
	var width := minf(hud.size.x * 0.6, 980.0)
	l.size = Vector2(width, 0)
	l.position = Vector2((hud.size.x - width) * 0.5, hud.size.y * 0.74)
	l.modulate.a = 0.0
	hud.add_child(l)
	var fade := float(spec.get("fondu", 0.25))
	var tw := l.create_tween()
	tw.tween_property(l, "modulate:a", 1.0, fade)
	tw.tween_interval(float(spec.get("duree", 3.6)))
	tw.tween_property(l, "modulate:a", 0.0, fade)
	tw.tween_callback(l.queue_free)
	return l
