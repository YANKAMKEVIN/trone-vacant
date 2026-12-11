extends GutTest
## La montée de niveau réelle (dossier des systèmes, Progression) : chaque chapitre joué dans
## l'ordre de son bot, sans rien d'autre que l'expérience des combats gagnés (rattrapage compris),
## arrive à chaque combat au plus un niveau sous celui de sa rencontre (niveau_equipe, celui de la
## simulation), et finit au niveau visé du chapitre, ou un au-dessus. Chapitre 5 : Kamé de 12 à
## 20 ; chapitre 8 : Sika de 21 à 29 (dossier 08, 6.5). Les quêtes facultatives peuvent faire
## passer au-dessus : c'est leur récompense.

const PATHS := {
	"ch5 justice": [5, 12, ["ch5_hyenes_col", "ch5_hyenes_piste", "ch5_tour_de_guet", "ch5_camp",
		"ch5_falaises", "ch5_abords", "ch5_caves", "ch5_tour", "ch5_massamba"]],
	"ch5 pardon": [5, 12, ["ch5_hyenes_col", "ch5_hyenes_piste", "ch5_tour_de_guet", "ch5_camp",
		"ch5_la_borgne", "ch5_falaises", "ch5_tour", "ch5_massamba"]],
	"ch8 bois sacré": [8, 21, ["ch8_singes", "ch8_fourmis", "ch8_yande", "ch8_couvert_traqueurs",
		"ch8_serpents", "ch8_couleuvre", "ch8_ravin_poste", "ch8_montee_torches", "ch8_montee_archers",
		"ch8_zoa_bois", "ch8_bakary"]],
	"ch8 paix des armes": [8, 21, ["ch8_singes", "ch8_fourmis", "ch8_yande", "ch8_couvert_traqueurs",
		"ch8_serpents", "ch8_couleuvre", "ch8_betes_nuit", "ch8_ravin_poste", "ch8_barrage",
		"ch8_montee_archers", "ch8_montee_torches", "ch8_zoa_clairiere_leurre", "ch8_bakary"]],
	"ch10 hospitalité": [10, 29, ["ch10_beliers", "ch10_aigles_sentier", "ch10_bergeries_1",
		"ch10_bergeries_2", "ch10_falaises", "ch10_grand_lycaon", "ch10_aigle_epreuve", "ch10_cretes_1",
		"ch10_cretes_2", "ch10_fort_cour", "ch10_ngambi"]],
	"ch10 renvoi": [10, 29, ["ch10_beliers", "ch10_aigles_sentier", "ch10_bergeries_1",
		"ch10_bergeries_2", "ch10_falaises", "ch10_grand_lycaon", "ch10_aigle_epreuve", "ch10_cretes_1",
		"ch10_cretes_2", "ch10_falaise_1", "ch10_falaise_2", "ch10_ngambi"]],
}


func test_each_chapter_levels_up_with_its_battles() -> void:
	var rules := Progression.shared()
	var catalog := BattleCatalog.shared()
	for name: String in PATHS:
		var chapter: int = PATHS[name][0]
		var xp := rules.xp_for(int(PATHS[name][1]))
		for id: String in PATHS[name][2]:
			var planned := int(catalog.encounters[id].get("niveau_equipe", 0))
			assert_true(rules.level_of(xp) >= planned - 1,
				"%s, %s : niveau %d, combat réglé au niveau %d" % [name, id, rules.level_of(xp), planned])
			var battle := Battle.create(catalog, id, 1)
			battle.outcome = "victoire"
			xp += rules.gain(xp, battle.experience(), chapter)
		assert_between(rules.level_of(xp), rules.target(chapter), rules.target(chapter) + 1, name)


## Le combat contre Bakary ne donne rien : il ne se gagne pas (dossier 08, 6.4).
func test_bakary_gives_no_experience() -> void:
	var battle := Battle.create(BattleCatalog.shared(), "ch8_bakary", 1)
	battle.outcome = "victoire"
	assert_eq(battle.experience(), 0)
