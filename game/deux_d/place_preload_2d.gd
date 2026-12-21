class_name PlacePreload2D
extends RefCounted
## Charge d'avance, dans un fil à part, les couches peintes du lieu où l'on voyage, pendant le fondu
## de sortie : la construction du lieu, sous le noir, n'a plus qu'à les prendre en cache au lieu de les
## décoder sur le fil du jeu (les 80 à 430 ms des chargements, QA du Mac du 20/12). Les images restent
## tenues ici jusqu'à ce que le lieu les ait reprises.

## Images en attente, puis déjà chargées (tenues pour rester en cache).
var pending: Array[String] = []
var held: Array[Resource] = []


## Les peintures des couches de [param layout], sans doublon ni fichier absent.
static func needed(layout: MapLayout2D) -> Array[String]:
	var found: Array[String] = []
	for layer: Dictionary in layout.layers:
		var path := str(layer.get("image", ""))
		if not path.is_empty() and not path in found and ResourceLoader.exists(path):
			found.append(path)
	return found


static func start(layout: MapLayout2D) -> PlacePreload2D:
	var early := PlacePreload2D.new()
	early.pending = needed(layout)
	for path in early.pending:
		ResourceLoader.load_threaded_request(path)
	return early


## Reprend les images arrivées ; vrai quand il n'en reste plus d'attendue.
func poll() -> bool:
	for path: String in pending.duplicate():
		match ResourceLoader.load_threaded_get_status(path):
			ResourceLoader.THREAD_LOAD_LOADED:
				held.append(ResourceLoader.load_threaded_get(path))
				pending.erase(path)
			ResourceLoader.THREAD_LOAD_FAILED, ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
				pending.erase(path)
	return pending.is_empty()
