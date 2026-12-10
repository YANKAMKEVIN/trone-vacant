class_name Crafting
extends RefCounted
## Fabrication au foyer : une recette prend des objets du sac et en donne d'autres (baume,
## remède, torche de résine). Logique pure sur [PartyState] ; rien ne change si elle échoue.

var catalog: CraftCatalog


func _init(catalog_: CraftCatalog = null) -> void:
	catalog = catalog_ if catalog_ != null else CraftCatalog.shared()


## Recettes dans l'ordre des données.
func recipe_ids() -> Array[String]:
	var ids: Array[String] = []
	ids.assign(catalog.recipes.keys())
	return ids


## Ce qui manque pour [param recipe] : objet → nombre manquant ({} = rien).
func missing(party: PartyState, recipe: String) -> Dictionary:
	var out := {}
	var needs: Dictionary = (catalog.recipes.get(recipe, {}) as Dictionary).get("demande", {})
	for item: String in needs:
		var lack := int(needs[item]) - party.count(item)
		if lack > 0:
			out[item] = lack
	return out


## Raison du refus ("" = possible) : recette inconnue, objets qui manquent, sac plein.
func reason(party: PartyState, recipe: String) -> String:
	if not catalog.recipes.has(recipe):
		return "inconnue"
	if not missing(party, recipe).is_empty():
		return "manque"
	var gives: Dictionary = catalog.recipes[recipe].donne
	for item: String in gives:
		if party.count(item) + int(gives[item]) > PartyState.bag_max():
			return "sac_plein"
	return ""


## Fabrique [param recipe] une fois ; vrai si c'est fait.
func make(party: PartyState, recipe: String) -> bool:
	if not reason(party, recipe).is_empty():
		return false
	var r: Dictionary = catalog.recipes[recipe]
	for item: String in r.demande:
		party.remove_item(item, int(r.demande[item]))
	for item: String in r.donne:
		party.add_item(item, int(r.donne[item]))
	return true
