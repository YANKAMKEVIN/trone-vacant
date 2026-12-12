class_name PracticeCoach
extends RefCounted
## Progression d'une séance, en mémoire seulement : aucune récompense ni sauvegarde.

var current: String = ""
var completed: Dictionary = {}
var attempts: int = 0
var successes: int = 0
var streak: int = 0
var diagnostic: String = ""


func start(id: String) -> void:
	current = id
	attempts = 0
	successes = 0
	streak = 0
	diagnostic = ""


func observe(judged: Dictionary) -> void:
	var result := String(judged.resultat)
	var expected := current if current in ["attaque", "parade", "esquive", "saut"] else ""
	var valid := String(judged.diagnostic) == "reussi"
	var kind := String(judged.toucher)
	if not expected.is_empty():
		valid = valid and kind == expected
	attempts += 1
	successes += 1 if valid else 0
	streak = streak + 1 if valid else 0
	diagnostic = String(judged.diagnostic)
	if diagnostic == "reussi" and not valid:
		diagnostic = "exercice"
	if not expected.is_empty() and streak >= int(ReactionFeedback.data().serie):
		completed[current] = true


func finish(results: Dictionary) -> void:
	if not current in ["attaque", "parade", "esquive", "saut"] \
			and results.get("resultat", "") == "victoire":
		completed[current] = true


func next_id() -> String:
	var ids: Array = PracticeCatalog.data().scenarios.keys()
	var at := ids.find(current)
	return String(ids[at + 1]) if at >= 0 and at + 1 < ids.size() else ""


func report() -> String:
	var text := ReactionFeedback.text("score").replace("{succes}", str(successes)) \
		.replace("{total}", str(attempts)).replace("{serie}", str(mini(streak, int(ReactionFeedback.data().serie)))) \
		.replace("{objectif}", str(int(ReactionFeedback.data().serie)))
	if completed.has(current):
		return text + " · " + ReactionFeedback.text("acquis")
	if diagnostic.is_empty():
		return text
	return text + " · " + ReactionFeedback.text(diagnostic + "_aide")
