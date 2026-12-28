class_name SaveSystem
extends RefCounted
## Lecture et écriture d'un emplacement de sauvegarde.
##
## Classe pure : elle reçoit et rend un dictionnaire prêt pour le JSON ([method GameState.to_dict])
## et ne connaît ni l'arbre de scènes ni le moment des sauvegardes (c'est l'autoload `Saves`).
##
## Garanties (reprises de Pokemake, posées dès le départ) :
##  - **enveloppe versionnée** avec somme FNV-1a ([SaveEnvelope]) ;
##  - **écriture atomique** : temporaire écrit, relu et comparé, puis renommé ; une coupure à
##    n'importe quelle étape laisse au moins une partie valide ;
##  - **copie de secours** : avant d'être remplacé, le principal valide devient `<path>.bak` ;
##    un principal illisible ou absent est repris depuis cette copie ([member restored_from_backup]) ;
##  - **migrations** : une version plus ancienne est migrée ([SaveMigrations]) ; une version plus
##    récente est refusée **sans être touchée** (un vieil APK ne détruit pas la partie d'un neuf) ;
##  - **fichier corrompu** : mis de côté en `<path>.corrupt`, jamais écrasé ni effacé en silence ;
##  - **stockage plein** : l'écriture échoue sans rien toucher ([constant STORAGE_FULL]).

const TEMP_SUFFIX: String = ".tmp"
const BACKUP_SUFFIX: String = ".bak"
const CORRUPT_SUFFIX: String = ".corrupt"
## Godot n'a pas de code « disque plein » : celui-ci n'est rendu que par [method write].
const STORAGE_FULL: Error = ERR_OUT_OF_MEMORY
## Marge exigée au-delà de la taille du fichier (métadonnées du système de fichiers).
const STORAGE_MARGIN: int = 64 * 1024

var path: String
var fs: SaveFileSystem
var migrations: SaveMigrations
## Garde une copie de secours (vrai pour la partie ; les réglages s'en passent).
var keep_backup: bool = true
## OK, ERR_FILE_NOT_FOUND (aucune partie : cas normal), ERR_FILE_CORRUPT, ERR_INVALID_DATA
## (version plus récente ou migration impossible), [constant STORAGE_FULL] ou erreur d'écriture.
var last_status: Error = OK
var last_error: String = ""
## Version lue avant migration (0 si aucune lecture réussie).
var read_version: int = 0
var restored_from_backup: bool = false


func _init(save_path: String, file_system: SaveFileSystem = null,
		save_migrations: SaveMigrations = null) -> void:
	path = save_path
	fs = file_system if file_system != null else SaveFileSystem.new()
	migrations = save_migrations if save_migrations != null else SaveMigrations.new()


func backup_path() -> String:
	return path + BACKUP_SUFFIX


func has_save() -> bool:
	return fs.exists(path) or (keep_backup and fs.exists(backup_path()))


## Écrit [param payload] de façon atomique. En cas d'échec, la partie précédente est intacte.
func write(payload: Dictionary) -> Error:
	var text := SaveEnvelope.wrap(payload, migrations.current())
	var verified := SaveEnvelope.unwrap(text)
	if not verified.ok:
		return _fail(ERR_INVALID_DATA, "enveloppe invalide avant écriture : " + str(verified.error))
	var free := fs.space_left(path)
	if free >= 0 and free < text.to_utf8_buffer().size() + STORAGE_MARGIN:
		return _fail(STORAGE_FULL, "stockage plein")
	var temp := path + TEMP_SUFFIX
	var error := fs.write_text(temp, text)
	if error != OK or fs.read_text(temp) != text:
		fs.remove(temp)
		return _fail(error if error != OK else ERR_FILE_CANT_WRITE, "écriture du temporaire impossible")
	if fs.exists(path):
		var current := SaveEnvelope.unwrap(fs.read_text(path))
		if current.ok and current.version > migrations.current():
			fs.remove(temp)
			return _fail(ERR_INVALID_DATA, "sauvegarde plus récente que ce jeu : jamais écrasée")
		if not current.ok:
			fs.rename(path, path + CORRUPT_SUFFIX)
		elif keep_backup:
			error = fs.rename(path, backup_path())
			if error != OK:
				fs.remove(temp)
				return _fail(error, "copie de secours impossible")
	error = fs.rename(temp, path)
	if error != OK:
		fs.remove(temp)
		return _fail(error, "remplacement de la sauvegarde impossible")
	return _ok()


## Contenu de la partie (migré vers la version courante), ou {} avec [member last_status].
func read() -> Dictionary:
	restored_from_backup = false
	read_version = 0
	if not has_save():
		_fail(ERR_FILE_NOT_FOUND, "aucune sauvegarde")
		return {}
	var main := _read_file(path)
	if main.status == OK:
		return main.payload
	if main.status == ERR_INVALID_DATA:
		return {}
	var main_status: Error = main.status
	var main_error: String = main.error
	if main_status == ERR_FILE_CORRUPT:
		fs.rename(path, path + CORRUPT_SUFFIX)
	if keep_backup and fs.exists(backup_path()):
		var backup := _read_file(backup_path())
		if backup.status == OK:
			restored_from_backup = true
			return backup.payload
	_fail(main_status, main_error)
	return {}


## Supprime la partie et sa copie (nouvelle partie demandée par le joueur).
func erase() -> void:
	fs.remove(path)
	fs.remove(backup_path())


func _read_file(file_path: String) -> Dictionary:
	if not fs.exists(file_path):
		return {"status": ERR_FILE_NOT_FOUND, "error": "fichier absent", "payload": {}}
	var opened := SaveEnvelope.unwrap(fs.read_text(file_path))
	if not opened.ok:
		_fail(ERR_FILE_CORRUPT, "%s : %s" % [file_path.get_file(), opened.error])
		return {"status": ERR_FILE_CORRUPT, "error": last_error, "payload": {}}
	var version: int = opened.version
	if version > migrations.current():
		_fail(ERR_INVALID_DATA, "sauvegarde v%d plus récente que ce jeu (v%d)" % [version, migrations.current()])
		return {"status": ERR_INVALID_DATA, "error": last_error, "payload": {}}
	var payload: Dictionary = opened.payload
	if version < migrations.current():
		payload = migrations.upgrade(payload, version)
		if payload.is_empty():
			_fail(ERR_INVALID_DATA, "migration v%d → v%d impossible" % [version, migrations.current()])
			return {"status": ERR_INVALID_DATA, "error": last_error, "payload": {}}
	read_version = version
	_ok()
	return {"status": OK, "error": "", "payload": payload}


func _ok() -> Error:
	last_status = OK
	last_error = ""
	return OK


func _fail(status: Error, message: String) -> Error:
	last_status = status
	last_error = message
	return status
