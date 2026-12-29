extends RefCounted
## Opt-in de réalisation : fondre les humeurs entre repères sans changer les autres prises.
static func apply(face: FaceLife, sample: Dictionary) -> void:
 if sample.has("transition_expression"):
  face.feel_between(str(sample.humeur_precedente),float(sample.expression_precedente),str(sample.humeur),float(sample.expression),float(sample.transition_expression))
 else:face.feel(str(sample.get("humeur","")),float(sample.get("expression",.75)))
