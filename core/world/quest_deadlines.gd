class_name QuestDeadlines
extends RefCounted
## Les quêtes qui pressent (chapitre 12 : Mariam, une quête d'histoire qu'on peut rater, décision
## de Kevin du 9 décembre). Un délai (`delais` de `data/monde/destinations.json`) court dès que
## « depuis » tient et tant que la quête est à faire et qu'« arrete_si » ne tient pas ; chaque
## voyage par la carte vers une autre destination que la sienne compte un jour (compteur
## « compte » dans les drapeaux). Au bout de « jours », les drapeaux de « rate » sont posés.
## Logique pure : [JourneyLayer] l'appelle au départ, [JourneyScreen] affiche les jours restants.


static func _all() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for d: Variant in Journey.data().get("delais", []):
		if d is Dictionary:
			out.append(d)
	return out


static func _running(flags: Dictionary, d: Dictionary) -> bool:
	if not StoryScene.holds(str(d.get("depuis", "")), flags):
		return false
	if d.has("arrete_si") and StoryScene.holds(str(d.arrete_si), flags):
		return false
	return Journey.quest_state(flags, str(d.get("quete", ""))) == Journey.QuestState.OPEN


## Jours restants avant que [param quest_id] soit ratée ; -1 si aucun délai ne court.
static func days_left(flags: Dictionary, quest_id: String) -> int:
	for d in _all():
		if str(d.get("quete", "")) == quest_id and _running(flags, d):
			return maxi(0, int(d.get("jours", 0)) - int(flags.get(str(d.compte), 0)))
	return -1


## Drapeaux à poser quand l'équipe part vers [param destination] (jours comptés, quêtes ratées).
static func on_travel(flags: Dictionary, destination: String) -> Dictionary:
	var changes := {}
	for d in _all():
		if not _running(flags, d) or str(d.get("destination", "")) == destination:
			continue
		var count := int(flags.get(str(d.compte), 0)) + 1
		changes[str(d.compte)] = count
		if count >= int(d.get("jours", 0)):
			changes.merge(d.get("rate", {}), true)
	return changes


## Erreurs des données (quête ou destination inconnue, compteur absent) pour `check_data`.
static func problems() -> Array[String]:
	var out: Array[String] = []
	for d in _all():
		if Journey.raw(str(d.get("destination", ""))).is_empty():
			out.append("délai : destination inconnue %s" % d.get("destination", ""))
		if str(d.get("compte", "")).is_empty() or int(d.get("jours", 0)) <= 0:
			out.append("délai %s : compte et jours attendus" % d.get("quete", ""))
		if not (d.get("rate", null) is Dictionary):
			out.append("délai %s : rate attendu" % d.get("quete", ""))
	return out
