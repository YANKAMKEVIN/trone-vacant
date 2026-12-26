extends GutTest
## Mise en scène des chapitres 1 et 2 : les défauts relevés en revue (dos tournés, Tidiane resté
## enfant, réplique dite de loin, visage sous le panneau, mauvais destinataire) ne reviennent pas.

## Au-delà de ce que le regard seul rattrape (`regard.tourne_max_deg`), le corps doit faire face.
const FACE_MAX_DEG: float = 40.0
## Acteur → [lieu, où se tient le héros à qui il parle].
const FACING: Dictionary = {
	"sekou_refuge": ["refuge_maitres", Vector2(1.8, 2.2)],
	"sekou_soir": ["ecole_monts", Vector2(0, 8)],
	"sekou_falaise": ["ecole_monts", Vector2(0, -11)],
	"sekou_ch2": ["cour_armes", Vector2(0, 7)],
	"ramata": ["cretes", Vector2(2.4, -22.4)],
	"tchami": ["passe_basse", Vector2(2.8, 20.2)],
	"ngando_arrivee": ["forge_sommet", Vector2(0, 28)],
	"sekou_depart": ["ecole_monts", Vector2(0, 8)],
	"ela_depart": ["ecole_monts", Vector2(0, 8)],
}


func _actor(place: String, id: String) -> Dictionary:
	for entry in StoryCatalog.actors(place):
		if str(entry.id) == id:
			return entry
	return {}


func _at(entry: Dictionary) -> Vector2:
	return Vector2(float(entry.position[0]), float(entry.position[1]))


func test_actors_face_the_hero_they_talk_to() -> void:
	for id: String in FACING:
		var actor := _actor(FACING[id][0], id)
		assert_false(actor.is_empty(), id)
		if actor.is_empty():
			continue
		var way: Vector2 = FACING[id][1] - _at(actor)
		var wanted := rad_to_deg(atan2(-way.x, -way.y))
		var off := absf(wrapf(float(actor.orientation_deg) - wanted, -180.0, 180.0))
		assert_lt(off, FACE_MAX_DEG, "%s tourne le dos (%.0f°)" % [id, off])


func test_lines_are_said_within_a_few_steps() -> void:
	var ngando := _actor("forge_sommet", "ngando_arrivee")
	assert_lt(_at(ngando).distance_to(Vector2(0, 28)), 3.5, "la masse se donne de la main à la main")
	assert_true(StoryScene.holds(str(ngando.si), {"ch2.etape": "forge"}))
	var forge := _actor("forge_sommet", "ngando_forge")
	for coal in 3:
		var flags := {"ch2.etape": "charbon", "ch2.charbon": coal}
		assert_ne(StoryScene.holds(str(ngando.si), flags), StoryScene.holds(str(forge.si), flags),
			"un seul Ngando avec %d sacs" % coal)


func test_tidiane_is_grown_in_chapter_two() -> void:
	assert_eq(str(_actor("ecole_monts", "tidiane_veille").get("corps", "")), "tidiane_adulte")
	assert_eq(str(_actor("cercle_rois", "tidiane_ch2").get("corps", "")), "tidiane_adulte")
	for trigger in StoryCatalog.triggers("ecole_monts"):
		if str(trigger.id).begins_with("tidiane_"):
			assert_eq(str(trigger.get("corps", "")), "tidiane_adulte", str(trigger.id))
