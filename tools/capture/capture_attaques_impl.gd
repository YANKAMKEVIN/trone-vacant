extends RefCounted
## (Chargé par capture_attaques.gd une fois les autoloads en place.)
## Joue chaque technique avec [BattleDirector] sans résoudre le combat (événement fabriqué) et
## garde trois images (élan, coup, suite) placées autour de l'impact, mesuré par un premier
## passage sans dessin. Sortie : build/captures/attaques/<technique>_<n>.png,
## plus `attaques.json` (ordre, nom, lanceur, arme) pour la planche (tools/capture/planche_attaques.py).
## Le temps est celui du jeu (somme des pas d'image) : avec `--fixed-fps 60`, les images tombent
## au même instant quelle que soit la vitesse du rendu (lavapipe compris).

## Vitrine : une technique par famille, puis les neuf liées.
const SHOWCASE: Array[String] = ["frapper_lance", "danse_des_lames", "fracas", "garde_lointaine",
	"foudre", "ciel_ouvert", "soin", "rempart", "voile", "lien", "vision", "braise_jetee",
	"seisme", "morsure", "fleche", "charge", "etreinte", "lance_d_orage", "braise_de_vie",
	"source_des_veilleuses", "brume_du_fleuve", "lame_fantome", "muraille_d_ekondo",
	"oeil_de_l_orage", "fauve_de_braise", "pas_du_buffle"]
## Instants des images par rapport à l'impact (s de jeu) : l'élan, le coup (les effets peints
## éclosent juste après l'impact), la suite. Et l'attente la plus longue d'un impact.
const SHOTS: Array[float] = [-0.2, 0.12, 0.35]
const MAX_WAIT: float = 6.0
## Images dessinées avant chaque capture (s), le temps que l'image se pose.
const RENDER_AHEAD: float = 0.02
const OUT: String = "res://build/captures/attaques"

var tree: SceneTree
var root: Window
var _clock: float = 0.0


