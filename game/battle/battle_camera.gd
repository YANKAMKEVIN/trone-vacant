class_name BattleCamera
extends RefCounted
## Caméra qui suit les attaques (`mises_en_scene.json` → `cameras`) : elle quitte le plan de
## base, bas derrière le héros ([BattleFraming]), pour un plan sur l'épaule, sur la cible, sur
## la zone ou sur le duo d'une attaque liée, puis y revient. Elle reste du côté du plan de base (jamais de saut de
## l'autre côté du terrain, ni dans un mur d'une salle étroite) : chaque plan n'en fait qu'une
## part du chemin (`part`). Au tour d'un allié, elle se rapproche de lui. Mouvements réduits :
## elle ne bouge pas.

var camera: Camera3D
var staging: BattleStaging
var speed: float = 1.0
var reduced_motion: bool = false
var home: Transform3D
var shot: String = "large"
## Dégage un plan d'un mur ou d'une colonne du lieu : `(plan: Transform3D, sujet: Vector3) ->
## Transform3D` ([BattleStage.clear_of_walls]) ; vide : les plans restent tels quels.
var clear: Callable = Callable()
var _tween: Tween


func _init(camera_: Camera3D, staging_: BattleStaging) -> void:
	camera = camera_
	staging = staging_
	home = camera.transform


## Va au plan [param shot_] : regarde [param focus] (repère du terrain) ; [param side] : le
## point dont on se rapproche de l'épaule (le lanceur), ou [param focus] lui-même.
func aim(shot_: String, focus: Vector3, side: Vector3 = Vector3.INF) -> void:
	var s := staging.camera_shot(shot_)
	if reduced_motion or s.is_empty() or camera == null:
		back()
		return
	shot = shot_
	_go(cleared(frame(s, focus, side), focus), staging.camera_time("aller"), focus)


## Le plan [param xf] sorti des murs et colonnes du lieu qui le masqueraient ([member clear]).
func cleared(xf: Transform3D, focus: Vector3) -> Transform3D:
	if not clear.is_valid():
		return xf
	return clear.call(xf, focus + Vector3.UP * 0.9)


## Plan du tour d'un allié ([method BattleStage.turn_frame]) : la caméra se rapproche de lui.
func turn_to(xf: Transform3D) -> void:
	if reduced_motion or camera == null:
		return
	shot = "tour"
	_go(xf, staging.camera_time("aller") * 1.6)


## Retour au plan de base.
func back() -> void:
	if camera == null or (shot == "large" and camera.transform.is_equal_approx(home)):
		return
	shot = "large"
	_go(home, staging.camera_time("retour"))


## Transformation de la caméra pour le plan [param s] (logique seule : testée sans écran).
func frame(s: Dictionary, focus: Vector3, side: Vector3 = Vector3.INF) -> Transform3D:
	var to_home := _flat(home.origin - focus)
	var dir := to_home
	if side != Vector3.INF and _flat(side - focus).length() > 0.1:
		dir = (to_home + _flat(side - focus)).normalized()
	var right := Vector3.UP.cross(dir).normalized()
	var spot := focus + dir * float(s.get("recul", 4.0)) + Vector3.UP * float(s.get("hauteur", 2.0)) \
		+ right * float(s.get("cote", 0.0))
	var pos := home.origin.lerp(spot, clampf(float(s.get("part", 1.0)), 0.0, 1.0))
	# « vise » : hauteur du point regardé ; au-dessus de la caméra, le plan devient contre-plongée.
	var look := Transform3D(Basis(), pos).looking_at(focus + Vector3.UP * float(s.get("vise", 0.9)), Vector3.UP)
	return Transform3D(home.basis.slerp(look.basis, clampf(float(s.get("part", 1.0)) + 0.2, 0.0, 1.0)), pos)


func _go(to: Transform3D, seconds: float, focus: Vector3 = Vector3.INF) -> void:
	if _tween != null:
		_tween.kill()
	_tween = camera.create_tween()
	_tween.tween_method(_travel.bind(camera.transform, to, focus), 0.0, 1.0, seconds / speed) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)


## Les extrémités dégagées ne garantissent pas une ligne de vue libre pendant la glissée.
func _travel(k: float, from: Transform3D, to: Transform3D, focus: Vector3) -> void:
	var xf := from.interpolate_with(to, k)
	camera.transform = cleared(xf, focus) if focus != Vector3.INF else xf


static func _flat(v: Vector3) -> Vector3:
	var f := Vector3(v.x, 0, v.z)
	return f.normalized() if f.length() > 0.001 else Vector3.BACK
