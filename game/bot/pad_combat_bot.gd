class_name PadCombatBot
extends Node
## Le bot de combat à la manette (`--combat=<rencontre> --bot=combat --manette`,
## docs/tech/manette.md) : le combat est joué comme par une personne (pas d'IA pour l'équipe), et
## chaque geste est un événement de manette ([PadPresses]) : A sur l'action tenue (FRAPPER), A sur
## la cible proposée, A au moment de l'impact dans la fenêtre d'attaque, RB (parade) ou Y (saut)
## à l'impact d'un coup ennemi, A sur « Continuer » du bilan. Il lit l'écran pour savoir quand
## appuyer, jamais pour agir à la place du joueur.

## Avance de l'appui sur l'impact prévu (temps réel, comme les fenêtres).
const LEAD_US: int = 40_000

var scene: BattleScene
var pad: PadPresses = PadPresses.new()
## Boutons pressés et jugements reçus, pour le journal de la CI.
var presses: Dictionary = {}
var judged: Dictionary = {}


static func create(battle_scene: BattleScene) -> PadCombatBot:
	var bot := PadCombatBot.new()
	bot.name = "BotManette"
	bot.scene = battle_scene
	return bot


## Ajouté après la scène de combat : ses fenêtres existent alors (créées dans son _ready).
func _ready() -> void:
	scene.attack_view.judged.connect(_on_judged)
	scene.defense_view.judged.connect(_on_judged)


func _physics_process(_delta: float) -> void:
	if scene == null or not is_instance_valid(scene):
		return
	if pad.busy():
		pad.step()
		return
	var now := Time.get_ticks_usec()
	var attack := scene.attack_view
	if attack.is_open():
		if not attack._pressed and now >= attack._impact_us - LEAD_US:
			_tap("a")
		return
	var defense := scene.defense_view
	if defense.is_open():
		if defense._press_kind.is_empty() and now >= defense._impact_us - LEAD_US:
			_tap("y" if defense._ground else "rb")
		return
	if _wants_press():
		_tap("a")


## Vrai quand la cible tenue est une grande action, une cible du combat ou le bilan.
func _wants_press() -> bool:
	var nav: PadNavigator = Manette.navigator
	if not Manette.is_pad():
		# Premier geste : L3 (courir, sans effet en combat) fait reconnaître la manette.
		_tap("l3")
		return false
	if nav.focus == null or not is_instance_valid(nav.focus):
		return false
	var hud := scene.hud
	if nav.screen is ResultsPanel:
		return true
	if not hud._pending.is_empty():
		return true
	return hud.actions.is_visible_in_tree() and hud.actions.is_ancestor_of(nav.focus)


func _tap(button: String) -> void:
	presses[button] = int(presses.get(button, 0)) + 1
	pad.tap(button)


func _on_judged(result: Dictionary) -> void:
	var grade := String(result.get("resultat", ""))
	judged[grade] = int(judged.get(grade, 0)) + 1


## Résumé pour le journal (« boutons {…} ; jugements {…} »).
func summary() -> String:
	return " ; manette : boutons %s, jugements %s" % [JSON.stringify(presses), JSON.stringify(judged)]
