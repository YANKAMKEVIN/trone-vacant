extends SceneTree
## Une prise de la bande-annonce (le vrai jeu 2D, Movie Maker) :
## `xvfb-run -a godot --audio-driver Dummy --resolution 1920x1080 --fixed-fps 30 --write-movie build/trailer/fr/01_jour/f.png
## -s tools/capture/trailer_2d.gd -- --langue=fr --plan=01_jour`.
## Écrit `<dossier>/depart.txt` : l'image où la prise commence (avant : mise en place, à couper au montage).


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	await process_frame
	await load("res://tools/capture/trailer_2d_impl.gd").new().run(self)
