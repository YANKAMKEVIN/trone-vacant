class_name MotionReel
extends RefCounted
## Cinématique en motion design (`data/cinematiques/<id>.json`) : une suite de tableaux peints,
## chacun avec un mouvement de caméra lent (zoom et glissement), des lignes de récit qui
## s'écrivent mot à mot, puis un carton de titre. Logique pure : [method frame] dit, pour un
## instant donné, quels tableaux se voient (avec leur opacité et leur cadrage), quelles lignes
## s'affichent et où en est le titre. La mise en scène ([MotionPlayer]) ne fait que l'appliquer.
##
## Deux tableaux voisins se fondent l'un dans l'autre pendant `fondu` secondes : le suivant
## commence `fondu` secondes avant la fin du précédent.

const DIR: String = "res://data/cinematiques/"
## Fondu d'une ligne de récit (entrée et sortie), en secondes [D].
const LINE_FADE_S: float = 0.5
## Écart entre deux mots qui apparaissent, en secondes [D] (motion design : mot par mot).
const WORD_STAGGER_S: float = 0.07
## Durée d'apparition d'un mot (flou → net, montée), en secondes [D].
const WORD_RISE_S: float = 0.45
## Lecture : une ligne reste au moins 1,2 s + 1 s par 15 caractères [D] (lisible sur téléphone).
const READ_BASE_S: float = 1.2
const READ_CHARS_PER_S: float = 15.0
## Une ligne tient sur deux lignes d'écran au plus [D].
const LINE_MAX_CHARS: int = 90
## Règle 6 de la vision : aucune cinématique de plus de 90 secondes.
const MAX_DURATION_S: float = 90.0

var id: String = ""
var music: String = ""
var fade_s: float = 1.2
var shots: Array[Dictionary] = []
var title: Dictionary = {}
## Début de chaque tableau sur la ligne de temps.
var starts: PackedFloat64Array = []


static func load_reel(reel_id: String) -> MotionReel:
	return from_dict(DataFile.load_dict(DIR + reel_id + ".json"))


static func from_dict(data: Dictionary) -> MotionReel:
	var r := MotionReel.new()
	r.id = str(data.get("id", ""))
	r.music = str(data.get("musique", ""))
	r.fade_s = maxf(0.0, float(data.get("fondu", 1.2)))
	for s: Variant in data.get("plans", []):
		if s is Dictionary:
			r.shots.append(s)
	r.title = data.get("titre", {}) if data.get("titre", {}) is Dictionary else {}
	var at := 0.0
	for s: Dictionary in r.shots:
		r.starts.append(at)
		at += shot_duration(s) - r.fade_s
	return r


static func shot_duration(shot: Dictionary) -> float:
	return maxf(0.1, float(shot.get("duree", 8.0)))


func title_duration() -> float:
	return maxf(0.0, float(title.get("duree", 0.0))) if not title.is_empty() else 0.0


## Fin du dernier tableau (le titre suit).
func shots_end() -> float:
	if shots.is_empty():
		return 0.0
	return starts[shots.size() - 1] + shot_duration(shots[shots.size() - 1])


func duration() -> float:
	return shots_end() + title_duration()


