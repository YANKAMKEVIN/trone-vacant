class_name ClimateMovement
extends RefCounted
## Le milieu change le déplacement (« Climats et milieux » v1) : vitesse, droit de courir, et la
## distance à laquelle le guet des ennemis voit le héros (6 m d'ordinaire). Les plafonds d'une
## zone s'appliquent d'abord (le plus court l'emporte), puis les multiplicateurs (zones, météo).


## { vitesse, course, guet } pour le héros dans [param zones], sous [param weather].
## [param running] : il court. [param base_guet] : distance de guet ordinaire du lieu.
static func compute(catalog: ClimateCatalog, zones: Array[String], weather: Array[String],
		running: bool, base_guet: float) -> Dictionary:
	var speed := 1.0
	var can_run := true
	var guet := base_guet
	var mult := 1.0
	for id in zones:
		var z: Dictionary = catalog.zones.get(id, {})
		speed *= float(z.get("vitesse", 1.0))
		if z.has("course") and not bool(z["course"]):
			var cond := String(z.get("si_meteo", ""))
			if cond.is_empty() or cond in weather:
				can_run = false
		if z.has("guet"):
			guet = minf(guet, float(z["guet"]))
		if not running and z.has("guet_marche"):
			guet = minf(guet, float(z["guet_marche"]))
		if running and z.has("guet_course"):
			guet = maxf(guet, float(z["guet_course"]))
		mult *= float(z.get("guet_mult", 1.0))
	for w in weather:
		mult *= float((catalog.weather.get(w, {}) as Dictionary).get("guet_mult", 1.0))
	return {"vitesse": speed, "course": can_run, "guet": guet * mult}
