class_name Curtain2D
extends CanvasLayer
## Rideau d'encre de l'entrée et de la sortie d'un combat 2D ([EncounterField2D]) : le combat se
## construit derrière lui, son temps de préparation ne se voit plus comme une image gelée.
## « Mouvements réduits » : un simple fondu.

## Au-dessus de toute l'interface du combat et du récit, sous la navigation à la manette.
const LAYER: int = 30
const COVER_SECONDS: float = 0.26
const LEAVE_SECONDS: float = 0.42
const SHADER: Shader = preload("res://game/deux_d/curtain_2d.gdshader")

signal frame_ready

var sheet: ColorRect = ColorRect.new()
var calm: bool = false


static func create(parent: Node) -> Curtain2D:
	var curtain := Curtain2D.new()
	curtain.name = "Rideau"
	curtain.layer = LAYER
	curtain.calm = Settings.values.switch("mouvements_reduits")
	parent.add_child(curtain)
	return curtain


func _ready() -> void:
	sheet.set_anchors_preset(Control.PRESET_FULL_RECT)
	sheet.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(sheet)
	if calm:
		sheet.color = Color(UiTokens.color("NUIT"), 0.0)
		return
	var mat := ShaderMaterial.new()
	mat.shader = SHADER
	var screen := get_viewport().get_visible_rect().size
	mat.set_shader_parameter("aspect", screen.x / maxf(screen.y, 1.0))
	mat.set_shader_parameter("blot", PlaceLight2D.cloud_texture())
	mat.set_shader_parameter("ink", UiTokens.color("NUIT"))
	mat.set_shader_parameter("ember", UiTokens.color("BRAISE"))
	sheet.material = mat


## Couvre l'écran ; rend la main quand plus rien ne se voit derrière.
func cover() -> void:
	await _sweep(false, COVER_SECONDS)


## Découvre l'écran puis disparaît. Deux images d'abord : la scène neuve est dessinée, et l'image
## longue de sa construction ne fait pas sauter le rideau.
func leave() -> void:
	_set_amount(1.0)
	for i in 2:
		await frame_ready
	await _sweep(true, LEAVE_SECONDS)
	queue_free()


func _sweep(leaving: bool, seconds: float) -> void:
	if sheet.material != null:
		(sheet.material as ShaderMaterial).set_shader_parameter("leaving", leaving)
	var tween := create_tween()
	var from := 1.0 if leaving and calm else 0.0
	_set_amount(from)
	tween.tween_method(_set_amount, from, 1.0 - from if calm else 1.0, seconds) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tween.finished


func _set_amount(value: float) -> void:
	if sheet.material != null:
		(sheet.material as ShaderMaterial).set_shader_parameter("amount", value)
	else:
		sheet.color.a = value


func _process(_delta: float) -> void:
	frame_ready.emit()