## Tout ce qui se voit à l'instant [param t] (secondes depuis le début) :
## `plans` : [{index, image, alpha, zoom, offset: Vector2}] (de l'arrière vers l'avant),
## `lignes` : [{texte, alpha, mots: PackedFloat32Array}] (progrès 0..1 de chaque mot),
## `cartons` : [{sur, titre, alpha, sur_alpha, mots, rail}] ([MotionCards]), `carte` : la carte
## du voyage du tableau qui en porte une ({routes, progres, noms, alpha, zoom, offset}, ou vide),
## `titre` : opacité du titre (0..1), `noir` : opacité du noir par-dessus tout, `fini`.
func frame(t: float) -> Dictionary:
	var out := {"plans": [], "lignes": [], "cartons": [], "carte": {}, "titre": 0.0, "noir": 0.0,
		"fini": t >= duration()}
	for i in shots.size():
		var local := t - starts[i]
		var length := shot_duration(shots[i])
		if local < 0.0 or local > length:
			continue
		var alpha := 1.0
		if fade_s > 0.0:
			alpha = minf(alpha, clampf(local / fade_s, 0.0, 1.0))
			# Le dernier tableau s'efface vers le noir du titre ; les autres restent pleins sous
			# le suivant, qui les recouvre en fondu.
			if i == shots.size() - 1:
				alpha = minf(alpha, clampf((length - local) / fade_s, 0.0, 1.0))
		var cam := camera(shots[i], local / length)
		out.plans.append({"index": i, "image": str(shots[i].get("image", "")), "alpha": alpha,
			"zoom": cam.zoom, "offset": cam.offset})
		for line: Dictionary in lines_of(shots[i]):
			var shown := line_state(line, local)
			if shown.alpha > 0.0:
				# Une ligne s'efface aussi avec son tableau, jamais après lui.
				shown.alpha = minf(shown.alpha, alpha if i == shots.size() - 1 else 1.0)
				out.lignes.append(shown)
		var last_alpha := alpha if i == shots.size() - 1 else 1.0
		for card in MotionCards.cards_of(shots[i]):
			var c := MotionCards.card_state(card, local)
			c.alpha = minf(c.alpha, last_alpha)
			if c.alpha > 0.0:
				out.cartons.append(c)
		var map := MotionCards.map_state(shots[i], local, length)
		if not map.is_empty():
			map["index"] = i
			map["alpha"] = alpha
			map["zoom"] = cam.zoom
			map["offset"] = cam.offset
			out.carte = map
	out.titre = title_alpha(t - shots_end())
	return out


## Cadrage d'un tableau à l'avancée [param p] (0..1) : zoom et décalage (fraction de l'écran),
## interpolés de `camera.de` à `camera.a` [zoom, x, y] avec une courbe douce.
static func camera(shot: Dictionary, p: float) -> Dictionary:
	var cam: Dictionary = shot.get("camera", {}) if shot.get("camera", {}) is Dictionary else {}
	var from := _cam_vec(cam.get("de", [1.05, 0.0, 0.0]))
	var to := _cam_vec(cam.get("a", [1.15, 0.0, 0.0]))
	var k := smoothstep(0.0, 1.0, clampf(p, 0.0, 1.0))
	var v := from.lerp(to, k)
	return {"zoom": maxf(1.0, v.x), "offset": Vector2(v.y, v.z)}


static func _cam_vec(raw: Variant) -> Vector3:
	if raw is Array and (raw as Array).size() >= 3:
		return Vector3(float(raw[0]), float(raw[1]), float(raw[2]))
	return Vector3(1.0, 0.0, 0.0)


