class_name LaunchOptions
extends RefCounted
## Options de lancement lues sur la ligne de commande (après `--` sur ordinateur, ou extra
## `command_line_params` sur Android) :
##   --bot=<parcours>       le bot joue `data/bot/<parcours>.json`, puis quitte (code 0 ou 1)
##   --depart=<nom>         départ direct `data/debug_start/<nom>.json`, emplacement « debug »
##   --graphismes=<niveau>  force un niveau (`haut`, `moyen`, `bas`)
##   --reglages=<clé:valeur,…>  essaie des réglages par-dessus le niveau (mesures sur téléphone)
##   --mesure-perf=<s>      mesure le temps d'image pendant <s> secondes, écrit user://perf.json
##   --combat=<rencontre>   lance la rencontre `data/battle/rencontres.json` (jalon combat)
##   --recit=<scène>        joue la scène `data/recit/scenes/<scène>.json` dès l'arrivée
##   --climat=<région>:<moment>  impose le climat du lieu ; seul, part du banc d'essai
##   --defense=<parade|esquive>  avec --combat et --bot : le bot pare ou esquive chaque coup
##   --difficulte=<histoire|normale>  impose la difficulté du combat ([BattleDifficulty])
##   --langue=<fr|en>       joue dans cette langue sans changer le réglage du joueur ([I18n])
##   --manette              avec --bot : le bot ne joue qu'avec des événements de manette
##                          ([PadBot] ; avec --combat : [PadCombatBot])

## Départ direct de `--climat=` seul : le banc d'essai du climat.
const CLIMATE_BENCH: String = "banc_climat"

var bot: String = ""
var debug_start: String = ""
var graphics: String = ""
## Réglages essayés par-dessus le niveau, tels qu'écrits (`render_scale:0.8,msaa:0`).
var graphics_overrides: String = ""
var perf_seconds: float = 0.0
var combat: String = ""
var story: String = ""
## Ce que le bot de combat tente à chaque coup ennemi ([member BattleScene.bot_defense]).
var defense: String = ""
## Difficulté imposée (vide = celle des Réglages, « normale » pour les bots).
var difficulty: String = ""
## Langue imposée au lancement (vide = celle des réglages).
var language: String = ""
## Région et moment imposés ([method PlaceClimate.parse_override]).
var climate: Dictionary = {}
## Le bot joue à la manette (événements de manette seulement).
var pad: bool = false
## Options inconnues ou mal formées (signalées, jamais bloquantes).
var unknown: Array[String] = []


static func parse(args: PackedStringArray) -> LaunchOptions:
	var options := LaunchOptions.new()
	for arg in args:
		var key := arg.get_slice("=", 0)
		var value := arg.substr(key.length() + 1) if arg.contains("=") else ""
		match key:
			"--bot":
				options.bot = value
			"--depart":
				options.debug_start = value
			"--graphismes":
				options.graphics = value
			"--reglages":
				options.graphics_overrides = value
			"--combat":
				options.combat = value
			"--recit":
				options.story = value
			"--defense":
				options.defense = value
			"--langue":
				options.language = value
			"--difficulte":
				if value in BattleDifficulty.ids():
					options.difficulty = value
				else:
					options.unknown.append(arg)
			"--manette":
				options.pad = true
			"--climat":
				options.climate = PlaceClimate.parse_override(value)
				if options.climate.is_empty():
					options.unknown.append(arg)
			"--mesure-perf":
				options.perf_seconds = maxf(0.0, value.to_float()) if value.is_valid_float() else 0.0
				if not value.is_valid_float():
					options.unknown.append(arg)
			_:
				options.unknown.append(arg)
	if not options.bot.is_empty() and options.debug_start.is_empty():
		options.debug_start = options.bot
	if not options.climate.is_empty() and options.debug_start.is_empty() and options.story.is_empty():
		options.debug_start = CLIMATE_BENCH
	return options


## Vrai si [param arg] est une option du jeu (et non du moteur).
static func is_ours(arg: String) -> bool:
	for prefix in ["--bot=", "--depart=", "--graphismes=", "--mesure-perf=", "--combat=", "--recit=",
			"--climat=", "--defense=", "--langue=", "--reglages=", "--difficulte="]:
		if arg.begins_with(prefix):
			return true
	return arg == "--manette"


## Emplacement de sauvegarde à utiliser : une partie lancée par le bot ou un départ direct
## n'écrase jamais la partie du joueur.
func save_slot() -> String:
	if not bot.is_empty():
		return "bot"
	if not debug_start.is_empty():
		return "debug"
	return "partie"
