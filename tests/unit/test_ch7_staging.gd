extends GutTest
## Chapitre 7 : le coup de Bilé se voit, le Colosse plie le genou à l'image, Bilé est tenu,
## et la réplique « plus tard » se dit à Sombé, pas sur le visage de Kamé.

const TAKES := "res://data/recit/interpretation_3d.json"
const SCENES := "res://data/recit/scenes/"


func _steps(scene: String) -> Array:
	return DataFile.load_dict(SCENES + scene + ".json").etapes


func _index(steps: Array, key: String, value: String) -> int:
	for i in steps.size():
		if str(steps[i].get(key, "")).begins_with(value): return i
	return -1


func test_bile_walks_up_then_strikes_and_the_apprentice_takes_it() -> void:
	var steps := _steps("ch7_02_sombe")
	var line := _index(steps, "texte", "Alors tu forgeras")
	assert_eq(str(steps[line - 1].get("id", "")), "sombe_menace", "il marche sur lui avant la réplique")
	assert_eq(str(steps[line + 1].get("id", "")), "sombe_coup", "le coup suit la réplique")
	assert_eq(str(steps[line].get("objet", "")), "coup", "la réplique se dit en plan à deux")
	var takes: Dictionary = DataFile.load_dict(TAKES).scenes
	var strike: Dictionary = takes.sombe_coup
	assert_eq(str(strike.contacts.bile.Right.acteur), "apprenti", "la main de Bilé va au visage de l'apprenti")
	var hit: Array = strike.acteurs.bile
	assert_true(hit.any(func(k: Dictionary) -> bool: return float(k.get("contact", 0.0)) >= 1.0), "le coup porte")
	var victim: Array = strike.acteurs.apprenti
	assert_eq(str(victim[victim.size() - 1].pose), "courbe", "l'apprenti finit courbé, la main à la joue")
	assert_ne(victim[0].position, victim[victim.size() - 1].position, "le coup le fait reculer")


func test_the_colossus_kneels_on_screen_before_the_raised_half_key() -> void:
	var steps := _steps("ch7_11_colosse")
	var line := _index(steps, "texte", "(Le Colosse s'arrête")
	assert_eq(str(steps[line - 1].get("id", "")), "colosse_cle")
	var take: Dictionary = DataFile.load_dict(TAKES).scenes.colosse_cle
	var giant: Array = take.acteurs.colosse
	assert_eq(str(giant[giant.size() - 1].pose), "genou_leve")
	assert_true(bool(take.pieds_au_sol.colosse))
	assert_eq(str(take.objets.kame[0].os), "RightHand", "Kamé lève sa demi-clé")
	assert_eq(str(take.heros.kame[2].pose), "cle_levee")


func test_bile_is_held_by_two_companions() -> void:
	var take: Dictionary = DataFile.load_dict(TAKES).scenes.colosse_pris
	for who: String in ["tidiane", "abena"]:
		assert_true(take.acteurs.has(who), who + " vient le saisir")
		var side: Dictionary = take.contacts[who].values()[0]
		assert_eq(str(side.acteur), "bile")
	assert_eq(str(take.heros.kame[1].pose), "", "Kamé a baissé la clé pour parler")


func test_the_later_line_is_said_in_sombe() -> void:
	var steps := _steps("ch7_11_colosse")
	var travel := -1
	for i in steps.size():
		if steps[i].has("lieu"): travel = i
	assert_gt(travel, 0)
	assert_lt(travel, _index(steps, "dit", "tchakounte"), "le voyage précède la réplique du Doyen")
	assert_lt(travel, _index(steps, "dit", "kalla"), "et celle de Kalla")
	assert_eq(steps[travel - 1].get("pose", {}), {"ch7.etape": "serment"}, "leurs corps sont posés avant d'arriver")
	assert_eq(steps[steps.size() - 1], {"cinematique": false})


## Relecture artistique : le coup se lit (armé tenu), et Abena est à l'image quand elle parle.
func test_the_blow_has_a_held_windup_and_abena_is_framed() -> void:
	var takes: Dictionary = DataFile.load_dict(TAKES).scenes
	var bile: Array = takes.sombe_coup.acteurs.bile
	var armed := bile.filter(func(k: Dictionary) -> bool: return str(k.pose) == "arme")
	assert_eq(armed.size(), 2, "l'armé a un début et une fin")
	# Seconde relecture : l'épaule recule sur plusieurs images au lieu d'un armé d'une image, puis la main traverse.
	assert_eq(str(bile[0].pose), "", "le geste part du repos, à la fermeture de la réplique")
	assert_gt(float(armed[1].temps) - float(bile[0].temps), 0.4, "recul de l'épaule puis armé : assez long pour être vu")
	assert_true(bile.any(func(k: Dictionary) -> bool: return str(k.pose) == "traverse"), "la main traverse au lieu de s'arrêter devant le visage")
	assert_true(takes.colosse_cle.inserts.has("abena"))
	assert_true(takes.colosse_cle.acteurs.has("abena"))
	var cast: Array = DataFile.load_dict("res://data/recit/declencheurs/chambre_foudre.json").acteurs
	assert_true(cast.any(func(a: Dictionary) -> bool: return str(a.personnage) == "abena"), "Abena a un corps posé dans la chambre")
	for step: Dictionary in _steps("ch7_11_colosse"):
		if str(step.get("texte", "")).begins_with("Il… il s'incline"): assert_eq(str(step.objet), "abena")
