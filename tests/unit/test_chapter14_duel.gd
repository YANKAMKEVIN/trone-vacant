extends GutTest
## Le duel du chapitre 14 (dossier 11, sections 6.5, 8 et 9) : Essomba seul contre les jumeaux et
## l'équipe, en trois phases. La première et la deuxième finissent quand il est à genoux (la
## lecture du testament coupe le combat) ; la troisième dépend de la fin : il pose son arme
## (couronnement), il meurt de la main de Kamé (prix fort), ou les jumeaux ne gagnent pas
## (exil : combat perdu sans retour à la sauvegarde). Chaque phase se joue avec l'équipe de la
## partie, Kamé et Alma obligatoires ; Les Deux Moitiés (liée 15) s'ouvre par l'histoire.

const PHASES: Array[String] = ["essomba_1", "essomba_2", "essomba_couronnement",
	"essomba_prix_fort", "essomba_exil"]

var fighters: Dictionary
var encounters: Dictionary
var techniques: Dictionary


func before_all() -> void:
	fighters = DataFile.load_dict("res://data/battle/combattants.json")
	encounters = DataFile.load_dict("res://data/battle/rencontres.json")
	techniques = DataFile.load_dict("res://data/battle/techniques.json")


func _e(id: String) -> Dictionary:
	return encounters.get("ch14_" + id, {})


func test_every_phase_names_known_fighters_and_techniques() -> void:
	for id in PHASES:
		var e := _e(id)
		assert_false(e.is_empty(), id)
		assert_true(bool(e.get("histoire", false)), id)
		assert_eq(e.ennemis.size(), 1, "%s : Essomba seul" % id)
		var foe: Dictionary = fighters.get(e.ennemis[0].id, {})
		assert_false(foe.is_empty(), id)
		assert_eq(String(foe.nom), "Essomba", id)
		assert_eq(String(foe.figure), "essomba", "%s : le modèle d'Essomba" % id)
		assert_false(bool(foe.ordinaire), id)
		for t in [foe.get("frapper", "")] + foe.get("techniques", []):
			assert_true(techniques.has(t), "%s : technique %s" % [id, t])


func test_the_whole_team_of_the_save_fights_with_both_twins() -> void:
	for id in PHASES:
		var e := _e(id)
		assert_true(bool(e.get("equipe_partie", false)), "%s : l'équipe de la partie" % id)
		assert_eq(e.obligatoires, ["kame", "sika"], id)
		assert_eq(String(e.equipe[0].id), "kame", "%s : équipe de la simulation" % id)
		assert_eq(String(e.equipe[1].id), "sika", id)


func test_levels_match_the_siege() -> void:
	for id in PHASES:
		assert_between(int(_e(id).niveau_equipe), 56, 57, id)


func test_first_two_phases_stop_on_his_knees() -> void:
	for pair in [["essomba_1", "essomba"], ["essomba_2", "essomba_blesse"]]:
		var e := _e(pair[0])
		assert_true(bool(e.ennemis[0].get("inabattable", false)), pair[0])
		assert_eq(String(e.script[0].a_terre), pair[1])
		assert_eq(String(e.script[0].fin), "victoire")
	# Après la lecture : il frappe moins bien et plus fort.
	assert_gt(float(fighters.essomba_blesse.stats.force), float(fighters.essomba.stats.force))
	assert_lt(float(fighters.essomba_blesse.stats.defense), float(fighters.essomba.stats.defense))


func test_last_phase_follows_the_ending() -> void:
	var crowned := _e("essomba_couronnement")
	assert_true(bool(crowned.ennemis[0].get("inabattable", false)), "il pose son arme, il ne meurt pas")
	assert_eq(String(crowned.script[0].fin), "victoire")
	var dearly := _e("essomba_prix_fort")
	assert_false(bool(dearly.ennemis[0].get("inabattable", false)), "prix fort : il meurt")
	assert_eq(String(dearly.script[0].tombe), "essomba_dernier")
	var exile := _e("essomba_exil")
	assert_true(bool(exile.get("entrainement", false)), "exil : perdu sans retour à la sauvegarde")
	assert_gt(float(fighters[exile.ennemis[0].id].get("plancher", 0.0)), 0.0, "exil : on ne l'abat pas")


func test_exile_cannot_be_won_and_the_others_can() -> void:
	var catalog := BattleCatalog.shared()
	assert_eq(BattleSim.win_rate(catalog, "ch14_essomba_exil", 6)["victoires"], 0.0)
	for id in ["essomba_couronnement", "essomba_prix_fort"]:
		assert_gt(BattleSim.win_rate(catalog, "ch14_" + id, 6)["victoires"], 0.5, id)


func test_the_two_halves_open_by_the_story() -> void:
	var t: Dictionary = techniques.les_deux_moities
	assert_eq(String(t.categorie), "liee")
	assert_eq(t.participants, ["kame", "sika"])
	assert_eq(String(t.conditions.impregnation), "souffle_du_roi")
	assert_eq(String(t.conditions.voie), "lien")
	assert_true(bool(t.get("une_fois_par_combat", false)), "un seul geste")
	assert_eq(String(t.deblocage), "liee.les_deux_moities")
	var unlocks := DataFile.load_dict("res://data/recit/deblocages.json")
	assert_eq(String(unlocks.systemes["liee.les_deux_moities"].drapeau), "deblocage.liee.les_deux_moities")


func test_exile_ends_lost_at_the_king_s_turn_even_for_a_team_still_standing() -> void:
	var b := Battle.create(BattleCatalog.shared(), "ch14_essomba_exil", 3)
	b.start()
	var events: Array[Dictionary] = []
	b.moments.on_turn(29, events)
	assert_false(b.moments.lost, "avant son tour, le combat continue")
	b.moments.on_turn(30, events)
	assert_true(b.moments.lost)
	b._check_end(events)
	assert_eq(b.outcome, "defaite", "le roi l'emporte : combat perdu, l'équipe encore debout")
	assert_true(bool(b.results().get("entrainement", false)), "perdu sans retour à la sauvegarde")
