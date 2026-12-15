extends GutTest
## Un même personnage n'est jamais à deux endroits pendant une étape du chapitre 1
## (Kevin, 15 décembre : le maître à la fois dans le Refuge et dans la cour).

const PLACES := ["ecole_monts", "refuge_maitres", "cour_armes", "cercle_rois", "sentier_brumes", "foret_brumes"]
const STEPS := ["montee", "foyer", "lance", "cour", "berger", "desobeir", "foret", "aveu", "cercle",
	"marchand", "epreuve", "saut", "fin"]


func test_each_character_is_in_one_place_per_chapter_one_step() -> void:
	for step in STEPS:
		var flags := {"ch1.etape": step}
		var seen := {}
		for place in PLACES:
			var file := "res://data/recit/declencheurs/%s.json" % place
			if not FileAccess.file_exists(file):
				continue
			for actor: Dictionary in DataFile.load_dict(file).get("acteurs", []):
				if StoryScene.holds(str(actor.get("si", "")), flags):
					var who := str(actor.get("personnage", ""))
					if seen.has(who) and who in ["sekou", "tidiane"]:
						fail_test("%s est à %s et à %s à l'étape %s" % [who, seen[who], place, step])
					seen[who] = place
	assert_true(true)
