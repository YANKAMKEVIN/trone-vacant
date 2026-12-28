class_name StoryMoments
extends RefCounted
## Moments du récit où un lieu est le plus peuplé, pour mesurer son coût (`tools/perf/mesure_lieux.gd`).
## Chaque personnage posé a une condition (« si », [method StoryScene.holds]). Un moment part d'une condition remplie, puis
## ajoute toutes les autres qui ne la contredisent pas : une borne haute, parfois plus peuplée que le jeu réel.
## Logique pure : drapeaux et textes seulement.


## Affectations de drapeaux qui remplissent [param condition], une par branche « | » :
## {clé: valeur}, où null veut dire « absent » et [">=", n] « au moins n ».
static func branches(condition: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for branch in condition.split("|"):
		var atoms := {}
		var valid := true
		for part in branch.split("&", false):
			var atom := part.strip_edges()
			if atom.is_empty():
				continue
			var denied := atom.begins_with("!")
			atom = atom.trim_prefix("!").strip_edges()
			var key := atom
			var wanted: Variant = true
			if atom.contains(">="):
				key = atom.get_slice(">=", 0).strip_edges()
				wanted = [">=", atom.get_slice(">=", 1).to_float()]
			elif atom.contains("="):
				key = atom.get_slice("=", 0).strip_edges()
				wanted = atom.substr(atom.find("=") + 1).strip_edges()
			if denied:
				# « pas moins que n » se remplit en restant sous n ; le reste, en retirant le drapeau.
				if wanted is Array:
					if atoms.get(key) is Array:
						continue  # « x>=3 & !x>=10 » : x = 3 convient
				elif atoms.has(key):
					valid = valid and atoms[key] is String and str(atoms[key]) != str(wanted)
					continue
				wanted = null
			elif atoms.has(key) and atoms[key] != null and str(atoms[key]) != str(wanted) and not wanted is bool:
				valid = false
			atoms[key] = wanted
		if valid:
			out.append(atoms)
	return out


## Drapeaux de [param flags] après l'affectation [param atoms].
static func assign(flags: Dictionary, atoms: Dictionary) -> Dictionary:
	var out := flags.duplicate()
	for key: String in atoms:
		var wanted: Variant = atoms[key]
		if wanted == null:
			out.erase(key)
		elif wanted is Array:
			out[key] = maxf(float(wanted[1]), float(out.get(key, 0.0)) if out.get(key) is float else 0.0)
		elif wanted is String or not out.get(key, false):
			out[key] = wanted
	return out


## Numéro de chapitre d'une clé (`ch5.etape`, `recit.ch5_03_feu`, `prologue.fini` → 0), -1 sans chapitre.
static func chapter_of(key: String) -> int:
	var found := RegEx.create_from_string("(?:^|[._])ch(\\d+)[._]").search(key)
	if found != null:
		return found.get_string(1).to_int()
	return 0 if key.contains("prologue") else -1


## Étapes d'un chapitre, dans l'ordre des scènes qui les ouvrent. [param scenes] : {identifiant de scène: étapes de la scène}.
## Rend [{"scene", "rang", "flags": {chN.etape, chN.pas}}] ; le prologue (chapitre 0) n'a pas d'étape : ses scènes en tiennent lieu.
static func steps_of(scenes: Dictionary, chapter: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var ids: Array = scenes.keys()
	ids.sort()
	for id: String in ids:
		if chapter == 0 and id.begins_with("prologue_") and id.count("_") == 1:
			out.append({"scene": id, "rang": _rank(id), "flags": {}})
			continue
		var opened: Array[Dictionary] = []
		_opened(scenes[id], "ch%d." % chapter, opened)
		for flags in opened:
			if not out.any(func(s: Dictionary) -> bool: return s.flags == flags):
				out.append({"scene": id, "rang": _rank(id) if chapter_of(id + ".") == chapter else -1, "flags": flags})
	return out


static func _opened(step: Variant, prefix: String, out: Array[Dictionary]) -> void:
	if step is Array:
		for value: Variant in step:
			_opened(value, prefix, out)
	elif step is Dictionary:
		if step.has(prefix + "etape"):
			var flags := {}
			for key: String in [prefix + "etape", prefix + "pas"]:
				if step.has(key):
					flags[key] = step[key]
			out.append(flags)
		for value: Variant in step.values():
			_opened(value, prefix, out)


## Rang d'une scène dans son chapitre : `ch5_03_feu` → 3.
static func _rank(id: String) -> int:
	var part := id.get_slice("_", 1)
	return part.to_int() if part.is_valid_int() else -1


## Moments de [param conditions] (les plus lourdes d'abord) au chapitre [param chapter], depuis les drapeaux [param base] :
## [{"depuis": étape et condition de départ, "flags": drapeaux}]. Chaque étape de [param steps] ([method steps_of]) fixe
## l'étape, le pas et les scènes déjà jouées ou à venir ; l'arrivée sans rien changer est toujours là.
static func of(conditions: Array[String], base: Dictionary, chapter: int, steps: Array[Dictionary] = []) -> Array[Dictionary]:
	var out: Array[Dictionary] = [{"depuis": "arrivée", "flags": base.duplicate()}]
	if steps.is_empty():
		_combine(out, conditions, base, chapter, {}, "")
	for step in steps:
		var fixed: Dictionary = step.flags.duplicate()
		for other in steps:
			if other.rang >= 0 and step.rang >= 0 and (other.rang != step.rang or chapter == 0):
				fixed["recit." + str(other.scene)] = true if other.rang < step.rang or (chapter == 0 and other.rang == step.rang) else null
		var flags := assign(base, fixed)
		var name_ := str(step.flags.get("ch%d.etape" % chapter, "après " + str(step.scene)))
		out.append({"depuis": name_, "flags": flags})
		_combine(out, conditions, flags, chapter, fixed, name_ + " ; ")
	return out


static func _combine(out: Array[Dictionary], conditions: Array[String], base: Dictionary, chapter: int,
		pinned: Dictionary, label: String) -> void:
	for seed_condition in conditions:
		for branch in branches(seed_condition):
			var flags := _try(base, branch, chapter, pinned)
			if flags.is_empty() or not StoryScene.holds(seed_condition, flags):
				continue
			var fixed := pinned.duplicate()
			fixed.merge(branch)
			var held: Array[String] = [seed_condition]
			for other in conditions:
				if other in held:
					continue
				if StoryScene.holds(other, flags):
					held.append(other)
					continue
				for option in branches(other):
					var next := _try(flags, option, chapter, fixed)
					if next.is_empty() or not StoryScene.holds(other, next) \
							or not held.all(func(c: String) -> bool: return StoryScene.holds(c, next)):
						continue
					flags = next
					fixed.merge(option)
					held.append(other)
					break
			out.append({"depuis": label + seed_condition, "flags": flags})


## [param flags] après [param atoms], ou {} si l'affectation touche un autre chapitre, l'éclairage déjà posé ou un drapeau fixé.
static func _try(flags: Dictionary, atoms: Dictionary, chapter: int, fixed: Dictionary) -> Dictionary:
	for key: String in atoms:
		var next := assign(flags, {key: atoms[key]})
		if next == flags:
			continue
		if fixed.has(key):
			return {}
		var owner := chapter_of(key)
		if key == "eclairage" or (owner >= 0 and owner != chapter):
			return {}
	return assign(flags, atoms)
