extends GutTest
## Mouvement secondaire (voie A, lot A5) : la répartition des poids de la jupe ([SkirtLayout]) et
## l'habillage des modèles ([SecondaryMotion]). Défaut corrigé pendant le lot : la peau de la
## cuisse de Kamé, prise dans la zone du pagne, devenait du tissu et pendait en lambeau quand le
## genou montait ; la peau des jambes reste donc aux jambes (`chair`).

const SPEC: Dictionary = {"haut": 0.5, "bas": 0.3, "os": 2, "influence": 0.7, "debut": 0.2,
	"chair": 0.05, "secteurs": [0.0, 90.0, 180.0, 270.0], "largeur": 70.0}
const BODY: int = 0
const HAND: int = 1


func after_each() -> void:
	SecondaryMotion.reset()


## Un anneau de jupe (rayon 0,15) entre 0,25 et 0,55, un sommet de main, une cuisse.
func _skirt() -> Dictionary:
	var verts := PackedVector3Array()
	var bones := PackedInt32Array()
	var weights := PackedFloat32Array()
	for ring in 7:
		var y := 0.25 + ring * 0.05
		for k in 12:
			var a := TAU * k / 12.0
			verts.append(Vector3(sin(a) * 0.15, y, cos(a) * 0.15))
			bones.append_array([BODY, 2, 0, 0])
			weights.append_array([0.8, 0.2, 0.0, 0.0])
	verts.append(Vector3(0.15, 0.4, 0.0))
	bones.append_array([HAND, 0, 0, 0])
	weights.append_array([1.0, 0.0, 0.0, 0.0])
	verts.append(Vector3(0.1, 0.4, 0.0))
	bones.append_array([BODY, 0, 0, 0])
	weights.append_array([1.0, 0.0, 0.0, 0.0])
	return {"verts": verts, "bones": bones, "weights": weights}


func _layout() -> SkirtLayout:
	var layout := SkirtLayout.new(SPEC, 1.0, Vector3.ZERO)
	layout.legs = [[Vector3(0.1, 0.6, 0.0), Vector3(0.1, 0.2, 0.0)]]
	return layout


func test_skirt_gets_one_chain_per_sector() -> void:
	var m := _skirt()
	var layout := _layout()
	var chains := layout.chains(m.verts, m.bones, m.weights, 4, {BODY: true, 2: true}, 3)
	assert_eq(chains.size(), 4, "une chaîne par secteur")
	assert_eq((chains[0] as Array).size(), 3, "os + 1 jointures par chaîne")
	assert_eq(layout.new_bones.size(), 12)
	assert_eq(String(layout.new_bones[0].parent), SecondaryMotion.HIPS, "la chaîne part du bassin")
	assert_eq(String(layout.new_bones[1].parent), "tissu_0_0", "puis s'enchaîne")
	var front: Vector3 = layout.new_bones[1].pos
	assert_gt(front.z, 0.1, "secteur 0 devant le personnage (+z)")


func test_weights_stay_normalized_and_top_stays_sewn() -> void:
	var m := _skirt()
	var layout := _layout()
	layout.chains(m.verts, m.bones, m.weights, 4, {BODY: true, 2: true}, 3)
	for i in m.verts.size():
		var total := 0.0
		for k in 4:
			total += layout.out_weights[i * 4 + k]
		assert_almost_eq(total, 1.0, 0.001, "poids du sommet %d" % i)
	for i in 12:
		var ring_top := 6 * 12 + i
		assert_eq(layout.out_bones[ring_top * 4], BODY, "au-dessus de la zone : inchangé")
	var hem := 1 * 12
	var cloth := 0.0
	for k in 4:
		if layout.out_bones[hem * 4 + k] >= 3:
			cloth += layout.out_weights[hem * 4 + k]
	assert_almost_eq(cloth, 0.7, 0.05, "à l'ourlet, l'influence du tissu")


func test_hands_and_bare_legs_are_never_cloth() -> void:
	var m := _skirt()
	var layout := _layout()
	layout.chains(m.verts, m.bones, m.weights, 4, {BODY: true, 2: true}, 3)
	var verts: PackedVector3Array = m.verts
	var hand := verts.size() - 2
	var thigh := verts.size() - 1
	assert_eq(layout.out_bones[hand * 4], HAND, "la main reste à la main")
	assert_eq(layout.out_weights[hand * 4], 1.0)
	assert_true(layout.on_leg(verts[thigh]), "sommet sur l'axe de la cuisse")
	assert_eq(layout.out_bones[thigh * 4], BODY, "la peau de la cuisse suit la jambe")
	assert_eq(layout.out_weights[thigh * 4], 1.0)


