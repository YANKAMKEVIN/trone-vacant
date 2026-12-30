extends RefCounted
## Base du geste interprété : le repos peut être tenu sans arrêter l'arbre de locomotion.

static func update(take: ScenePerformance, sample: Dictionary, walking: bool, at: float) -> void:
	var model: KameModel = take.hero.model
	var delta:=maxf(0.0,at-float(take.hero.time));var before:=model.phase
	model.animate(float(sample.vitesse) if walking else 0.0, 0.0, delta)
	if walking and bool(take.spec.get("allures_inversees",{}).get(take.place.player.hero,false)):
		model.phase=model.loco.advance_phase(before,float(sample.vitesse),-delta)
		for gait:String in ["walk","run"]:model.tree.set("parameters/seek_"+gait+"/seek_request",model.loco.clip_time(gait,model.phase))
	if model.life != null: model.life.external = 0.0
	var fixed: Dictionary = take.spec.get("repos_fixe", {})
	var held := not walking and fixed.has(take.place.player.hero)
	model.tree.set("parameters/idle_rate/scale", 0.0 if held else 1.0)
	if held:
		model.tree.set("parameters/seek_idle/seek_request", float(fixed[take.place.player.hero]))