static func lines_of(shot: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for l: Variant in shot.get("lignes", []):
		if l is Dictionary:
			out.append(l)
	return out


## État d'une ligne au temps [param local] de son tableau.
static func line_state(line: Dictionary, local: float) -> Dictionary:
	var text := str(line.get("texte", ""))
	var start := float(line.get("debut", 0.0))
	var end := float(line.get("fin", start + 3.0))
	# L'entrée est portée par les mots eux-mêmes (mot par mot) ; la ligne s'efface en bloc.
	var alpha := 0.0
	if local >= start and local <= end:
		alpha = clampf((end - local) / LINE_FADE_S, 0.0, 1.0)
	var words := text.split(" ", false)
	var progress := PackedFloat32Array()
	for w in words.size():
		progress.append(clampf((local - start - w * WORD_STAGGER_S) / WORD_RISE_S, 0.0, 1.0))
	return {"texte": text, "alpha": alpha, "mots": progress}


## Instant où tous les mots d'une ligne sont posés (début + écart des mots + montée du dernier).
static func line_complete_at(line: Dictionary) -> float:
	var words := str(line.get("texte", "")).split(" ", false).size()
	return float(line.get("debut", 0.0)) + maxf(0.0, words - 1.0) * WORD_STAGGER_S + WORD_RISE_S


## Où sauter quand on touche l'écran à l'instant [param t] : si la ligne est en train de
## s'écrire, l'instant où elle est entièrement écrite ; si elle l'est déjà, le début de la
## ligne suivante du tableau, puis du tableau suivant, puis du titre. Au titre : [param t].
func tap_target(t: float) -> float:
	if shots.is_empty() or t >= shots_end():
		return t
	var i := 0
	for k in shots.size():
		if starts[k] <= t:
			i = k
	var local := t - starts[i]
	var lines := lines_of(shots[i])
	for n in lines.size():
		var line: Dictionary = lines[n]
		if local >= float(line.get("fin", 0.0)):
			continue
		var done_at := line_complete_at(line)
		if local < done_at - 0.001:
			return starts[i] + done_at
		if n + 1 < lines.size():
			return starts[i] + float(lines[n + 1].get("debut", 0.0))
		break
	return starts[i + 1] if i + 1 < shots.size() else shots_end()


## Opacité du titre, [param since] secondes après la fin des tableaux : noir, titre qui
## monte, tient, puis s'efface ([D] 0,6 s de noir, 1,4 s d'entrée et de sortie).
func title_alpha(since: float) -> float:
	var length := title_duration()
	if length <= 0.0 or since < 0.0 or since > length:
		return 0.0
	var lead := 0.6
	var ramp := 1.4
	if since < lead:
		return 0.0
	return minf(clampf((since - lead) / ramp, 0.0, 1.0), clampf((length - since) / ramp, 0.0, 1.0))


## Problèmes des données (vide = bon) : durée, tableaux, images, lignes lisibles et dans leur
## tableau, sans chevauchement. Lu par les tests et par le contrôle des données.
func problems() -> PackedStringArray:
	var out := PackedStringArray()
	if id.is_empty():
		out.append("cinématique sans id")
	if shots.is_empty():
		out.append("%s : aucun tableau" % id)
	if duration() > MAX_DURATION_S:
		out.append("%s : %.1f s, plus que les %d s de la vision" % [id, duration(), int(MAX_DURATION_S)])
	for i in shots.size():
		var s := shots[i]
		var name := "%s/%s" % [id, str(s.get("id", i))]
		if shot_duration(s) <= fade_s * 2.0:
			out.append("%s : tableau plus court que ses deux fondus" % name)
		var cam := camera(s, 0.0)
		var cam_end := camera(s, 1.0)
		for c: Dictionary in [cam, cam_end]:
			# Le décalage ne doit jamais montrer le bord de l'image : |décalage| ≤ (zoom − 1) / 2.
			var room := (float(c.zoom) - 1.0) * 0.5 + 0.0001
			if absf(c.offset.x) > room or absf(c.offset.y) > room:
				out.append("%s : le cadrage sort de l'image" % name)
		var previous_end := -1.0
		for l: Dictionary in lines_of(s):
			var text := str(l.get("texte", ""))
			var start := float(l.get("debut", 0.0))
			var end := float(l.get("fin", 0.0))
			if text.strip_edges().is_empty():
				out.append("%s : ligne vide" % name)
			if text.length() > LINE_MAX_CHARS:
				out.append("%s : ligne trop longue (%d car.)" % [name, text.length()])
			if end - start < READ_BASE_S + text.length() / READ_CHARS_PER_S:
				out.append("%s : « %s » trop court pour être lu" % [name, text])
			if start < previous_end:
				out.append("%s : deux lignes se chevauchent" % name)
			if start < 0.0 or end > shot_duration(s) - fade_s * 0.5:
				out.append("%s : ligne hors de son tableau" % name)
			previous_end = end
		out.append_array(MotionCards.problems(name, s, fade_s))
	return out
