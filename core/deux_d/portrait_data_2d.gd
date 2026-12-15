class_name PortraitData2D
extends RefCounted
## Portraits des dialogues en 2D (data/deux_d/portraits.json) : quel fichier, quelle case, quel côté.
## Logique pure : sans fichier peint déclaré pour un personnage, pas de portrait.

const PATH := "res://data/deux_d/portraits.json"
static var _data: Dictionary = {}


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(PATH)
	return _data


## Fichier peint de [param who] ("" sans portrait).
static func file_of(who: String, settings: Dictionary = data()) -> String:
	var entry: Variant = (settings.get("personnages", {}) as Dictionary).get(who, {})
	return str((entry as Dictionary).get("fichier", "")) if entry is Dictionary else ""


## Figure à montrer pour [param who] : l'adulte une fois son saut de sept ans passé.
static func figure_of(who: String, flags: Dictionary = HeroNames.flags, settings: Dictionary = data()) -> String:
	var grown: Dictionary = (settings.get("adultes", {}) as Dictionary).get(who, {})
	if not grown.is_empty() and bool(flags.get(str(grown.drapeau), false)):
		return str(grown.figure)
	return CharacterAge.figure_of(who, flags)


## Vrai si le fichier de [param who] est une grille d'expressions (sinon un seul visage).
static func is_sheet(who: String, settings: Dictionary = data()) -> bool:
	return bool(((settings.get("personnages", {}) as Dictionary).get(who, {}) as Dictionary).get("planche", false))


## Expression peinte pour l'humeur [param mood] (neutre si inconnue).
static func expression_of(mood: String, settings: Dictionary = data()) -> String:
	return str((settings.get("humeurs", {}) as Dictionary).get(mood, "neutre"))


## Index de la case de l'expression [param expression] dans la grille (0 si inconnue).
static func cell_of(expression: String, settings: Dictionary = data()) -> int:
	return maxi(0, (settings.get("expressions", []) as Array).find(expression))


## Kamé parle à gauche, tous les autres à droite.
static func is_left(who: String, settings: Dictionary = data()) -> bool:
	return who in (settings.get("gauche", []) as Array)


## Grand buste de [param who] ("" sans planche de bustes : on garde son visage carré).
static func bust_file_of(who: String, settings: Dictionary = data()) -> String:
	return str(((settings.get("bustes", {}) as Dictionary).get("personnages", {}) as Dictionary).get(who, ""))


## Case de la planche de bustes pour l'humeur [param mood] (0, neutre, si inconnue).
static func bust_cell_of(mood: String, settings: Dictionary = data()) -> int:
	var busts: Dictionary = settings.get("bustes", {})
	var expression := str((busts.get("humeurs", {}) as Dictionary).get(mood, "neutre"))
	return maxi(0, (busts.get("expressions", []) as Array).find(expression))


## Vrai pour les répliques de mise en scène « cinéma » (humeur forte, ou « cinema »: true).
static func is_cinema(step: Dictionary, settings: Dictionary = data()) -> bool:
	if bool(step.get("cinema", false)):
		return true
	return DialogueCut.mood_of(step) in ((settings.get("bustes", {}) as Dictionary).get("cinema", []) as Array)


## Vrai s'il faut retourner le buste de [param who] pour qu'il regarde vers le centre de l'écran
## (demande de Kevin, 15/12) : à gauche il doit regarder vers la droite, à droite vers la gauche.
## `bustes.regard` dit où le visage peint regarde (« gauche », « droite » ou « face », sans effet).
static func mirrored(who: String, on_left: bool, settings: Dictionary = data()) -> bool:
	var gaze := str(((settings.get("bustes", {}) as Dictionary).get("regard", {}) as Dictionary).get(who, "face"))
	return (on_left and gaze == "gauche") or (not on_left and gaze == "droite")


## Problèmes de cohérence des données (vide si tout va bien).
static func problems(settings: Dictionary = data()) -> PackedStringArray:
	var out := PackedStringArray()
	var expressions: Array = settings.get("expressions", [])
	for mood: String in settings.get("humeurs", {}):
		if not expressions.has(settings["humeurs"][mood]):
			out.append("humeur %s : expression inconnue" % mood)
	for who: String in settings.get("personnages", {}):
		if not ResourceLoader.exists(file_of(who, settings)):
			out.append("%s : portrait introuvable" % who)
	var busts: Dictionary = settings.get("bustes", {})
	var names: Array = busts.get("expressions", [])
	if names.size() != int(busts.get("colonnes", 1)) * int(busts.get("lignes", 1)):
		out.append("bustes : %d expressions pour la grille" % names.size())
	for mood: String in busts.get("humeurs", {}):
		if not names.has(busts["humeurs"][mood]):
			out.append("bustes, humeur %s : expression inconnue" % mood)
	for who: String in busts.get("personnages", {}):
		if not ResourceLoader.exists(bust_file_of(who, settings)):
			out.append("%s : buste introuvable" % who)
		if not str((busts.get("regard", {}) as Dictionary).get(who, "")) in ["gauche", "droite", "face"]:
			out.append("%s : regard du buste à dire (gauche, droite ou face)" % who)
	return out
