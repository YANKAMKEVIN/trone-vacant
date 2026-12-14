class_name PhotoSaver
extends RefCounted
## Enregistre une photo : d'abord dans la galerie du téléphone (dossier « Le Trône vacant » des
## Images ; sur Android 11 et plus, le jeu y écrit sans permission et la galerie l'indexe), puis,
## si elle refuse, dans `user://photos`. Rend le chemin écrit et s'il s'agit de la galerie.


## [param image] dans le premier dossier qui accepte ; {path, gallery, ok}.
static func save(image: Image, rules: PhotoRules, os_name: String = OS.get_name(),
		pictures_dir: String = "") -> Dictionary:
	if pictures_dir.is_empty() and os_name in ["Android", "iOS"]:
		pictures_dir = OS.get_system_dir(OS.SYSTEM_DIR_PICTURES)
	var when := Time.get_datetime_dict_from_system()
	for folder in rules.folders(os_name, pictures_dir):
		if DirAccess.make_dir_recursive_absolute(folder) != OK and not DirAccess.dir_exists_absolute(folder):
			continue
		var path := _free_path(folder, when)
		if image != null and not image.is_empty() and image.save_png(path) == OK:
			return {"path": path, "gallery": rules.is_gallery(folder), "ok": true}
	return {"path": "", "gallery": false, "ok": false}


## Premier nom libre dans [param folder] pour l'instant [param when].
static func _free_path(folder: String, when: Dictionary) -> String:
	var index := 0
	var path := folder.path_join(PhotoRules.file_name(when))
	while FileAccess.file_exists(path) and index < 99:
		index += 1
		path = folder.path_join(PhotoRules.file_name(when, index))
	return path
