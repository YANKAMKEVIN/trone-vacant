class_name UiPalace
extends RefCounted
## Piste « palais » (maquette 3 validée par Kevin) : pièces peintes de `assets/ui/palais/`,
## posées en neuf parts selon `data/ui/skins.json` (marges de texture, marges du contenu, débord
## d'un halo). Un seul endroit charge les textures : les écrans passent par UiStyle.

const ID: String = "palais"

static var _textures: Dictionary = {}


static func spec() -> Dictionary:
	return UiSkin.spec(ID)


static func pieces() -> Dictionary:
	return spec().get("pieces", {}) as Dictionary


static func texture(piece: String) -> Texture2D:
	if not _textures.has(piece):
		var path := String(spec().get("dossier", "res://assets/ui/palais/")) + piece + ".png"
		_textures[piece] = load(path) if ResourceLoader.exists(path) else null
	return _textures[piece]


## Boîte neuf parts de la pièce [param piece] ; [param dim] l'assombrit (action impossible).
static func box(piece: String, dim: bool = false) -> StyleBoxTexture:
	var p := pieces().get(piece, {}) as Dictionary
	var b := StyleBoxTexture.new()
	b.texture = texture(piece)
	var m := _four(p.get("marges", [0, 0, 0, 0]))
	b.texture_margin_left = m[0]
	b.texture_margin_top = m[1]
	b.texture_margin_right = m[2]
	b.texture_margin_bottom = m[3]
	var c := _four(p.get("contenu", [0, 0, 0, 0]))
	b.content_margin_left = c[0]
	b.content_margin_top = c[1]
	b.content_margin_right = c[2]
	b.content_margin_bottom = c[3]
	var e := _four(p.get("debord", [0, 0, 0, 0]))
	b.expand_margin_left = e[0]
	b.expand_margin_top = e[1]
	b.expand_margin_right = e[2]
	b.expand_margin_bottom = e[3]
	if dim:
		b.modulate_color = Color(0.55, 0.55, 0.6, 0.85)
	return b


## Panneau de la piste : plaque vide ; allumée (halo turquoise) quand [param state] = "choisi".
static func panel(state: String) -> StyleBox:
	return box("panneau_choisi" if state == "choisi" else "panneau", state == "eteint")


## Fiche d'équipe (440 × 150) ; allumée pour celui qui agit.
static func card(acting: bool) -> StyleBox:
	return box("fiche_choisi" if acting else "fiche")


## Long bouton à médaillon (grandes actions) ; [param state] : normal, choisi, eteint.
static func long_button(state: String) -> StyleBox:
	return box("bouton_choisi" if state == "choisi" else "bouton", state == "eteint")


## Petit bouton (pastille) : DÉFENDRE, lignes des listes, boutons des panneaux.
static func pill(state: String) -> StyleBox:
	var b := box("pastille", state == "eteint")
	if state == "choisi":
		b.modulate_color = Color(0.75, 1.25, 1.2)
	return b


## Médaillon de la file des tours : "choisi" = celui qui agit (anneau turquoise), "ennemi" =
## anneau de cuivre rouge, sinon laiton.
static func medallion(state: String) -> StyleBox:
	match state:
		"choisi":
			return box("medaillon_actif")
		"ennemi":
			return box("medaillon_ennemi")
	return box("medaillon_petit")


static func _four(raw: Variant) -> Array[float]:
	var out: Array[float] = [0.0, 0.0, 0.0, 0.0]
	var arr := raw as Array
	for i in mini(4, arr.size()):
		out[i] = float(arr[i])
	return out
