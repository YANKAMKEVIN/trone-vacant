class_name MotionCards
extends RefCounted
## Ce qu'un tableau de cinématique porte en plus des lignes de récit : des **cartons** au centre
## de l'écran (surtitre + titre : « Chapitre 5 » / « La première province », ou un rôle et un nom
## du générique) et une **carte du voyage** (le trajet qui se trace d'une région à l'autre).
## Logique pure, appelée par [MotionReel] : elle dit, à un instant d'un tableau, l'opacité et
## l'avancée de chacun.

## Entrée et sortie d'un carton, en secondes [D].
const CARD_FADE_S: float = 0.7
## Le titre suit le surtitre de ce délai, mot à mot [D].
const TITLE_DELAY_S: float = 0.35
## Le rail sous le titre se déploie en ce temps, après le titre [D].
const RAIL_S: float = 0.9
## Un nom de région s'allume en ce temps [D].
const NAME_FADE_S: float = 0.5


static func cards_of(shot: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for c: Variant in shot.get("cartons", []):
		if c is Dictionary:
			out.append(c)
	return out


## État d'un carton au temps [param local] de son tableau : `sur` et `titre` (textes), `alpha`
## (sortie en bloc), `sur_alpha` (entrée du surtitre), `mots` (progrès 0..1 de chaque mot du
## titre), `rail` (0..1).
static func card_state(card: Dictionary, local: float) -> Dictionary:
	var start := float(card.get("debut", 0.0))
	var end := float(card.get("fin", start + 4.0))
	var title := str(card.get("titre", ""))
	var alpha := 0.0
	if local >= start and local <= end:
		alpha = clampf((end - local) / CARD_FADE_S, 0.0, 1.0)
	var words := title.split(" ", false)
	var progress := PackedFloat32Array()
	var title_start := start + TITLE_DELAY_S
	for w in words.size():
		var at := title_start + w * MotionReel.WORD_STAGGER_S
		progress.append(clampf((local - at) / MotionReel.WORD_RISE_S, 0.0, 1.0))
	var title_end := title_start + words.size() * MotionReel.WORD_STAGGER_S + MotionReel.WORD_RISE_S
	return {"sur": str(card.get("sur", "")), "titre": title, "alpha": alpha,
		"sur_alpha": clampf((local - start) / CARD_FADE_S, 0.0, 1.0), "mots": progress,
		"rail": clampf((local - title_end) / RAIL_S, 0.0, 1.0)}


## La carte d'un tableau au temps [param local] : `routes` (points dans le repère de la carte,
## héros), `progres` (0..1, le trajet qui se trace, courbe douce), `noms` ([{id, position,
## alpha}] : départ allumé d'emblée, arrivée quand le trajet l'atteint). Vide sans carte.
static func map_state(shot: Dictionary, local: float, length: float) -> Dictionary:
	var map: Variant = shot.get("carte", null)
	if not map is Dictionary:
		return {}
	var start := float(map.get("debut", 0.4))
	var end := float(map.get("fin", length * 0.7))
	var p := smoothstep(0.0, 1.0, clampf((local - start) / maxf(0.1, end - start), 0.0, 1.0))
	var names: Array[Dictionary] = []
	for n: Variant in map.get("noms", []):
		if not n is Dictionary:
			continue
		var at := float(n.get("a", 0.0))
		var lit := clampf((p - at) / maxf(0.05, 1.0 - at), 0.0, 1.0) if at > 0.0 else clampf((local - start + NAME_FADE_S) / NAME_FADE_S, 0.0, 1.0)
		names.append({"texte": str(n.get("texte", "")), "position": n.get("position", [0, 0]), "alpha": lit})
	return {"routes": map.get("routes", []), "progres": p, "noms": names}


## Problèmes des cartons et de la carte d'un tableau (vide = bon), comme [method MotionReel.problems].
static func problems(name: String, shot: Dictionary, fade_s: float) -> PackedStringArray:
	var out := PackedStringArray()
	var length := MotionReel.shot_duration(shot)
	var previous_end := -1.0
	for c in cards_of(shot):
		var text := (str(c.get("sur", "")) + " " + str(c.get("titre", ""))).strip_edges()
		var start := float(c.get("debut", 0.0))
		var end := float(c.get("fin", 0.0))
		if str(c.get("titre", "")).strip_edges().is_empty():
			out.append("%s : carton sans titre" % name)
		if str(c.get("titre", "")).length() > 48 or str(c.get("sur", "")).length() > 48:
			out.append("%s : carton trop long" % name)
		if end - start < MotionReel.READ_BASE_S + text.length() / MotionReel.READ_CHARS_PER_S:
			out.append("%s : carton « %s » trop court pour être lu" % [name, text])
		if start < previous_end:
			out.append("%s : deux cartons se chevauchent" % name)
		if start < 0.0 or end > length - fade_s * 0.5:
			out.append("%s : carton hors de son tableau" % name)
		previous_end = end
	var map: Variant = shot.get("carte", null)
	if map is Dictionary:
		var routes: Array = map.get("routes", [])
		if routes.is_empty() and (map.get("noms", []) as Array).is_empty():
			out.append("%s : carte sans trajet ni lieu" % name)
		for r: Variant in routes:
			if not r is Dictionary or (r.get("points", []) as Array).size() < 2:
				out.append("%s : trajet de moins de deux points" % name)
		if float(map.get("fin", 0.0)) > length - fade_s:
			out.append("%s : le trajet finit pendant le fondu" % name)
	return out
