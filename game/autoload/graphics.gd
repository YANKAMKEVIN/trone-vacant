extends Node
## Niveau de graphismes en cours et son application au rendu. Autoload `Graphics`.
## Le niveau est choisi au premier lancement selon le modèle de téléphone
## ([method QualityTiers.pick]) ; un choix du joueur ou `--graphismes` le remplace. Le choix du
## joueur est gardé par l'autoload `Settings` (`user://reglages.json`, clé `graphics_tier`).

signal tier_changed(tier: String)

var tiers: QualityTiers
var tier: String = ""
## Réglages essayés par-dessus le niveau (`--reglages`), pour mesurer sur téléphone ; vide en jeu.
var overrides: Dictionary = {}


func _ready() -> void:
	tiers = QualityTiers.load_default()


## Choisit et applique le niveau : [param forced] (ligne de commande) d'abord, puis le choix
## gardé du joueur, puis le modèle de l'appareil.
func setup(forced: String = "", tried: String = "") -> void:
	var saved: String = Settings.values.graphics_tier
	var choice := forced if tiers.has_tier(forced) else saved
	var id := tiers.pick(OS.get_model_name(), OS.get_name() == "Android", choice)
	var rejected: Array[String] = []
	overrides = tiers.parse_overrides(id, tried, rejected)
	for part in rejected:
		push_warning("Réglage essayé inconnu : %s" % part)
	apply(id)


## Niveau conseillé pour ce téléphone (sans le choix du joueur).
func recommended() -> String:
	return tiers.pick(OS.get_model_name(), OS.get_name() == "Android", "")


## Choix du joueur (Réglages) : appliqué tout de suite, à la scène en cours aussi, et gardé.
func choose(id: String) -> void:
	if not tiers.has_tier(id):
		return
	Settings.set_graphics_tier(id)
	overrides = {}
	apply(id)
	var scene := get_tree().current_scene
	if scene != null:
		apply_to_scene(scene)


func settings() -> Dictionary:
	if overrides.is_empty():
		return tiers.settings(tier)
	return tiers.settings(tier).merged(overrides, true)


## Version des modèles de personnages au niveau en cours ([ModelVariants]) ; légère sans niveau.
## Un changement de niveau en jeu vaut pour les corps créés ensuite (lieu suivant) [D].
func model_detail() -> String:
	return str(settings().get("modeles", ModelVariants.LIGHT)) if not tier.is_empty() else ModelVariants.LIGHT


## Réglages globaux du rendu (viewport, ombres, images par seconde).
func apply(id: String) -> void:
	tier = id
	var s := settings()
	var viewport := get_viewport()
	viewport.scaling_3d_scale = s.render_scale
	viewport.msaa_3d = {0: Viewport.MSAA_DISABLED, 2: Viewport.MSAA_2X, 4: Viewport.MSAA_4X}.get(int(s.msaa), Viewport.MSAA_DISABLED)
	viewport.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA if s.fxaa else Viewport.SCREEN_SPACE_AA_DISABLED
	viewport.mesh_lod_threshold = s.lod_threshold
	RenderingServer.directional_shadow_atlas_set_size(int(s.shadow_size), true)
	var quality := RenderingServer.SHADOW_QUALITY_SOFT_LOW if s.soft_shadows else RenderingServer.SHADOW_QUALITY_HARD
	RenderingServer.directional_soft_shadow_filter_set_quality(quality)
	RenderingServer.positional_soft_shadow_filter_set_quality(quality)
	Engine.max_fps = int(s.max_fps)
	print("Graphismes : niveau %s (%s)%s" % [tier, OS.get_model_name(), " + %s" % overrides if not overrides.is_empty() else ""])
	tier_changed.emit(tier)


## Réglages propres à une scène : ombres des torches, halo, brouillard, volume des rayons de lune,
## reflets locaux.
func apply_to_scene(root: Node) -> void:
	var s := settings()
	if s.is_empty():
		return
	for node in root.find_children("*", "Light3D", true, false):
		var light := node as Light3D
		if not light is DirectionalLight3D:
			light.shadow_enabled = s.positional_shadows and light.get_meta("casts_shadow", false)
	for node in root.get_tree().get_nodes_in_group(LightShafts.VOLUME_GROUP) if root.is_inside_tree() else []:
		if root.is_ancestor_of(node):
			(node as Node3D).visible = bool(s.get("light_shafts", true))
	# Reflets locaux (sondes rendues une fois) : une sonde masquée n'est jamais rendue.
	for node in root.get_tree().get_nodes_in_group(RoomReflections.GROUP) if root.is_inside_tree() else []:
		if root.is_ancestor_of(node):
			(node as Node3D).visible = bool(s.get("reflets", true))
	for node in root.find_children("*", "WorldEnvironment", true, false):
		var environment := (node as WorldEnvironment).environment
		if environment != null:
			environment.glow_enabled = s.glow
			# Une brume du climat change ce que l'on voit (guet) : elle reste au niveau bas.
			environment.fog_enabled = s.fog or bool(environment.get_meta("brouillard_essentiel", false))
	# Décor seul (touffes, bordure dense des lieux tracés) : masqué quand le niveau l'écarte.
	var dense := bool(s.get("decor_dense", true))
	for node in root.find_children("*", "Node3D", true, false):
		if node.is_in_group(TrailDressing.DENSE_GROUP):
			(node as Node3D).visible = dense
			# Un objet masqué ne retient plus le joueur ; affiché, il redevient solide.
			for shape in node.find_children("*", "CollisionShape3D", true, false):
				(shape as CollisionShape3D).set_deferred("disabled", not dense)
