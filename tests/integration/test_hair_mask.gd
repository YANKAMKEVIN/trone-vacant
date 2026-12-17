extends GutTest
## Masques de peau et de cheveux (`tools/assets/masque_peau.py`, docs/tech/peaux.md) : canal
## rouge la peau, canal vert les cheveux. Bug du 11 décembre : la croissance du visage prenait
## les cheveux noirs de Seydou (et de Tidiane, Mariam, Nalé) pour de la peau, qui recevaient la
## brillance et la diffusion de la peau ; la peau des cheveux crépus devient un test.

const STRIDE: int = 3
## Clarté (luminance linéaire) en deçà de laquelle un texel est noir de cheveu, jamais de peau.
const NOIR: float = 0.012


func _mask_of(id: String) -> Image:
	return Image.load_from_file(ProjectSettings.globalize_path(str(SkinLook.entry_of(id).masque)))


func _texture_of(id: String) -> Image:
	var folder := str(SkinLook.entry_of(id).masque).get_base_dir()
	for file in DirAccess.get_files_at(folder):
		if file.ends_with(".jpg"):
			return Image.load_from_file(ProjectSettings.globalize_path(folder + "/" + file))
	return null


## Personnages à masque peint (ceux en pièces séparées, `matieres_peau`, n'en ont pas).
func _ids() -> Array:
	return SkinLook.data().personnages.keys().filter(
		func(id: String) -> bool: return SkinLook.entry_of(id).has("masque"))


func test_skin_and_hair_never_overlap() -> void:
	for id: String in _ids():
		var mask := _mask_of(id)
		var both := 0
		for y in range(0, mask.get_height(), STRIDE):
			for x in range(0, mask.get_width(), STRIDE):
				var c := mask.get_pixel(x, y)
				if c.r > 0.5 and c.g > 0.5:
					both += 1
		assert_eq(both, 0, id + " : un texel est peau et cheveu à la fois")


func test_black_hair_is_not_skin() -> void:
	for id: String in ["seydou", "tidiane", "mariam", "nale", "kame", "alma"]:
		var mask := _mask_of(id)
		var tex := _texture_of(id)
		assert_not_null(tex, id + " : texture")
		var skin := 0
		var black := 0
		for y in range(0, mask.get_height(), STRIDE):
			for x in range(0, mask.get_width(), STRIDE):
				if mask.get_pixel(x, y).r <= 0.5:
					continue
				skin += 1
				var t := tex.get_pixel(x * tex.get_width() / mask.get_width(), y * tex.get_height() / mask.get_height())
				if t.srgb_to_linear().get_luminance() < NOIR:
					black += 1
		assert_gt(skin, 100, id + " : de la peau")
		assert_lt(float(black) / skin, 0.02, id + " : cheveux noirs comptés comme peau")


func test_curly_hair_is_found() -> void:
	# Afro de Seydou, couettes de Mariam, locks de Tidiane, boucles de Kamé.
	for id: String in ["seydou", "mariam", "tidiane", "kame"]:
		var mask := _mask_of(id)
		var hair := 0
		var total := 0
		for y in range(0, mask.get_height(), STRIDE):
			for x in range(0, mask.get_width(), STRIDE):
				total += 1
				if mask.get_pixel(x, y).g > 0.5:
					hair += 1
		assert_gt(float(hair) / total, 0.015, id + " : cheveux reconnus")


func test_bald_heads_have_no_hair() -> void:
	for id: String in ["essomba", "kouassi"]:
		var mask := _mask_of(id)
		var hair := 0
		for y in range(0, mask.get_height(), STRIDE):
			for x in range(0, mask.get_width(), STRIDE):
				if mask.get_pixel(x, y).g > 0.5:
					hair += 1
		assert_lt(hair, 30, id + " : crâne rasé")


func test_hair_and_ceiling_reach_the_material() -> void:
	var body := CharacterModel.create("seydou")
	add_child_autofree(body)
	var mesh: MeshInstance3D = body.find_children("*", "MeshInstance3D", true, false)[0]
	var material := mesh.get_surface_override_material(0) as ShaderMaterial
	var common: Dictionary = SkinLook.data().matiere
	for key: String in ["cheveux_clarte", "cheveux_rugosite", "cheveux_velours", "clarte_max"]:
		assert_true(common.has(key), key + " dans la charte")
		assert_almost_eq(float(material.get_shader_parameter(key)), float(common[key]), 0.001, key)
