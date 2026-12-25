extends Node
## La quête existante porte sa vraie jarre : prise, trajet et dépôt, y compris après reprise.
const PATH := "res://data/recit/portage_jarre.json"
const GRIP = preload("res://game/characters/carried_jar_grip.gd")
var place: Place
var settings: Dictionary
var jar: Node3D
var returned: Node3D
var grip: SkeletonModifier3D
var last_mode: String = ""

static func attach(target: Place) -> void:
 var node := new()
 node.name = "JarreDuRecit"
 node.place = target
 node.settings = DataFile.load_dict(PATH)
 target.add_child(node)

func _ready() -> void:
 process_priority = 50
 refresh.call_deferred()

func _process(_delta: float) -> void:
 refresh()

func refresh() -> void:
 var quest := str(place.state.flags.get("quete.eau", ""))
 var take := _take()
 var staged := take != null
 var mode := str(take.spec.jarre_portee.get("mode", "")) if staged else ""
 var carrying := quest == "jarre" or staged
 var source := place.get_node_or_null("Salle/Objets/" + str(settings.source.objet)) as Node3D if place.layout.id == str(settings.source.lieu) else null
 _floor_visible(source, not carrying and quest != "finie")
 if quest != "finie" and is_instance_valid(returned):
  returned.queue_free()
  returned = null
 if quest == "finie" and not staged:
  _drop_visuals()
  _returned()
  last_mode = "deposee"
  return
 if not carrying or place.player.hero != "sika":
  _drop_visuals()
  return
 _create()
 if jar == null or grip == null: return
 # Une nouvelle prise ajoute sa pose après le portage déjà présent : les mains corrigent en dernier.
 var skeleton := place.player.model.skeleton
 if grip.get_index() != skeleton.get_child_count() - 1: skeleton.move_child(grip, -1)
 var busy := place.player.model.has_meta("garde_pose") and not staged
 jar.visible = not busy
 grip.influence = 1.0 if jar.is_visible_in_tree() else 0.0
 if not jar.visible: return
 var at := float(take.spec.duree) if staged and not take.playing else (take.time if staged else 0.0)
 var data: Dictionary = take.spec.jarre_portee if staged else {}
 var lift := _curve(data.get("deplacement", [[0, 1]]), at)
 var weight := _curve(data.get("prise", [[0, 1]]), at)
 var ratio := CharacterAge.height_of("alma", 1.3, place.state.flags) / 1.3
 var speed := Vector2(place.player.velocity.x, place.player.velocity.z).length()
 var held := Transform3D(Basis(Vector3.UP, deg_to_rad(float(settings.source.orientation_deg))), Vector3(0, float(settings.port.hauteur) * ratio, -float(settings.port.avance) - minf(float(settings.port.get("avance_course", 0)), speed * .01)))
 var destination := place.player.model.global_transform * held
 if staged:
  var floor_transform := _floor_transform(mode)
  var from := destination if mode == "retour" else floor_transform
  var to := floor_transform if mode == "retour" else destination
  jar.global_transform = from.interpolate_with(to, lift)
 else:
  jar.transform = held
 grip.set("weight", weight)
 grip.set("lean", 0.0 if staged and place.player.model.has_meta("garde_pose") else float(settings.port.penche_deg))
 last_mode = mode if staged else "portee"

func _take() -> ScenePerformance:
 var nodes := place.get_children()
 nodes.reverse()
 for node: Node in nodes:
  if node is ScenePerformance and node.spec.has("jarre_portee"): return node
 return null

func _create() -> void:
 if is_instance_valid(jar): return
 if place.player.model.skeleton == null: return
 jar = _prop("JarrePortee")
 if jar == null: return
 place.player.model.add_child(jar)
 for mesh: MeshInstance3D in jar.find_children("*", "MeshInstance3D", true, false): mesh.layers = CharacterModel.CHARACTER_LAYER
 grip = GRIP.new()
 grip.name = "PriseJarre"
 grip.set("frame", place.player.model)
 grip.set("jar", jar)
 grip.set("settings", settings.port)
 place.player.model.skeleton.add_child(grip)

func _prop(name_: String) -> Node3D:
 return PropPlacer.place({"id":name_, "model":settings.modele, "height":settings.hauteur, "collider":"none"})

func _floor_transform(mode: String) -> Transform3D:
 var point: Array = settings.retour.get(place.layout.id, settings.source.position) if mode == "retour" else settings.source.position
 var position := Vector3(point[0], place.layout.ground_y(point[0], point[2]) + float(point[1]), point[2])
 return place.global_transform * Transform3D(Basis(Vector3.UP, deg_to_rad(float(settings.source.orientation_deg))), position)

func _returned() -> void:
 if not settings.retour.has(place.layout.id) or is_instance_valid(returned): return
 returned = _prop("JarreRendue")
 if returned == null: return
 place.add_child(returned)
 returned.global_transform = _floor_transform("retour")

func _floor_visible(source: Node3D, shown: bool) -> void:
 if source == null: return
 source.visible = shown
 if source is CollisionObject3D:
  if not source.has_meta("jarre_collision"): source.set_meta("jarre_collision", source.collision_layer)
  source.collision_layer = int(source.get_meta("jarre_collision")) if shown else 0

func _drop_visuals() -> void:
 if is_instance_valid(grip): grip.free()
 if is_instance_valid(jar): jar.free()
 grip = null
 jar = null

static func _curve(points: Array, at: float) -> float:
 if points.is_empty(): return 1.0
 for i in range(1, points.size()):
  if at <= float(points[i][0]): return lerpf(float(points[i-1][1]), float(points[i][1]), smoothstep(float(points[i-1][0]), float(points[i][0]), at))
 return float(points.back()[1])

func _exit_tree() -> void:
 _drop_visuals()
 if is_instance_valid(returned): returned.queue_free()
