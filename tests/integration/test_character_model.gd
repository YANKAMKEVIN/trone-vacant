extends GutTest
## Personnages en 3D (`data/personnages/modeles.json`) : chaque modèle déclaré se charge, a la
## taille voulue et joue ses animations ; un personnage sans modèle ne donne pas de faux corps.


func _ids() -> Array[String]:
	var ids: Array[String] = []
	for key: String in DataFile.load_dict(CharacterModel.PATH):
		if not key.begins_with("_"):
			ids.append(key)
	return ids


func test_unknown_character_has_no_body() -> void:
	assert_null(CharacterModel.create("personne_inconnue"))
	assert_false(CharacterModel.has_model("personne_inconnue"))


func test_every_declared_model_loads_and_idles() -> void:
	for id in _ids():
		assert_true(CharacterModel.has_model(id), id + " : modèle présent")
		var body := CharacterModel.create(id)
		add_child_autofree(body)
		assert_not_null(body.player, id + " : AnimationPlayer")
		assert_not_null(body.skeleton, id + " : squelette")
		assert_true(body.player.is_playing(), id + " : joue le repos")
		assert_eq(body.player.current_animation, String(body.entry.clips.idle), id)


func test_every_model_has_its_height() -> void:
	for id in _ids():
		var body := CharacterModel.create(id)
		add_child_autofree(body)
		var top := 0.0
		for mesh: MeshInstance3D in body.model.find_children("*", "MeshInstance3D", true, false):
			if mesh.get_parent().get_parent() is BoneAttachment3D or mesh.get_parent() is BoneAttachment3D:
				continue  # une coiffe ou un panier ne compte pas dans la taille
			var box := mesh.global_transform * mesh.get_aabb()
			top = maxf(top, box.end.y)
		assert_almost_eq(top, body.height(), body.height() * 0.06, id + " : taille")


func test_every_declared_clip_plays() -> void:
	for id in _ids():
		var body := CharacterModel.create(id)
		add_child_autofree(body)
		for usage: String in body.entry.clips:
			assert_eq(body.play(usage), String(body.entry.clips[usage]), id + " : " + usage)
		assert_eq(body.play("usage_inconnu"), String(body.entry.clips.idle), "repli sur le repos")


func test_battle_figure_uses_the_model_when_there_is_one() -> void:
	var with_model := BattleStage.make_figure(
		Combatant.from_profile("alma", {"figure": "alma", "taille": 1.3}, Combatant.ALLY, 0), {"figure": "alma", "taille": 1.3})
	add_child_autofree(with_model)
	assert_eq(with_model.find_children("*", "CharacterModel", true, false).size(), 1, "Alma modelée")
	var neutral := BattleStage.make_figure(
		Combatant.from_profile("x", {}, Combatant.ENEMY, 0), {"figure": "inconnu", "taille": 1.7})
	add_child_autofree(neutral)
	assert_eq(neutral.find_children("*", "MeshInstance3D", true, false).size(), 1, "volume neutre")


func test_beast_strikes_once_then_rests() -> void:
	for id in ["loup_gris", "leopard_brumes"]:
		var body := CharacterModel.create(id)
		add_child_autofree(body)
		assert_eq(body.play_once("attack"), "attaque", id)
		assert_eq(body.player.get_animation("attaque").loop_mode, Animation.LOOP_NONE, id + " : une fois")
		var queue := body.player.get_queue()
		assert_eq(queue.size(), 1, id + " : une suite")
		assert_eq(String(queue[0]) if not queue.is_empty() else "", "repos", id + " : puis le repos")
	var human := CharacterModel.create("sekou")
	add_child_autofree(human)
	assert_eq(human.play_once("attack"), "", "sans clip d'attaque, rien ne change")
	assert_true(human.player.is_playing(), "le repos continue")


func test_every_battle_figure_has_its_model() -> void:
	var fighters := DataFile.load_dict("res://data/battle/combattants.json")
	for key: String in fighters:
		var profile: Variant = fighters[key]
		if not profile is Dictionary or not (profile as Dictionary).has("figure"):
			continue
		var figure := String(profile.figure)
		if figure != "kame":
			assert_true(CharacterModel.has_model(figure) or SwarmBody.has(figure), key + " : modèle " + figure)
	for key in ["tidiane", "tidiane_eleve", "loup_gris", "leopard_brumes", "fatou"]:
		assert_true(String(fighters[key].get("portrait", "")).begins_with("res://"), key + " : portrait")


