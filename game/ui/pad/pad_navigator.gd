class_name PadNavigator
extends Node
## Parcours des écrans à la manette (docs/tech/manette.md) : seulement quand la manette est
## l'appareil utilisé en dernier. Un écran se déclare avec [method screen] (menu du royaume,
## Réglages, titre, combat, bilan…) ; ses cibles sont ses boutons visibles et actifs, ses
## curseurs, et les contrôles déclarés avec [method target]. La croix ou le stick gauche passent
## d'une cible à la plus proche dans la direction ([PadFocus]) ; un curseur se règle à gauche et
## à droite ; A presse la cible. Les écrans gardent leur retour (B = ui_cancel) et leurs touches.
## L'exploration n'est pas un écran : le stick y fait marcher et A y passe au bouton d'action.
##
## Un écran (ou l'objet posé dans sa méta [constant RULES_META]) peut répondre à
## `pad_allows(control) -> bool` (cible permise en ce moment) et à `pad_default(cibles) -> Control`
## (cible de départ). Une cible déclarée peut porter son geste
## (`pad_press` en méta [Callable] ou en méthode) ; un bouton émet `pressed`.

const SCREEN: String = "pad_ecran"
const TARGET: String = "pad_cible"
const LAST_META: String = "_pad_dernier"
const RULES_META: String = "pad_regles"
## Groupe du calque du cadre : le mode photo ne le cache pas.
const FOCUS_LAYER: String = "pad_cadre"

var focus: Control
var screen: Node
var candidates: Array[Control] = []
var steps: PadFocus
var ring: PadFocusRing
## Cibles `pad_premier` vues à la recherche précédente : une qui apparaît prend le focus.
var _premiers: Array[Control] = []


## Déclare [param node] comme un écran parcourable (un Control ou un CanvasLayer).
static func screen_root(node: Node) -> void:
	node.add_to_group(SCREEN)


## Déclare [param control] comme cible ; [param press] : son geste (sinon `pad_press()` ou
## `pressed`).
static func target(control: Control, press: Callable = Callable()) -> void:
	control.add_to_group(TARGET)
	if press.is_valid():
		control.set_meta("pad_press", press)


## Fait le geste de [param control], comme un toucher.
static func press(control: Control) -> void:
	if control.has_meta("pad_press"):
		(control.get_meta("pad_press") as Callable).call()
	elif control.has_method("pad_press"):
		control.call("pad_press")
	elif control is BaseButton:
		var b := control as BaseButton
		if b.toggle_mode:
			b.button_pressed = not b.button_pressed
		b.pressed.emit()


## Rectangle de [param control] dans le repère de la fenêtre de jeu.
static func rect_of(control: Control) -> Rect2:
	var xf := control.get_global_transform_with_canvas()
	return Rect2(xf.origin, control.size * xf.get_scale())


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	steps = PadFocus.from_settings(Manette.layout.navigation)
	var layer := CanvasLayer.new()
	layer.name = "Focus"
	layer.layer = 128
	layer.add_to_group(FOCUS_LAYER)
	add_child(layer)
	ring = PadFocusRing.new()
	layer.add_child(ring)


