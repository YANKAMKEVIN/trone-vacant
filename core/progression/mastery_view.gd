class_name MasteryView
extends RefCounted
## Ce que montre l'écran de la Maîtrise d'un compagnon, sans écran : ses branches ouvertes et
## l'état de chaque cran, le texte d'un cran, le compte des points ([Mastery]). Textes de
## `data/ui/equipe.json` ([TeamModel]).

const TAKEN := "pris"
const NEXT := "prochain"
const LOCKED := "verrouille"

var mastery: Mastery


func _init(mastery_: Mastery = null) -> void:
	mastery = mastery_ if mastery_ != null else Mastery.shared()


## Branches ouvertes de [param fighter] : [{id, nom, icone, crans: [{id, nom, cout, etat}]}] ;
## « etat » : pris, prochain (le premier non pris : il se prend s'il y a les points) ou
## verrouille.
func rows(party: PartyState, fighter: String, flags: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var taken := party.mastery(fighter)
	for branch in mastery.open_branches(fighter, flags):
		var b: Dictionary = mastery.branches[branch]
		var crans: Array[Dictionary] = []
		var next_found := false
		for c: Dictionary in mastery.crans(branch):
			var id := str(c.get("id", ""))
			var state := TAKEN
			if not taken.has(id):
				state = LOCKED if next_found else NEXT
				next_found = true
			crans.append({"id": id, "nom": str(c.get("nom", id)), "cout": mastery.cost(id),
				"etat": state})
		out.append({"id": branch, "nom": str(b.get("nom", branch)),
			"icone": str(b.get("icone", "combat")), "crans": crans})
	return out


## Nombre de branches de [param fighter] que l'histoire n'a pas encore ouvertes.
func closed_count(fighter: String, flags: Dictionary) -> int:
	var all := 0
	for id: String in mastery.branches:
		if str((mastery.branches[id] as Dictionary).get("combattant", "")) == fighter:
			all += 1
	return all - mastery.open_branches(fighter, flags).size()


## Ligne des points libres (« 3 points libres »).
func points_line(party: PartyState, fighter: String) -> String:
	var n := mastery.free_points(party, fighter)
	if n <= 1:
		return TeamModel.text("maitrise_libre_%d" % n)
	return TeamModel.text("maitrise_libres", {"n": n})


## Ce que fait le cran [param id], en une phrase.
func describe(id: String) -> String:
	var e: Dictionary = mastery.cran(id).get("effet", {})
	var catalog := BattleCatalog.shared()
	match str(e.get("type", "")):
		"technique":
			var t := catalog.technique(str(e.get("technique", "")))
			return TeamModel.text("effet_technique", {"nom": t.get("nom", ""),
				"texte": t.get("description", "")})
		"arme":
			return TeamModel.text("effet_arme", {"pct": _pct(e.get("puissance", 0.0)),
				"arme": TeamModel.weapon_name(str(e.get("arme", ""))).to_lower()})
		"stat":
			var stats: Dictionary = (TeamModel.ui().get("textes", {}) as Dictionary).get("stats", {})
			var s := str(e.get("stat", ""))
			var label := I18n.t("PV") if s == "pv" else str(stats.get(s, s)).to_lower()
			return TeamModel.text("effet_stat", {"pct": _pct(e.get("part", 0.0)), "stat": label})
		"impregnation":
			var imp: Dictionary = catalog.imprints.get(str(e.get("impregnation", "")), {})
			var imp_name := str(imp.get("nom", ""))
			if float(e.get("degats", 0.0)) > 0.0:
				return TeamModel.text("effet_degats", {"imp": imp_name,
					"pct": _pct(e.get("degats", 0.0))})
			var effect := str(catalog.effect(str(imp.get("effet", ""))).get("nom", "")).to_lower()
			return TeamModel.text("effet_chance", {"imp": imp_name,
				"pct": _pct(e.get("chance", 0.0)), "effet": effect})
	return ""


## Message d'un toucher sur le cran [param id] : lecture, confirmation ou refus ; [param again]
## = second toucher sur le même cran.
func touch_message(party: PartyState, fighter: String, id: String, flags: Dictionary,
		again: bool) -> String:
	var text := describe(id)
	match mastery.refusal(party, fighter, id, flags):
		"pris":
			return TeamModel.text("maitrise_deja", {"texte": text})
		"ordre":
			return TeamModel.text("maitrise_ordre", {"texte": text})
		"points":
			return TeamModel.text("maitrise_points", {"texte": text, "n": mastery.cost(id)})
		"":
			if again:
				return TeamModel.text("maitrise_appris", {"nom": mastery.cran(id).get("nom", id)})
			return TeamModel.text("maitrise_confirmer", {"texte": text, "n": mastery.cost(id)})
	return text


static func _pct(part: Variant) -> int:
	return roundi(float(part) * 100.0)
