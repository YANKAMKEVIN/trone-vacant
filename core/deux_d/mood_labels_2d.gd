class_name MoodLabels2D
extends RefCounted
## Étiquette d'humeur du cartouche de dialogue (« Résolu », « Méfiant »…, maquettes de Codex).
## Deux accords : masculin et féminin (`bustes.feminins` de portraits.json). Les textes passent par
## I18n.t pour l'anglais. Humeur neutre ou inconnue : pas d'étiquette.


static func label(mood: String, feminine: bool) -> String:
	match mood:
		"question":
			return I18n.t("Intriguée") if feminine else I18n.t("Intrigué")
		"doute":
			return I18n.t("Méfiante") if feminine else I18n.t("Méfiant")
		"vif":
			return I18n.t("Vive") if feminine else I18n.t("Vif")
		"joie":
			return I18n.t("Joyeuse") if feminine else I18n.t("Joyeux")
		"fierte":
			return I18n.t("Fière") if feminine else I18n.t("Fier")
		"tendresse":
			return I18n.t("Tendre")
		"colere":
			return I18n.t("Furieuse") if feminine else I18n.t("Furieux")
		"tristesse":
			return I18n.t("Triste")
		"peur":
			return I18n.t("Effrayée") if feminine else I18n.t("Effrayé")
		"surprise":
			return I18n.t("Surprise") if feminine else I18n.t("Surpris")
		"solennel":
			return I18n.t("Résolue") if feminine else I18n.t("Résolu")
	return ""


static func is_feminine(who: String, settings: Dictionary = PortraitData2D.data()) -> bool:
	return who in ((settings.get("bustes", {}) as Dictionary).get("feminins", []) as Array)