func _process(delta: float) -> void:
	if not Manette.is_pad():
		steps.repeat(Vector2i.ZERO, delta)
		ring.track(null)
		return
	refresh()
	var seuil := float(Manette.layout.navigation.get("seuil", 0.5))
	var held := PadFocus.step_of(Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down", 0.0), seuil)
	var step := steps.repeat(held, delta)
	if step != Vector2i.ZERO and focus != null:
		move(step)
	ring.track(focus)


func _unhandled_input(event: InputEvent) -> void:
	if not Manette.is_pad() or focus == null or not is_instance_valid(focus):
		return
	if event.is_action_pressed("ui_accept") and not event.is_echo():
		get_viewport().set_input_as_handled()
		var pressed := focus
		press(pressed)
		ring.flash()


## Recalcule l'écran du dessus, ses cibles et la cible tenue.
func refresh() -> void:
	screen = null
	candidates = []
	for s in _screens():
		var found := collect(s)
		if not found.is_empty():
			screen = s
			candidates = found
			break
	if focus != null and (not is_instance_valid(focus) or not focus in candidates):
		focus = null
	# Une cible `pad_premier` qui apparaît (les grandes actions au tour du joueur) prend le focus,
	# même si une autre cible (la vitesse du combat) était déjà tenue : bug CI du 14 décembre.
	var premiers: Array[Control] = []
	var fresh: Control = null
	for c in candidates:
		if bool(c.get_meta("pad_premier", false)):
			premiers.append(c)
			if fresh == null and not c in _premiers:
				fresh = c
	_premiers = premiers
	if fresh != null:
		_set_focus(fresh)
	elif focus == null and screen != null:
		_set_focus(default_focus(screen, candidates))


## Cibles de [param root] : boutons actifs, curseurs, contrôles déclarés, visibles.
func collect(root: Node) -> Array[Control]:
	var out: Array[Control] = []
	var view := root.get_viewport().get_visible_rect() if root.is_inside_tree() else Rect2()
	_collect(root, root, out, view, false)
	return out


func _collect(node: Node, root: Node, out: Array[Control], view: Rect2, scrolled: bool) -> void:
	for child in node.get_children():
		if child is CanvasItem and not (child as CanvasItem).visible:
			continue
		if child is CanvasLayer and not (child as CanvasLayer).visible:
			continue
		if child is Control:
			var c := child as Control
			if _eligible(c, root) and (scrolled or rect_of(c).intersects(view)):
				out.append(c)
		_collect(child, root, out, view, scrolled or child is ScrollContainer)


func _eligible(c: Control, root: Node) -> bool:
	if bool(c.get_meta("pad_ignore", false)):
		return false
	var ok := false
	if c.is_in_group(TARGET):
		ok = true
	elif c is BaseButton:
		ok = not (c as BaseButton).disabled and c.mouse_filter != Control.MOUSE_FILTER_IGNORE
	elif c is Slider:
		ok = (c as Slider).editable and c.mouse_filter != Control.MOUSE_FILTER_IGNORE
	var rules := _rules(root)
	if ok and rules.has_method("pad_allows"):
		ok = bool(rules.call("pad_allows", c))
	return ok


static func _rules(root: Node) -> Object:
	return root.get_meta(RULES_META) if root.has_meta(RULES_META) else root


## Cible de départ : celle que l'écran propose, sinon la dernière tenue dans cet écran, sinon
## une cible marquée `pad_premier`, sinon la première dans l'ordre de l'arbre.
func default_focus(root: Node, found: Array[Control]) -> Control:
	if found.is_empty():
		return null
	var rules := _rules(root)
	if rules.has_method("pad_default"):
		var proposed: Variant = rules.call("pad_default", found)
		if proposed is Control and proposed in found:
			return proposed
	if root.has_meta(LAST_META):
		var last: Variant = root.get_meta(LAST_META)
		if is_instance_valid(last) and last is Control and last in found:
			return last
	for c in found:
		if bool(c.get_meta("pad_premier", false)):
			return c
	return found[0]


## Un pas de croix : règle un curseur à gauche et à droite, sinon passe à la cible voisine.
func move(step: Vector2i) -> void:
	if focus is Slider and step.x != 0:
		var s := focus as Slider
		s.value += step.x * maxf(s.step, (s.max_value - s.min_value) / 20.0)
		return
	var rects: Array[Rect2] = []
	for c in candidates:
		rects.append(rect_of(c))
	var i := PadFocus.pick(rect_of(focus), rects, step)
	if i >= 0:
		_set_focus(candidates[i])


func _set_focus(c: Control) -> void:
	focus = c
	if c == null:
		return
	if screen != null:
		screen.set_meta(LAST_META, c)
	var scroll := _scroll_of(c)
	if scroll != null:
		scroll.ensure_control_visible(c)


func _scroll_of(c: Node) -> ScrollContainer:
	var n := c.get_parent()
	while n != null and n != screen:
		if n is ScrollContainer:
			return n as ScrollContainer
		n = n.get_parent()
	return null


## Écrans visibles, du dessus vers le dessous (calque le plus haut, puis le dernier dans l'arbre).
func _screens() -> Array[Node]:
	var out: Array[Node] = []
	for n in get_tree().get_nodes_in_group(SCREEN):
		if n.is_inside_tree() and _shown(n):
			out.append(n)
	out.sort_custom(func(a: Node, b: Node) -> bool:
		var la := _layer_of(a)
		var lb := _layer_of(b)
		if la != lb:
			return la > lb
		return a.is_greater_than(b))
	return out


static func _shown(n: Node) -> bool:
	if n is CanvasItem:
		return (n as CanvasItem).is_visible_in_tree()
	if n is CanvasLayer:
		return (n as CanvasLayer).visible
	return true


static func _layer_of(n: Node) -> int:
	if n is CanvasLayer:
		return (n as CanvasLayer).layer
	if n is CanvasItem:
		var layer := (n as CanvasItem).get_canvas_layer_node()
		return layer.layer if layer != null else 0
	return 0
