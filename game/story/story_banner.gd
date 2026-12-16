class_name StoryBanner
extends Control
## Bannières de la bible UI/UX : une bande fine qui glisse depuis le haut, au centre, 2,5 s puis
## remonte ; un objectif s'annonce par une bannière plus large (« OBJECTIF » en Marcellus, puis la
## phrase), 4 s. Filet LAITON = information, TURQUOISE = progrès, BRAISE = perte. Trois au plus en
## file ; au-delà, elles se regroupent. Pendant un dialogue, elles attendent ([member paused]).

const MAX_QUEUE: int = 3
## Opacité d'une bannière posée sur un personnage, et vitesse du changement (par seconde) [D].
const OVER_BODY_ALPHA: float = 0.4
const VEIL_SPEED: float = 5.0
## Place gardée à chaque bord pour le bouton du menu, et marge du texte dans la bande (px) [D].
const SIDE_KEEP: float = 240.0
const PADDING: float = 80.0
const BORDERS: Dictionary = {"info": "LAITON", "progres": "TURQUOISE", "perte": "BRAISE"}

## Vrai pendant un dialogue ou un combat : la file attend.
var paused: bool = false
## Vrai pendant un combat du lieu : rien ne couvre les consignes de défense.
var fighting: bool = false
## Bannières en attente : {"texte", "ton", "objectif"}.
var queue: Array[Dictionary] = []
var current: PanelContainer
## Dit si un personnage se tient sous le rectangle d'écran donné (posé par le lieu peint) : la
## bannière le laisse alors voir à travers elle.
var covers_body: Callable = Callable()
var _veiled: float = 0.0
var _left: float = 0.0
var _entry: Dictionary = {}


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	position = Vector2.ZERO
	size = get_viewport_rect().size
	get_viewport().size_changed.connect(_resize)


var _line: Label


func _resize() -> void:
	size = get_viewport_rect().size
	if current != null:
		_fit_current()


func _fit_current() -> void:
	if not is_instance_valid(current):
		return
	var token := "objectif_largeur" if _entry.get("objectif", false) else "bandeau_largeur"
	var available := maxf(1.0, size.x - UiTokens.size("marge_ecran") * 2.0)
	var width := minf(UiTokens.size(token), available)
	if is_instance_valid(_line):
		width = minf(_fit_line(_line, UiTokens.size(token)), available)
	current.custom_minimum_size.x = width
	current.size = Vector2(width, 0.0)
	current.position.x = (size.x - current.size.x) / 2.0


## Ajoute une notification (ton : info, progres, perte).
func notify(text: String, tone: String = "info") -> void:
	if queue.size() >= MAX_QUEUE:
		var grouped := queue.back() as Dictionary
		if not grouped.get("objectif", false):
			grouped["groupe"] = int(grouped.get("groupe", 1)) + 1
			return
	queue.append({"texte": text, "ton": tone})


func announce_objective(text: String) -> void:
	queue.append({"texte": text, "ton": "progres", "objectif": true})


## Texte montré pour l'entrée [param entry] (une entrée regroupée annonce son nombre).
static func text_of(entry: Dictionary) -> String:
	var count := int(entry.get("groupe", 1))
	return str(entry.texte) if count <= 1 else I18n.t("%d nouveautés") % count


func _process(delta: float) -> void:
	if current != null:
		_let_see(delta)
		_left -= delta
		if _left <= 0.0:
			_hide_current()
		return
	if paused or fighting or queue.is_empty() or _title_showing():
		return
	_show(queue.pop_front())


## La bannière devient translucide tant qu'elle passe sur un personnage.
func _let_see(delta: float) -> void:
	var under := covers_body.is_valid() and bool(covers_body.call(current.get_global_rect()))
	_veiled = move_toward(_veiled, 1.0 if under else 0.0, VEIL_SPEED * delta)
	current.self_modulate.a = lerpf(1.0, OVER_BODY_ALPHA, _veiled)
	for child: CanvasItem in current.get_children():
		child.modulate.a = lerpf(1.0, maxf(OVER_BODY_ALPHA, 0.7), _veiled)


## Le nom du lieu à l'écran : l'objectif attend qu'il s'efface (il le recouvrait).
func _title_showing() -> bool:
	var title := get_node_or_null("../NomDuLieu") as PlaceTitle
	return title != null and title.is_showing()


func _show(entry: Dictionary) -> void:
	var objective: bool = entry.get("objectif", false)
	_entry = entry
	current = PanelContainer.new()
	current.name = "Banniere"
	# Le premier calcul à largeur nulle donne une ligne par lettre ; rétrécir une fois
	# la composition terminée, ainsi qu'après un changement de largeur.
	current.minimum_size_changed.connect(func() -> void: _fit_current.call_deferred())
	current.mouse_filter = Control.MOUSE_FILTER_IGNORE
	current.add_theme_stylebox_override("panel",
		UiStyle.panel("NUIT_FORTE", BORDERS.get(entry.get("ton", "info"), "LAITON")))
	var column := VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	current.add_child(column)
	if objective:
		var title := UiStyle.label(I18n.t("OBJECTIF"), "titre")
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		column.add_child(title)
	var line := UiStyle.label(text_of(entry), "texte")
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(line)
	add_child(current)
	_line = line
	_fit_current()
	var rest_y := UiTokens.size("marge_ecran")
	current.position.y = -current.size.y
	current.modulate.a = 0.0
	_left = UiTokens.duration("objectif" if objective else "notification")
	_left = maxf(_left, text_of(entry).length() * UiTokens.duration("bandeau_par_caractere"))
	var tween := create_tween().set_parallel().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(current, "position:y", rest_y, UiTokens.duration("panneau_max"))
	tween.tween_property(current, "modulate:a", 1.0, UiTokens.duration("panneau_max"))


## Largeur de la bande pour [param line] : un texte trop long passe à la ligne au lieu de sortir de
## l'écran. [param usual] : largeur habituelle de la bande.
func _fit_line(line: Label, usual: float) -> float:
	var most := maxf(usual, UiTokens.size("objectif_largeur"))
	most = minf(most, size.x - SIDE_KEEP * 2.0)
	var needed := line.get_theme_font("font").get_string_size(line.text, HORIZONTAL_ALIGNMENT_LEFT, -1,
		line.get_theme_font_size("font_size")).x + PADDING
	if needed <= minf(usual, most):
		return minf(usual, most)
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.custom_minimum_size.x = most - PADDING
	return most


func _hide_current() -> void:
	var leaving := current
	current = null
	var tween := create_tween().set_parallel().set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(leaving, "position:y", -leaving.size.y, UiTokens.duration("panneau_min"))
	tween.tween_property(leaving, "modulate:a", 0.0, UiTokens.duration("panneau_min"))
	tween.chain().tween_callback(leaving.queue_free)


## Un combat commence ([param on]) ou finit : la bannière montrée se range et reviendra après.
func set_fighting(on: bool) -> void:
	fighting = on
	if on and current != null:
		queue.push_front(_entry)
		current.queue_free()  # sans glissement : il couvrait la file des tours
		current = null


## Vrai tant qu'une bannière est à l'écran ou en attente.
func is_busy() -> bool:
	return current != null or not queue.is_empty()
