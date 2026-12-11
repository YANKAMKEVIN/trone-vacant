class_name CampBanners
extends RefCounted
## Les bannières du camp de l'Aube (dossier 11, chapitre 12) : chaque compagnon gardé, chaque
## frère rallié et chaque province jurée y plante la sienne ; le joueur voit son armée grandir
## en marchant dans le camp. Section « bannieres » d'un lieu : {id, nom, texture, position [x, z],
## yaw_deg, « si » (condition sur les drapeaux) et/ou « membre » (dans l'une des équipes)}.
## Logique pure : [BannerPoles] plante ce que rend [method raised].


## Bannières levées, dans l'ordre des données. [param members] : identifiants de tous les
## combattants des équipes (actifs, réserve, équipes rangées).
static func raised(banners: Array, flags: Dictionary, members: Array) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for b: Variant in banners:
		if not b is Dictionary:
			continue
		var banner: Dictionary = b
		if banner.has("membre") and not members.has(str(banner.membre)):
			continue
		if not StoryScene.holds(str(banner.get("si", "")), flags):
			continue
		out.append(banner)
	return out


## Tous les combattants de la partie : équipe en cours et équipes rangées (`state.parties`).
static func members_of(state: GameState) -> Array:
	var out: Array = []
	var lists: Array = [state.party.active, state.party.reserve]
	for stored: Variant in state.parties.values():
		if stored is Dictionary:
			lists.append((stored as Dictionary).get("actifs", []))
			lists.append((stored as Dictionary).get("reserve", []))
	for ids: Variant in lists:
		for id: Variant in ids:
			if not out.has(str(id)):
				out.append(str(id))
	return out