func test_beasts_of_the_bestiary_have_body_and_portrait() -> void:
	var fighters := DataFile.load_dict("res://data/battle/combattants.json")
	for key in ["hyene", "la_borgne", "lycaon_neiges", "singe_voleur", "chien_sauvage", "varan",
			"crocodile", "sanglier_noir", "chacal_orage", "belier_sauvage", "hippopotame"]:
		var figure := String(fighters[key].get("figure", ""))
		assert_eq(String(CharacterModel.entry_of(figure).get("squelette", "")), "quadrupede", key)
		assert_true(ResourceLoader.exists(String(fighters[key].get("portrait", ""))), key + " : portrait")


func test_larger_variant_scales_the_beast_body() -> void:
	var profile := {"figure": "crocodile", "taille": 1.0}
	var big := BattleStage.make_figure(Combatant.from_profile("g", profile, Combatant.ENEMY, 0), profile)
	add_child_autofree(big)
	var body := big.find_children("*", "CharacterModel", true, false)[0] as Node3D
	assert_almost_eq(body.scale.x, 2.0, 0.001, "le Grand Crocodile : deux fois le crocodile")
	assert_eq(CharacterModel.size_ratio("alma", 3.0), 1.0, "un humain garde sa taille")




## Centre, dans le repère du personnage, des sommets que l'os [param bone] porte le plus, après
## peau (pose animée × matrice de liaison, comme le GPU) : la vraie place du maillage affiché.
func _skinned_centre(body: CharacterModel, bone: String) -> Vector3:
	var mi := body.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	var sk := body.skeleton
	var skin := mi.skin
	var bind := -1
	for i in skin.get_bind_count():
		if String(skin.get_bind_name(i)) == bone:
			bind = i
	var bone_xf := sk.get_bone_global_pose(sk.find_bone(bone)) * skin.get_bind_pose(bind)
	var arrays := mi.mesh.surface_get_arrays(0)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
	var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
	var per := bones.size() / verts.size()
	var total := Vector3.ZERO
	var count := 0
	for i in verts.size():
		var best := 0
		for k in per:
			if weights[i * per + k] > weights[i * per + best]:
				best = k
		if bones[i * per + best] == bind:
			total += bone_xf * verts[i]
			count += 1
	return body.global_transform.affine_inverse() * (sk.global_transform * (total / maxi(count, 1)))


## Bugs du 11 et du 23 décembre : onze bêtes sur douze avaient leur squelette posé queue devant (elles
## regardaient juste, mais marchaient et bondissaient à reculons) et la douzième, bien posée, tournait le
## dos. Toutes sont refaites avec `--tete`, museau vers +z comme les humains de Mixamo, donc demi-tour.
func test_beasts_face_the_same_way() -> void:
	var models := DataFile.load_dict(CharacterModel.PATH)
	var reference := Vector3.ZERO
	for id: String in models:
		if not models[id] is Dictionary or String(models[id].get("squelette", "")) != "quadrupede":
			continue
		assert_eq(float(models[id].get("yaw_offset_deg", 0.0)), 180.0, id + " : demi-tour, comme un humain")
		var beast := CharacterModel.create(id)
		add_child_autofree(beast)
		beast.player.seek(0.1, true)
		var snout := _skinned_centre(beast, "bete_tete") - _skinned_centre(beast, "bete_bassin")
		snout = Vector3(snout.x, 0.0, snout.z).normalized()
		if reference == Vector3.ZERO:
			reference = snout
		assert_gt(snout.dot(reference), 0.8, id + " : la tête du même côté que les autres bêtes")



## Même bug, vu en jeu : l'attaque porte la gueule vers l'adversaire (−z), et le jarret suit la patte.
func test_beasts_leap_forward_and_keep_their_hocks() -> void:
	var models := DataFile.load_dict(CharacterModel.PATH)
	for id: String in models:
		if not models[id] is Dictionary or String(models[id].get("squelette", "")) != "quadrupede":
			continue
		var body := CharacterModel.create(id)
		add_child_autofree(body)
		body.player.play("attaque", 0.0)
		body.player.advance(0.0)
		var before := _bone_point(body, "bete_tete")
		assert_lt(before.z, _bone_point(body, "bete_queue2").z, id + " : la tête devant la queue")
		body.player.advance(0.62)
		assert_lt(_bone_point(body, "bete_tete").z, before.z - 0.1 * body.height(), id + " : bond en avant")


## Point de l'os [param bone] dans le repère du personnage (pose animée).
func _bone_point(body: CharacterModel, bone: String) -> Vector3:
	var pose := body.skeleton.get_bone_global_pose(body.skeleton.find_bone(bone))
	return body.global_transform.affine_inverse() * (body.skeleton.global_transform * pose.origin)


