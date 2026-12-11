extends Node
## Partie en cours et moments de sauvegarde. Autoload `Saves`.
##
## La logique d'écriture est dans [SaveSystem] ; ce nœud décide **quand** écrire :
##  - à la mise en arrière-plan de l'application (Android : appel, bouton accueil, écran
##    éteint) et à la fermeture ;
##  - quand le monde le demande ([method save_now] : drapeau d'histoire, bot…).
## Avant d'écrire, [member capture] (fourni par le lieu en cours) recopie la position du
## joueur dans [member state].

signal saved(status: Error)

const SLOT_DIR: String = "user://"

var slot: String = "partie"
var system: SaveSystem
var state: GameState = GameState.new():
	set(value):
		state = value
		HeroNames.flags = value.flags
## Recopie l'état du monde dans [member state] juste avant une écriture (vide : rien à faire).
var capture: Callable = Callable()
## Dernière lecture : OK, ERR_FILE_NOT_FOUND (nouvelle partie) ou erreur (partie refusée).
var open_status: Error = OK
## Heure (Unix) de la dernière écriture réussie, 0 si inconnue ; état de la dernière écriture.
## Le menu du royaume s'en sert pour « Sauvegardé il y a 2 min ✓ » (bible : ne jamais mentir).
var last_saved_unix: int = 0
var last_write_status: Error = OK


func _ready() -> void:
	HeroNames.flags = state.flags
	open("partie")


func slot_path(name: String) -> String:
	return SLOT_DIR + name + ".json"


## Ouvre l'emplacement [param name] et lit sa partie (nouvelle partie si absente). Une partie
## illisible ou trop récente n'est **pas** remplacée : l'écriture reste bloquée
## ([method can_write]) pour ne jamais l'écraser.
func open(name: String, file_system: SaveFileSystem = null) -> Error:
	slot = name
	capture = Callable()
	system = SaveSystem.new(slot_path(name), file_system)
	var payload := system.read()
	open_status = system.last_status
	state = GameState.from_dict(payload) if open_status == OK else GameState.new()
	last_write_status = OK
	var on_disk := slot_path(name)
	last_saved_unix = FileAccess.get_modified_time(on_disk) if open_status == OK and FileAccess.file_exists(on_disk) else 0
	if open_status != OK and open_status != ERR_FILE_NOT_FOUND:
		push_warning("Sauvegarde %s : %s" % [name, system.last_error])
	return open_status


## Vrai si écrire ne peut pas détruire une partie existante.
func can_write() -> bool:
	return open_status == OK or open_status == ERR_FILE_NOT_FOUND


## Repart d'une partie neuve (efface l'emplacement) avec [param fresh].
func reset(fresh: GameState) -> void:
	system.erase()
	open_status = ERR_FILE_NOT_FOUND
	last_saved_unix = 0
	last_write_status = OK
	state = fresh


## Vrai si l'emplacement ouvert contient une partie lisible.
func has_game() -> bool:
	return open_status == OK and system.has_save()


func save_now() -> Error:
	if not can_write():
		return ERR_LOCKED
	if capture.is_valid():
		capture.call(state)
	var status := system.write(state.to_dict())
	last_write_status = status
	if status == OK:
		open_status = OK
		last_saved_unix = int(Time.get_unix_time_from_system())
	else:
		push_warning("Sauvegarde impossible : %s" % system.last_error)
	saved.emit(status)
	return status


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_CLOSE_REQUEST:
			if capture.is_valid():
				save_now()