func test_skin_bytes_encode_like_the_engine() -> void:
	var m := _skirt()
	var layout := _layout()
	layout.chains(m.verts, m.bones, m.weights, 4, {BODY: true, 2: true}, 3)
	var bytes := layout.skin_bytes(4)
	assert_eq(bytes.size(), m.verts.size() * 16, "4 os + 4 poids sur 16 bits par sommet")
	for i in m.verts.size():
		var sum := 0
		for k in 4:
			assert_eq(bytes.decode_u16(i * 16 + k * 2), layout.out_bones[i * 4 + k])
			sum += bytes.decode_u16(i * 16 + 8 + k * 2)
		assert_eq(sum, 65535, "poids normalisés du sommet %d" % i)


func test_sector_shares_wrap_around_the_back() -> void:
	var layout := _layout()
	var shares := layout.sector_shares(350.0)
	assert_almost_eq(shares[0], 1.0, 0.001, "350° : tout au secteur de devant")
	shares = layout.sector_shares(45.0)
	assert_almost_eq(shares[0], 0.5, 0.001, "entre deux secteurs, moitié-moitié")
	assert_almost_eq(shares[1], 0.5, 0.001)
	assert_eq(layout.cloth_share(0.6), 0.0, "au-dessus de la zone")
	assert_eq(layout.cloth_share(0.5), 0.0, "le haut reste cousu")


func test_kame_and_alma_get_springs_and_leg_capsules() -> void:
	for id in ["kame", "alma"]:
		var body := CharacterModel.create(id)
		add_child_autofree(body)
		assert_not_null(body.tissues, "%s : ressorts posés" % id)
		var sectors: Array = SecondaryMotion.spec_of(id).jupe.secteurs
		assert_eq(body.tissues.get_setting_count(), sectors.size(), "%s : une chaîne par secteur" % id)
		assert_eq(body.tissues.get_child_count(), 4, "%s : capsules des cuisses et des tibias" % id)
		assert_gt(body.skeleton.find_bone("tissu_0_0"), -1, "%s : os de tissu ajoutés" % id)
		assert_eq(body.tissues.get_parent(), body.skeleton)


func test_mesh_is_prepared_once_and_shared() -> void:
	var a := CharacterModel.create("alma")
	var b := CharacterModel.create("alma")
	add_child_autofree(a)
	add_child_autofree(b)
	var mesh_a := SecondaryMotion._skinned_mesh(a.model)
	var mesh_b := SecondaryMotion._skinned_mesh(b.model)
	assert_same(mesh_a.mesh, mesh_b.mesh, "même maillage (et mêmes niveaux de détail) partagé")
	assert_ne(mesh_a.skin, mesh_b.skin, "chaque corps a sa peau")


func test_disabled_tier_and_unknown_character_get_nothing() -> void:
	var body := CharacterModel.create("kame")
	add_child_autofree(body)
	var other := CharacterModel.create("seydou")
	add_child_autofree(other)
	assert_null(other.tissues, "personnage sans tissu déclaré")
	assert_null(SecondaryMotion.attach(body.skeleton, body.model, "kame", false), "niveau sans tissus")
	assert_null(SecondaryMotion.attach(null, body.model, "kame"), "sans squelette")


func test_tiers_declare_tissues() -> void:
	var tiers := QualityTiers.load_default()
	assert_true(bool(tiers.settings("haut").get("tissus", false)), "haut (S24)")
	assert_true(bool(tiers.settings("moyen").get("tissus", false)), "moyen (S21, cible minimale)")
	assert_false(bool(tiers.settings("bas").get("tissus", true)), "bas : coupé")


var _hem: Vector3


func test_cloth_lags_behind_a_moving_body() -> void:
	var body := CharacterModel.create("alma")
	add_child_autofree(body)
	var skeleton := body.skeleton
	var bone := skeleton.find_bone("tissu_0_3")
	var hips := skeleton.find_bone(SecondaryMotion.HIPS)
	# Les ressorts n'agissent qu'entre deux mises à jour du squelette : on lit la pose à ce moment.
	skeleton.skeleton_updated.connect(func() -> void:
		var basis := skeleton.global_transform.basis
		_hem = basis * (skeleton.get_bone_global_pose(bone).origin - skeleton.get_bone_global_pose(hips).origin))
	for i in 10:
		await get_tree().process_frame
	var before := _hem
	for i in 8:
		body.global_position += Vector3(0, 0, 0.05)
		await get_tree().process_frame
	assert_lt(_hem.z, before.z - 0.005, "le bas de la robe traîne derrière le bassin qui avance (dans le monde)")
