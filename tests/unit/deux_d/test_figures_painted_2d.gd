extends GutTest
## Aucun personnage joué ou parlant ne reste un bloc bleu (retour du 14/12 : « aucun défaut visuel »).
## La liste grandit à chaque planche peinte ; `TODO` garde ce qui reste à peindre.

const PAINTED: Array[String] = ["modou", "mariam", "akissi", "seydou", "nale", "sekou", "kame_adulte"]
const TODO: Array[String] = [
	"bakary", "berger", "marchand",
	"ramata", "sanglier",
]


func test_painted_characters_have_a_sheet() -> void:
	for who in PAINTED:
		assert_true(Figure2D.has_art(who), "%s : planche peinte" % who)
		assert_gt(Figure2D.height_m(who), 1.0, "%s : taille réelle" % who)


func test_remaining_blue_blocks_are_listed() -> void:
	# Ce test tombe quand une planche arrive sans que la liste soit mise à jour.
	for who in TODO:
		assert_false(Figure2D.has_art(who), "%s est peint : le passer dans PAINTED" % who)
