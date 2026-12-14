class_name ChroniclesPage
extends ScrollContainer
## Page de droite des Chroniques : le récit d'un chapitre (objectif en cours, puis les
## paragraphes), un secret du roi (lieu, inscription, compte vers la prochaine technique) ou un
## visage (portrait en médaillon, ce que Kamé sait de lui) ou un mot du lexique d'Ekondo.
## Données : [ChroniclesModel].

const MASK: Shader = preload("res://game/ui/menu/disc_mask.gdshader")
const PORTRAIT: float = 132.0

## Paragraphes affichés (Label), pour les tests.
var paragraphs: Array[Label] = []
var _col: VBoxContainer


func _init() -> void:
	horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	_col = VBoxContainer.new()
	_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_col.add_theme_constant_override("separation", int(UiTokens.size("espacement") * 0.8))
	add_child(_col)


func clear() -> void:
	for child in _col.get_children():
		_col.remove_child(child)
		child.queue_free()
	paragraphs.clear()
	scroll_vertical = 0


## Le récit du chapitre : {nom, titre, etat, objectif, paragraphes}.
func show_chapter(page: Dictionary) -> void:
	clear()
	if page.is_empty():
		_note(ChroniclesModel.text("rien"))
		return
	_kicker(str(page.nom).to_upper())
	_title(str(page.titre))
	_col.add_child(_rule())
	var goal := str(page.get("objectif", ""))
	if not goal.is_empty():
		_kicker(ChroniclesModel.text("en_cours"), "TURQUOISE")
		var g := _body(goal, "OR")
		g.name = "Objectif"
	elif page.etat == "acheve":
		_kicker(ChroniclesModel.text("acheve"), "LAITON")
	var lines: Array = page.get("paragraphes", [])
	if lines.is_empty():
		_note(ChroniclesModel.text("rien"))
	for line: String in lines:
		paragraphs.append(_body(line))


## Un secret du roi trouvé ({titre, lieu, texte}), et le compte vers la prochaine technique.
func show_secret(secret: Dictionary, found: int) -> void:
	clear()
	if secret.is_empty():
		_note(ChroniclesModel.text("secrets_aucun"))
		return
	_kicker(ChroniclesModel.text("secret_lieu", {"lieu": secret.lieu}).to_upper())
	_title(str(secret.titre))
	_col.add_child(_rule())
	paragraphs.append(_body(str(secret.texte), "OR"))
	var count := UiStyle.label(ChroniclesModel.text("secrets_compte", {"n": found}) + " · "
		+ ChroniclesModel.text("secrets_technique", {"n": ChroniclesModel.secrets_before_technique(found)}),
		"legende")
	count.name = "Compte"
	count.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	count.add_theme_color_override("font_color", UiTokens.color("IVOIRE_DOUX"))
	_col.add_child(count)


## Un visage : {id, nom, paragraphes, portrait}.
func show_face(face: Dictionary) -> void:
	clear()
	if face.is_empty():
		_note(ChroniclesModel.text("visages_aucun"))
		return
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", int(UiTokens.size("espacement") * 1.5))
	head.add_child(_portrait(face))
	var name_ := UiStyle.label(str(face.nom).to_upper(), "titre", "titre_ecran")
	name_.add_theme_font_override("font", UiStyle.spaced_title_font(4))
	name_.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	head.add_child(name_)
	_col.add_child(head)
	_col.add_child(_rule())
	for line: String in face.get("paragraphes", []):
		paragraphs.append(_body(line))


## Un mot du lexique : {mot, categorie, paragraphes}, et le compte des mots trouvés.
func show_word(word: Dictionary, found: int) -> void:
	clear()
	if word.is_empty():
		_note(ChroniclesModel.lexicon_text("aucun"))
		return
	_kicker(str(word.categorie).to_upper())
	_title(str(word.mot))
	_col.add_child(_rule())
	for line: String in word.get("paragraphes", []):
		paragraphs.append(_body(line))
	var count := UiStyle.label(ChroniclesModel.lexicon_text("compte",
		{"n": found, "total": ChroniclesModel.lexicon_size()}), "legende")
	count.name = "Compte"
	count.add_theme_color_override("font_color", UiTokens.color("IVOIRE_DOUX"))
	_col.add_child(count)


func _portrait(face: Dictionary) -> Control:
	var box := Control.new()
	box.name = "Portrait"
	box.custom_minimum_size = Vector2(PORTRAIT, PORTRAIT)
	var path := str(face.get("portrait", ""))
	var c := Vector2(PORTRAIT, PORTRAIT) / 2.0
	var r := PORTRAIT * 0.39
	box.draw.connect(func() -> void:
		if not PalaceDraw.disc(box, c, r * 1.28):
			box.draw_circle(c, r, UiTokens.color("MEDAILLON_COEUR"))
			box.draw_arc(c, r + 3.0, 0, TAU, 64, UiTokens.color("OR"), 3.0, true))
	if not path.is_empty():
		var pic := TextureRect.new()
		pic.texture = load(path)
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pic.position = c - Vector2(r, r)
		pic.size = Vector2(r, r) * 2.0
		var material := ShaderMaterial.new()
		material.shader = MASK
		pic.material = material
		box.add_child(pic)
	else:
		var initial := UiStyle.label(str(face.nom).left(1), "titre", "lieu")
		initial.position = c - Vector2(r, r)
		initial.size = Vector2(r, r) * 2.0
		initial.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		initial.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		box.add_child(initial)
	return box


func _kicker(text: String, color: String = "LAITON") -> void:
	var k := UiStyle.label(text, "legende")
	k.add_theme_color_override("font_color", UiTokens.color(color))
	_col.add_child(k)


func _title(text: String) -> void:
	var t := UiStyle.label(text, "titre", "titre_ecran")
	t.name = "Titre"
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_col.add_child(t)


func _body(text: String, color: String = "IVOIRE") -> Label:
	var l := UiStyle.label(text, "texte")
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_color_override("font_color", UiTokens.color(color))
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_col.add_child(l)
	return l


func _note(text: String) -> void:
	var l := _body(text, "IVOIRE_DOUX")
	l.name = "Vide"


func _rule() -> Control:
	if UiStyle.palace():
		return PalaceDraw.rail_strip()
	var rule := ColorRect.new()
	rule.color = UiTokens.color("OR")
	rule.custom_minimum_size = Vector2(0, 2)
	return rule
