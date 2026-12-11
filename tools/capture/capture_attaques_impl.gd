extends RefCounted
## (Chargé par capture_attaques.gd une fois les autoloads en place.)
## Joue chaque technique avec [BattleDirector] sans résoudre le combat (événement fabriqué), au
## quart de la vitesse, et garde trois images : élan, impact, suite. Sortie :
## build/captures/attaques/<technique>_<n>.png.

## Vitrine : une technique par famille, puis les neuf liées.
const SHOWCASE: Array[String] = ["frapper_lance", "danse_des_lames", "fracas", "garde_lointaine",
	"foudre", "ciel_ouvert", "soin", "rempart", "voile", "lien", "vision", "braise_jetee",
	"seisme", "morsure", "fleche", "charge", "etreinte", "lance_d_orage", "braise_de_vie",
	"source_des_veilleuses", "brume_du_fleuve", "lame_fantome", "muraille_d_ekondo",
	"oeil_de_l_orage", "fauve_de_braise", "pas_du_buffle"]
## Instants des images, en secondes à la vitesse ×1 : l'élan, puis après l'impact.
const WINDUP: float = 0.45
const AFTER_IMPACT: Array[float] = [0.06, 0.3]
const SLOW: float = 0.25

var tree: SceneTree
var root: Window


func run(tree_: SceneTree) -> void:
	tree = tree_
	root = tree.root
	var tier := "haut"
	var only: Array[String] = []
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--graphismes="):
			tier = arg.get_slice("=", 1)
		elif arg.begins_with("--techniques="):
			for id in arg.get_slice("=", 1).split(","):
				only.append(id)
	root.get_node("Graphics").apply(tier)
	DirAccess.make_dir_recursive_absolute("res://build/captures/attaques")
	var scene := BattleScene.create("essai_gardes", 3, "avantage")
	root.add_child(scene)
	while scene.battle.current == null or not scene.battle.current.is_ally() \
			or not scene.hud.actions.visible:
		await tree.process_frame
	scene.hud.hide_actions()
	var director := scene.director
	director.speed = SLOW
	director.cam.speed = SLOW
	director.fx.speed = SLOW
	scene.stage.speed = SLOW
	var allies: Array[String] = []
	var enemies: Array[String] = []
	for c in scene.battle.fighters:
		if c.active:
			(allies if c.is_ally() else enemies).append(c.uid)
	for id in (only if not only.is_empty() else SHOWCASE):
		var tech := scene.battle.catalog.technique(id)
		var enemy_move := String(tech.get("categorie", "")) == "ennemi"
		var actor := enemies[0] if enemy_move else (allies[1] if String(tech.get("categorie", "")) == "voie" else allies[0])
		var foes := allies if enemy_move else enemies
		var friends := enemies if enemy_move else allies
		var cible := String(tech.get("cible", "ennemi"))
		var targets: Array = [foes[0]]
		if cible in ["ennemis", "ennemis_rebond", "ennemis_arriere"]:
			targets = foes.duplicate()
		elif cible in ["deux_ennemis", "ennemi_adjacent"]:
			targets = foes.slice(0, 2)
		elif cible in ["allies"]:
			targets = friends.duplicate()
		elif cible in ["allie", "allie_tombe"]:
			targets = [friends[0]]
		elif cible == "soi":
			targets = [actor]
		var event := {"type": "action", "uid": actor, "technique": id, "nom": tech.get("nom", id),
			"categorie": tech.get("categorie", ""), "cibles": targets}
		var group: Array[Dictionary] = [{"type": "liee", "uid": allies[1]}]
		if not enemy_move:
			scene._approach(scene.battle.find(actor))
			await tree.create_timer(0.6, true, false, true).timeout
		var t0 := Time.get_ticks_msec()
		var impact := [INF]
		var on_impact := func() -> void: impact[0] = _elapsed(t0)
		director.play(event, group, on_impact)
		while _elapsed(t0) < WINDUP:
			await tree.process_frame
		_save("%s_1" % id)
		for n in AFTER_IMPACT.size():
			while _elapsed(t0) < impact[0] + AFTER_IMPACT[n]:
				await tree.process_frame
			_save("%s_%d" % [id, n + 2])
		while _elapsed(t0) < impact[0] + 1.2:
			await tree.process_frame
	tree.quit()


## Temps écoulé depuis [param t0], ramené à la vitesse ×1.
func _elapsed(t0: int) -> float:
	return (Time.get_ticks_msec() - t0) / 1000.0 * SLOW


func _save(name: String) -> void:
	root.get_viewport().get_texture().get_image().save_png("res://build/captures/attaques/%s.png" % name)
	print("Capture : build/captures/attaques/%s.png" % name)