func run(tree_: SceneTree) -> void:
	tree = tree_
	root = tree.root
	var tier := "haut"
	var only: Array[String] = []
	var twins := false
	var hud := true
	var on_site := false
	var speed := 1.0
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--graphismes="):
			tier = arg.get_slice("=", 1)
		elif arg.begins_with("--techniques="):
			for id in arg.get_slice("=", 1).split(","):
				only.append(id)
		elif arg.begins_with("--vitesse="):
			speed = maxf(0.1, arg.get_slice("=", 1).to_float())
		elif arg == "--jumeaux":
			twins = true
		elif arg == "--adultes":
			# Après le saut de sept ans des deux jumeaux ([CharacterAge]).
			HeroNames.flags = {"chapitre1.fini": true, "chapitre3.fini": true}
		elif arg == "--sans-hud":
			hud = false
		elif arg == "--sur-place":
			on_site = true
	root.get_node("Graphics").apply(tier)
	DirAccess.make_dir_recursive_absolute(OUT)
	tree.process_frame.connect(func() -> void: _clock += root.get_process_delta_time())
	var scene := await _on_site() if on_site else _arena()
	scene.stage.speed = speed
	while scene.battle.current == null or not scene.battle.current.is_ally() \
			or not scene.hud.actions.visible:
		await _frame(INF)
	scene.hud.hide_actions()
	scene.hud.visible = hud
	var director := scene.director
	var allies: Array[String] = []
	var enemies: Array[String] = []
	for c in scene.battle.fighters:
		if c.active:
			(allies if c.is_ally() else enemies).append(c.uid)
	var ids: Array[String] = only
	if ids.is_empty():
		ids = twin_moves(scene.battle.catalog) if twins else SHOWCASE
	var manifest: Array = []
	for id in ids:
		var tech := scene.battle.catalog.technique(id)
		if tech.is_empty():
			push_warning("Technique inconnue : %s" % id)
			continue
		var cat := String(tech.get("categorie", ""))
		var enemy_move := cat == "ennemi"
		var actor := enemies[0] if enemy_move else (allies[1] if _is_alma(id, cat) else allies[0])
		var striker := scene.battle.find(actor)
		var weapon := String(tech.get("arme", ""))
		if not enemy_move and weapon in striker.weapons:
			striker.weapon = weapon
		var event := {"type": "action", "uid": actor, "technique": id, "nom": tech.get("nom", id),
			"categorie": cat, "cibles": _targets(tech, actor, allies, enemies, enemy_move)}
		var group: Array[Dictionary] = [{"type": "liee", "uid": allies[1]}]
		# Premier passage sans dessiner : l'instant de l'impact. Second passage : les images.
		var impact := INF
		for pass_ in 2:
			if not enemy_move:
				scene._approach(striker)
				await _until(_clock + 0.6)
			var t0 := _clock
			var hit := [INF]
			director.play(event, group, func() -> void: hit[0] = _clock - t0)
			if pass_ == 1:
				for n in SHOTS.size():
					var at := maxf((impact if impact < MAX_WAIT else 0.8) + SHOTS[n], 0.1)
					await _until(t0 + at)
					await _save("%s_%d" % [id, n + 1])
			while hit[0] == INF and _clock - t0 < MAX_WAIT:
				await _frame(INF)
			impact = hit[0]
			await _until(t0 + minf(impact, MAX_WAIT) + 1.2)
		manifest.append({"impact": impact, "vitesse": speed, "id": id, "nom": String(tech.get("nom", id)), "categorie": cat,
			"lanceur": striker.base_id, "arme": striker.weapon if cat in ["frapper", "technique"] else "",
			"element": String(tech.get("element", ""))})
	RenderingServer.render_loop_enabled = true
	var f := FileAccess.open(OUT + "/attaques.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(manifest, "\t"))
	f.close()
	tree.quit()


func _arena() -> BattleScene:
	var scene := BattleScene.create("essai_gardes", 3, "avantage")
	root.add_child(scene)
	return scene


## Le combat sur place dans la salle du trône (`--depart=salle_du_trone_combat`), comme en jeu.
func _on_site() -> BattleScene:
	var state := GameState.from_dict(DataFile.load_dict("res://data/debug_start/salle_du_trone_combat.json"))
	state.flags.merge(HeroNames.flags, true)
	HeroNames.flags = state.flags
	state.position = Vector3(0, 0, 9.0)
	var place := Place.create(state)
	root.add_child(place)
	root.get_node("Graphics").apply_to_scene(place)
	for i in 240:  # le titre du lieu s'efface
		await _frame(INF)
	var field: EncounterField = place.get_node("Rencontres")
	if not field.busy:
		field.engage(field.guards[0], "avantage")
	while field.battle_scene == null:
		await _frame(INF)
	return field.battle_scene


## Toutes les attaques de Kamé et d'Alma (Sika) : frappes de chaque arme, techniques de départ et
## de maîtrise, voies, puis les attaques liées des jumeaux.
static func twin_moves(catalog: BattleCatalog) -> Array[String]:
	var out: Array[String] = []
	var kame: Dictionary = catalog.fighters.get("kame", {})
	for weapon: String in kame.get("armes", []):
		out.append("frapper_" + weapon)
	var learned: Dictionary = {"kame": [], "sika": []}
	for hero: String in learned:
		learned[hero].append_array(catalog.fighters.get(hero, {}).get("techniques", []))
	for branch: Dictionary in (DataFile.load_dict("res://data/progression/maitrise.json") \
			.get("branches", {}) as Dictionary).values():
		var hero := String(branch.get("combattant", ""))
		if learned.has(hero):
			for step: Dictionary in branch.get("crans", []):
				var effect: Dictionary = step.get("effet", {})
				if String(effect.get("type", "")) == "technique":
					learned[hero].append(String(effect["technique"]))
	# Kamé : groupé par arme, dans l'ordre de ses armes.
	for weapon: String in kame.get("armes", []):
		for id: String in learned["kame"]:
			if String(catalog.technique(id).get("arme", "")) == weapon and id not in out:
				out.append(id)
	out.append("frapper_baton")
	for id: String in learned["sika"]:
		if id not in out:
			out.append(id)
	for id: String in catalog.techniques:
		var tech: Dictionary = catalog.techniques[id]
		if String(tech.get("categorie", "")) == "liee" and "kame" in tech.get("participants", []):
			out.append(id)
	return out


static func _is_alma(id: String, cat: String) -> bool:
	return cat == "voie" or id == "frapper_baton"


static func _targets(tech: Dictionary, actor: String, allies: Array[String], enemies: Array[String],
		enemy_move: bool) -> Array:
	var foes := allies if enemy_move else enemies
	var friends := enemies if enemy_move else allies
	var cible := String(tech.get("cible", "ennemi"))
	if cible in ["ennemis", "ennemis_rebond", "ennemis_arriere"]:
		return foes.duplicate()
	if cible in ["deux_ennemis", "ennemi_adjacent"]:
		return foes.slice(0, 2)
	if cible == "allies":
		return friends.duplicate()
	if cible in ["allie", "allie_tombe"]:
		return [friends[0]]
	if cible == "soi":
		return [actor]
	return [foes[0]]


## Attend l'instant [param t] (temps de jeu). Le rendu ne tourne que pour les dernières images
## avant [param t] : le reste du temps, le jeu avance sans dessiner (lavapipe est lent).
func _until(t: float) -> void:
	while _clock < t:
		await _frame(t)


func _frame(t: float) -> void:
	RenderingServer.render_loop_enabled = _clock >= t - RENDER_AHEAD
	await tree.process_frame


func _save(name: String) -> void:
	RenderingServer.render_loop_enabled = true
	await RenderingServer.frame_post_draw
	root.get_viewport().get_texture().get_image().save_png("%s/%s.png" % [OUT, name])
	print("Capture (%d s) : build/captures/attaques/%s.png" % [Time.get_ticks_msec() / 1000, name])
