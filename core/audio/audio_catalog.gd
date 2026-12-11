class_name AudioCatalog
extends RefCounted
## Catalogue des musiques et bruitages (`data/audio/audio.json`) : quel fichier jouer pour un
## identifiant, sur quel bus, et quel son répond à un événement de jeu (combat, toucher, pas).
## Logique pure : aucun lecteur ici, testable sans écran ni carte son.

const DEFAULT_PATH: String = "res://data/audio/audio.json"

var data: Dictionary = {}
var _last: Dictionary = {}


static func load_default() -> AudioCatalog:
	return from_dict(DataFile.load_dict(DEFAULT_PATH))


static func from_dict(values: Dictionary) -> AudioCatalog:
	var catalog := AudioCatalog.new()
	catalog.data = values
	return catalog


func music(id: String) -> Dictionary:
	return data.get("musiques", {}).get(id, {})


func sound(id: String) -> Dictionary:
	return data.get("sons", {}).get(id, {})


## Nom du bus d'une catégorie (musique, effets, interface).
func bus(category: String) -> String:
	return String(data.get("bus", {}).get(category, "Master"))


func fade() -> float:
	return float(data.get("fondu_s", 1.0))


## Fondu de la musique du lieu quand elle revient après un combat.
func resume_fade() -> float:
	return float(data.get("fondu_reprise_s", fade()))


## Un des fichiers du son [param id], jamais deux fois de suite le même s'il y en a plusieurs.
func pick_file(id: String, rng: RandomNumberGenerator) -> String:
	var files: Array = sound(id).get("fichiers", [])
	if files.is_empty():
		return ""
	var index := rng.randi_range(0, files.size() - 1)
	if files.size() > 1 and index == int(_last.get(id, -1)):
		index = (index + 1) % files.size()
	_last[id] = index
	return String(files[index])


## Facteur de hauteur au hasard autour de 1 (± `hauteur` du son), pour que les répétitions varient.
func pick_pitch(id: String, rng: RandomNumberGenerator) -> float:
	var spread := float(sound(id).get("hauteur", 0.0))
	return 1.0 + rng.randf_range(-spread, spread)


func place_music(place: String) -> String:
	return String(data.get("lieux", {}).get(place, {}).get("musique", ""))


## Musique d'un lieu selon ses conditions de climat ([ClimateResolver] : `region`, `moment`) :
## la musique propre au lieu d'abord (salle du trône), sinon celle de sa région au moment
## donné. Un lieu sans climat peut nommer sa région dans `lieux` ; son éclairage d'histoire
## (fête, nuit, aube) tient alors lieu de moment.
func music_for(place: String, conditions: Dictionary = {}, lighting: String = "") -> String:
	var own := place_music(place)
	if not own.is_empty():
		return own
	var entry: Dictionary = data.get("lieux", {}).get(place, {})
	var region := String(conditions.get("region", entry.get("region", "")))
	var moment := String(conditions.get("moment", ""))
	if moment.is_empty():
		moment = String(data.get("eclairages", {}).get(lighting, entry.get("moment", "jour")))
	return region_music(region, moment)


## Boucle de la région [param region] au [param moment] (matin, jour, soir, nuit), ou "".
func region_music(region: String, moment: String) -> String:
	var variant := String(data.get("moments", {}).get(moment, moment))
	return String(data.get("regions", {}).get(region, {}).get(variant, ""))


func place_steps(place: String) -> String:
	return String(data.get("lieux", {}).get(place, {}).get("pas", ""))


func battle_music() -> String:
	return String(data.get("combat", {}).get("musique", ""))


## Réglages du compresseur qui efface la musique sous les coups pendant le combat ({} : aucun).
func battle_mix() -> Dictionary:
	return data.get("combat", {}).get("mixage", {})


func battle_ending(outcome: String) -> String:
	return String(data.get("combat", {}).get("fins", {}).get(outcome, ""))


## Son d'un événement de combat ([Battle]) ; [param ally] : l'événement concerne l'équipe.
func battle_event(event: Dictionary, ally: bool) -> String:
	var map: Dictionary = data.get("combat", {}).get("evenements", {})
	var key := String(event.get("type", ""))
	match key:
		"degats":
			if bool(event.get("critique", false)):
				key = "critique"
			elif int(event.get("montant", 0)) <= 0:
				key = "bloque"
		"tour":
			key = "tour_allie" if ally else ""
	return String(map.get(key, ""))


## Son d'un retour tactile ([method UiStyle.vibrate]), ou "".
func feedback(vibration: String) -> String:
	return String(data.get("retours", {}).get(vibration, ""))


## Nombre de pas posés quand la phase de marche passe de [param before] à [param after]
## (phases dans [0, 1[, un cycle = deux pas).
func steps_between(before: float, after: float) -> int:
	var span := fposmod(after - before, 1.0)
	var count := 0
	for p in data.get("pas", {}).get("phases", []):
		var d := fposmod(float(p) - before, 1.0)
		if d > 0.0 and d <= span:
			count += 1
	return count


func steps_min_speed() -> float:
	return float(data.get("pas", {}).get("vitesse_min", 0.3))


## Erreurs du catalogue : fichier absent, identifiant inconnu, bus inconnu.
func problems() -> Array[String]:
	var out: Array[String] = []
	for id: String in data.get("musiques", {}):
		var path := String(music(id).get("fichier", ""))
		if not ResourceLoader.exists(path):
			out.append("musique %s : fichier absent %s" % [id, path])
	for id: String in data.get("sons", {}):
		var entry := sound(id)
		if not data.get("bus", {}).has(String(entry.get("bus", ""))):
			out.append("son %s : bus inconnu" % id)
		var files: Array = entry.get("fichiers", [])
		if files.is_empty():
			out.append("son %s : aucun fichier" % id)
		for path in files:
			if not ResourceLoader.exists(String(path)):
				out.append("son %s : fichier absent %s" % [id, path])
	var refs: Array[String] = [battle_music()]
	for place: String in data.get("lieux", {}):
		refs.append(music_for(place))
	# Chaque région a une boucle pour chaque moment de la journée.
	for region: String in data.get("regions", {}):
		for moment: String in data.get("moments", {}):
			var id := region_music(region, moment)
			refs.append(id if not id.is_empty() else "%s (%s)" % [region, moment])
	for outcome: String in data.get("combat", {}).get("fins", {}):
		refs.append(battle_ending(outcome))
	for id in refs:
		if music(id).is_empty():
			out.append("musique inconnue : %s" % id)
	var sounds: Array = data.get("combat", {}).get("evenements", {}).values()
	sounds.append_array(data.get("retours", {}).values())
	for place: String in data.get("lieux", {}):
		if not place_steps(place).is_empty():  # un lieu sans pas propres est permis
			sounds.append(place_steps(place))
	for id in sounds:
		if sound(String(id)).is_empty():
			out.append("son inconnu : %s" % id)
	return out
