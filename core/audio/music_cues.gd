class_name MusicCues
extends RefCounted
## Quand jouer quelle musique en dehors des lieux (`data/audio/declencheurs.json`, section
## « musique ») : musique d'une rencontre (boss, phases d'un duel selon les points de vie), musique
## de fin, jingle de fin de chapitre. Logique pure : les lecteurs sont [member music_sink] et
## [member jingle_sink] (l'autoload `Audio` par défaut ; les tests les remplacent).

## Reçoit l'identifiant de la musique à jouer ; vide : l'autoload Audio.
static var music_sink: Callable = Callable()
## Reçoit l'identifiant du jingle à jouer ; vide : l'autoload Audio.
static var jingle_sink: Callable = Callable()


static func _section() -> Dictionary:
	return SoundCues.data().get("musique", {})


## Réglage de [param encounter] ({} : la musique de combat ordinaire).
static func _entry(encounter: String) -> Dictionary:
	return (_section().get("combat", {}).get("rencontres", {}) as Dictionary).get(encounter, {})


## Phases de musique de [param encounter] ({} : aucune) : cible, seuils, musiques.
static func phases(encounter: String) -> Dictionary:
	var name_ := str(_entry(encounter).get("phases", ""))
	return (_section().get("combat", {}).get("phases", {}) as Dictionary).get(name_, {})


## Musique de combat de [param encounter] à la phase [param phase] ; "" : celle du catalogue.
static func battle_track(encounter: String, phase: int = 0) -> String:
	var spec := phases(encounter)
	if spec.is_empty():
		return str(_entry(encounter).get("musique", ""))
	var tracks: Array = spec.get("musiques", [])
	return str(tracks[clampi(phase, 0, tracks.size() - 1)]) if not tracks.is_empty() else ""


## Phase atteinte quand l'ennemi visé garde la part [param ratio] de ses points de vie : une de
## plus à chaque seuil franchi (ratio ≤ seuil), jamais moins que [param previous].
static func phase_for(encounter: String, ratio: float, previous: int = 0) -> int:
	var phase := previous
	var thresholds: Array = phases(encounter).get("seuils", [])
	for i in thresholds.size():
		if ratio <= float(thresholds[i]):
			phase = maxi(phase, i + 1)
	return phase


## Part des points de vie des ennemis visés par les phases de [param encounter] (1.0 : aucun).
static func target_ratio(encounter: String, enemies: Array) -> float:
	var target := str(phases(encounter).get("cible", ""))
	var hp := 0
	var total := 0
	for c: Combatant in enemies:
		if not target.is_empty() and c.base_id.begins_with(target):
			hp += maxi(c.hp, 0)
			total += c.max_hp
	return float(hp) / float(total) if total > 0 else 1.0


## Musique de la fin [param ending] (« couronnement », « prix_fort », « exil »), ou "".
static func ending(ending_id: String) -> String:
	return str((_section().get("fins", {}) as Dictionary).get(ending_id, ""))


static func chapter_jingle() -> String:
	return str(_section().get("jingle", {}).get("id", ""))


## Chapitres (leur id) achevés d'après [param flags] et absents de [param before] : ceux qui
## viennent de finir, sauf ceux qui ont une musique de fin à eux.
static func just_finished(before: Array, flags: Dictionary) -> Array[String]:
	var out: Array[String] = []
	var skip: Array = _section().get("jingle", {}).get("sans", [])
	for c in Chapters.all():
		var id := str(c.get("id", ""))
		if Chapters.finished(c, flags) and not id in before and not id in skip:
			out.append(id)
	return out


## Chapitres achevés d'après [param flags] (leur id).
static func finished_ids(flags: Dictionary) -> Array:
	return Chapters.all().filter(func(c: Dictionary) -> bool: return Chapters.finished(c, flags)) \
		.map(func(c: Dictionary) -> String: return str(c.get("id", "")))


static func play_ending(ending_id: String) -> bool:
	return _play(ending(ending_id), music_sink, "play_music")


static func play_jingle() -> bool:
	return _play(chapter_jingle(), jingle_sink, "play_jingle")


static func _play(id: String, sink: Callable, method: String) -> bool:
	if id.is_empty():
		return false
	if sink.is_valid():
		sink.call(id)
		return true
	var tree := Engine.get_main_loop() as SceneTree
	var audio: Node = tree.root.get_node_or_null("Audio") if tree != null else null
	if audio == null or audio.catalog == null or audio.catalog.music(id).is_empty():
		return false
	audio.call(method, id)
	return true
