class_name SiegeEnding
extends RefCounted
## Les trois fins du jeu (dossier des systèmes v0 ; dossier 11, sections 7.2 et 8) : une fonction
## pure de l'état de la partie, qui rend la fin et l'être cher. Elle s'écrit une seule fois dans
## les drapeaux ([method write_once]) à l'entrée de la brèche, pour qu'un rechargement ne la
## change pas. Données : `data/armee/fins.json`.
##   fin.issue              couronnement | prix_fort | exil
##   fin.force              la force de l'armée au moment du calcul
##   fin.etre_cher          celui qui tombe à la brèche (prix fort seulement, sinon vide)
##   fin.etre_cher_blesse   celui qui est blessé et se relève (les deux autres fins)

const PATH: String = "res://data/armee/fins.json"
const ISSUE: String = "fin.issue"

static var _data: Dictionary = {}


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(PATH)
	return _data


## Fin pour une force [param force] et [param brother_won] (au moins un frère neutre gagné).
static func issue_for(force: int, brother_won: bool) -> String:
	var crown: Dictionary = data().get("couronnement", {})
	if force >= int(crown.get("force_min", 18)) and (brother_won or not crown.get("frere_gagne", true)):
		return "couronnement"
	if force >= int((data().get("prix_fort", {}) as Dictionary).get("force_min", 10)):
		return "prix_fort"
	return "exil"


## La fin et l'être cher, sans rien écrire : {issue, force, frere_gagne, etre_cher}.
## [param members] : les identifiants des membres de l'équipe (compagnons recrutés).
static func compute(flags: Dictionary, members: Array) -> Dictionary:
	var force := ArmyForce.total(flags)
	var won := ArmyForce.brother_won(flags)
	return {"issue": issue_for(force, won), "force": force, "frere_gagne": won,
		"etre_cher": dear_one(flags, members)}


## Celui que le joueur a le moins protégé : la loyauté la plus basse parmi les compagnons
## recrutés et les frères ralliés (jumeaux exclus) ; à égalité, celui qui a rejoint le plus tôt.
## "" s'il n'y a personne.
static func dear_one(flags: Dictionary, members: Array) -> String:
	var rule: Dictionary = data().get("etre_cher", {})
	var excluded: Array = rule.get("exclus", [])
	var candidates: Array[String] = []
	for m: Variant in members:
		if not str(m) in excluded and not str(m) in candidates:
			candidates.append(str(m))
	for id: Variant in (ArmyForce.data().get("freres", {}) as Dictionary).get("ids", []):
		if ArmyForce.brother_state(flags, str(id)) == "rejoint" and not str(id) in candidates:
			candidates.append(str(id))
	var order: Array = rule.get("ordre", [])
	var best := ""
	var best_value := INF
	var best_rank := 0
	var alias: Dictionary = rule.get("alias", {})
	for c in candidates:
		var who := str(alias.get(c, c))
		var value := loyalty(flags, who)
		var rank := order.find(who)
		if rank == -1:
			rank = order.size() + candidates.find(c)
		if value < best_value or (is_equal_approx(value, best_value) and rank < best_rank):
			best = c
			best_value = value
			best_rank = rank
	return best


## Loyauté d'un compagnon ou d'un frère : son drapeau, sinon son départ (+30 pour un compagnon,
## celui de la province pour un proche décrit, −20 pour un frère neutre, le seuil pour un
## frère rallié sans drapeau).
static func loyalty(flags: Dictionary, id: String) -> float:
	var key := "allegeance.%s" % id
	var brothers: Dictionary = ArmyForce.data().get("freres", {})
	if id in brothers.get("ids", []):
		if flags.has(key):
			return float(flags[key])
		# Rallié au chapitre 13 (« ch13.<id>=rejoint ») sans loyauté écrite : le seuil du ralliement.
		if ArmyForce.brother_state(flags, id) == "rejoint":
			return float(brothers.get("seuil", 40))
		return float(brothers.get("depart", -20))
	if flags.has(key):
		return float(flags[key])
	for province in ProvinceAllegiance.ids():
		var p := ProvinceAllegiance.load_province(province)
		for close: Variant in p.data.get("proches", []):
			if str((close as Dictionary).get("id", "")) == id:
				return float((close as Dictionary).get("depart", 0))
	return float((data().get("etre_cher", {}) as Dictionary).get("depart_compagnon", 30))


## Écrit la fin dans [param flags] si elle ne l'est pas déjà ; rend les drapeaux posés ({} si la
## fin était déjà écrite : un rechargement ne la change jamais).
static func write_once(flags: Dictionary, members: Array) -> Dictionary:
	if flags.has(ISSUE):
		return {}
	var r := compute(flags, members)
	var dear := str(r.etre_cher)
	var changes := {ISSUE: r.issue, "fin.force": r.force,
		"fin.etre_cher": dear if r.issue == "prix_fort" else "",
		"fin.etre_cher_blesse": "" if r.issue == "prix_fort" else dear}
	flags.merge(changes, true)
	return changes


## Erreurs des données pour `check_data` et les tests.
static func problems() -> Array[String]:
	var out: Array[String] = []
	var issues: Array = data().get("issues", [])
	for i in ["couronnement", "prix_fort", "exil"]:
		if not i in issues:
			out.append("fins : issue %s absente" % i)
	if int((data().get("couronnement", {}) as Dictionary).get("force_min", 0)) <= int(
			(data().get("prix_fort", {}) as Dictionary).get("force_min", 0)):
		out.append("fins : le couronnement doit demander plus que le prix fort")
	return out