## Corps en chaîne (serpents, poissons : `tools/assets/chaine_rig.py`) : l'attaque porte la tête
## en avant (−z), et un objet (mannequin, poteau, treuil) n'a que son repos.
func test_chain_bodies_strike_forward() -> void:
	var models := DataFile.load_dict(CharacterModel.PATH)
	for id: String in models:
		if not models[id] is Dictionary or String(models[id].get("squelette", "")) != "chaine":
			continue
		var body := CharacterModel.create(id)
		add_child_autofree(body)
		var bones := body.skeleton.get_bone_count()
		if not (models[id].clips as Dictionary).has("attack"):
			assert_eq(bones, 1, id + " : un objet, un seul os")
			continue
		var head := "chaine_%d" % (bones - 1)
		body.player.play("attaque", 0.0)  # sans fondu depuis le repos
		body.player.advance(0.0)
		var before := _bone_point(body, head)
		body.player.advance(0.52)
		assert_lt(_bone_point(body, head).z, before.z - 0.01, id + " : la tête frappe en avant")


## Ailés (`ailes_rig.py`) : les deux ailes battent ensemble (bouts levés puis baissés) et
## l'attaque pique en avant (vers −z, l'avant du corps).
func test_winged_bodies_flap_and_dive() -> void:
	var models := DataFile.load_dict(CharacterModel.PATH)
	var seen := 0
	for id: String in models:
		if not models[id] is Dictionary or String(models[id].get("squelette", "")) != "ailes":
			continue
		seen += 1
		var body := CharacterModel.create(id)
		add_child_autofree(body)
		body.player.play("repos", 0.0)
		body.player.advance(0.23)  # ailes hautes (battement de 1,1 Hz)
		var up_g := _bone_point(body, "aile_g_2")
		var up_d := _bone_point(body, "aile_d_2")
		body.player.advance(0.45)  # ailes basses
		assert_gt(up_g.y, _bone_point(body, "aile_g_2").y + 0.02, id + " : l'aile gauche bat")
		assert_gt(up_d.y, _bone_point(body, "aile_d_2").y + 0.02, id + " : l'aile droite bat")
		assert_almost_eq(up_g.y, up_d.y, 0.05, id + " : les deux ailes ensemble")
		body.player.play("attaque", 0.0)
		body.player.advance(0.0)
		var before := _bone_point(body, "aile_racine")
		body.player.advance(0.5)
		assert_lt(_bone_point(body, "aile_racine").z, before.z - 0.05, id + " : le piqué part en avant")
	assert_gt(seen, 0, "au moins un ailé déclaré")


## Bonnet du berger étiré en pointe (23/12) : le rig avait accroché un bout de coiffe au bras.
func test_nothing_on_the_skull_hangs_from_an_arm() -> void:
	var models := DataFile.load_dict(CharacterModel.PATH)
	var seen := {}
	for id: String in models:
		if not models[id] is Dictionary or not str(models[id].get("squelette", "mixamo")) == "mixamo" or seen.has(models[id].get("model")):
			continue
		seen[models[id].model] = true
		var body := CharacterModel.create(id)
		add_child_autofree(body)
		var head := body.skeleton.get_bone_global_rest(DialoguePose.bone_of(body.skeleton, "Head")).origin
		for mesh: MeshInstance3D in body.model.find_children("*", "MeshInstance3D", true, false):
			if mesh.skin == null or not mesh.mesh is ArrayMesh:
				continue
			var arrays := mesh.mesh.surface_get_arrays(0)
			var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
			var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
			var per := bones.size() / maxi(1, points.size())
			var lost := 0
			for v in points.size():
				if points[v].y < head.y + 0.07 or Vector2(points[v].x - head.x, points[v].z - head.z).length() > 0.3:
					continue
				for k in per:
					if weights[v * per + k] > 0.3 and str(mesh.skin.get_bind_name(bones[v * per + k])).contains("Arm"):
						lost += 1
			assert_eq(lost, 0, id + " : points du crâne tenus par un bras")


func test_recent_companions_use_their_existing_body_instead_of_a_capsule() -> void:
	var fighters := BattleCatalog.shared().fighters
	for id in ["nene", "ekwalla", "pa_eboa", "tamo", "yande", "yande_eclaireuse"]:
		var profile: Dictionary = fighters[id]
		var figure := BattleFigure.pick(id, profile)
		assert_false(figure.is_empty(), id + " : son modèle existe déjà dans le jeu")
		var combatant := Combatant.from_profile(id, profile, Combatant.ALLY, 0)
		var body := BattleStage.make_figure(combatant, profile)
		add_child_autofree(body)
		assert_eq(body.find_children("*", "CharacterModel", true, false).size(), 1,
			id + " doit montrer son vrai corps, pas un volume neutre")
