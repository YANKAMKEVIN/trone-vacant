class_name ResumeRecap
extends RefCounted
## Récapitulatif « où en suis-je » montré à la reprise d'une partie (`data/ui/reprise.json`) :
## chapitre, lieu, objectif en cours, temps de jeu. Logique pure : les valeurs viennent de la
## partie et du modèle du menu du royaume, l'écran ([RecapCard]) ne fait que les montrer.

const PATH: String = "res://data/ui/reprise.json"

static var _data: Dictionary = {}

var title: String = ""
## Lignes {« cle »: libellé, « valeur »: texte}, dans l'ordre d'affichage.
var lines: Array[Dictionary] = []


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(PATH)
	return _data


## Vrai si la partie a assez duré pour avoir quelque chose à rappeler.
static func worth_showing(state: GameState) -> bool:
	return state.play_time >= float(data().get("minimum_s", 60.0))


static func build(state: GameState, place_name: String) -> ResumeRecap:
	var texts := data()
	var menu := KingdomMenuModel.build(state, place_name, {})
	var chapter := Chapters.current(state.flags)
	var chapter_text := str(chapter.get("nom", ""))
	var chapter_title := str(chapter.get("titre", ""))
	if not chapter_text.is_empty() and not chapter_title.is_empty():
		chapter_text = "%s · %s" % [chapter_text, chapter_title]
	var r := ResumeRecap.new()
	r.title = str(texts.get("titre", ""))
	r._add("chapitre", chapter_text)
	r._add("lieu", place_name)
	r._add("objectif", menu.objective)
	r._add("duree", KingdomMenuModel.play_time_text(state.play_time))
	return r


func _add(key: String, value: String) -> void:
	if not value.strip_edges().is_empty():
		lines.append({"cle": str(data().get(key, key)), "valeur": value})
