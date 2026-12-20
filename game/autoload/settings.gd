extends Node
## Réglages du joueur en cours et leur application immédiate. Autoload `Settings`, chargé
## avant `Graphics` (qui y lit le niveau graphique choisi). Fichier `user://reglages.json` :
## ce n'est pas la partie, un fichier abîmé redonne simplement les défauts.

signal changed(key: String)
## La langue vient de changer : les textes en cache ont été vidés ([I18n]) ; `Boot` sauvegarde
## et revient à l'écran titre, reconstruit dans la nouvelle langue.
signal language_changed

const PATH: String = "user://reglages.json"

var values: PlayerSettings = PlayerSettings.defaults()
var _file: SaveSystem


func _ready() -> void:
	open(PATH)


## Lit les réglages de [param path] ([param file_system] : tests).
func open(path: String, file_system: SaveFileSystem = null) -> void:
	_file = SaveSystem.new(path, file_system)
	_file.keep_backup = false
	values = PlayerSettings.from_dict(_file.read() if _file.has_save() else {})
	I18n.set_language(values.language if not values.language.is_empty() else first_language())
	apply_audio()
	apply_ui()


## Langue d'un premier lancement : celle du téléphone [D] ; en headless (tests, bot, CI) le
## français, sauf `--langue=` au lancement.
static func first_language() -> String:
	return "fr" if DisplayServer.get_name() == "headless" else I18n.from_locale(OS.get_locale())


## Change la langue, la garde, et prévient (`language_changed`) si elle a changé.
func set_language(id: String) -> void:
	if not I18n.languages().has(id):
		return
	values.language = id
	save()
	if I18n.set_language(id):
		changed.emit("langue")
		language_changed.emit()


func save() -> Error:
	return _file.write(values.to_dict())


func set_volume(id: String, value: float) -> void:
	if values.set_volume(id, value):
		apply_audio()
		save()
		changed.emit("volume:" + id)


func set_choice(group: String, id: String) -> void:
	if values.set_choice(group, id):
		apply_ui()
		save()
		changed.emit(group)


func set_switch(id: String, on: bool) -> void:
	if values.set_switch(id, on):
		apply_ui()
		save()
		changed.emit(id)


## Niveau graphique choisi par le joueur (appliqué par `Graphics`).
func set_graphics_tier(id: String) -> void:
	values.graphics_tier = id
	save()
	changed.emit(PlayerSettings.GRAPHICS_KEY)


## Taille du texte et palettes d'accessibilité posées sur les jetons de l'interface ([UiTokens]).
func apply_ui() -> void:
	UiTokens.text_scale = values.text_scale()
	UiTokens.set_palettes(values.palettes())


## Volumes recopiés sur les bus audio qui existent (`default_bus_layout.tres`).
func apply_audio() -> void:
	for v: Dictionary in PlayerSettings.data().get("volumes", []):
		var bus := AudioServer.get_bus_index(v.get("bus", ""))
		if bus >= 0:
			AudioServer.set_bus_volume_db(bus, PlayerSettings.linear_to_db_safe(values.volumes.get(v.id, 1.0)))


## Retour d'un toucher : son d'interface et vibration (que [UiStyle] coupe si le joueur a
## désactivé les vibrations).
func vibrate(name: String) -> void:
	UiStyle.vibrate(name)
