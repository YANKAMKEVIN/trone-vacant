extends RefCounted
## Décoration locale de la vraie coque ; aucun second bateau ni collision ajoutée.
static func ensure(boat:Node3D,spec:Dictionary)->void:
 if not spec.has("habillage") or boat.has_node("HabillageInterpretation"):return
 var holder:=Node3D.new();holder.name="HabillageInterpretation";boat.add_child(holder)
 for item:Dictionary in spec.habillage:
  var packed:=load(str(item.modele)) as PackedScene
  if packed==null:continue
  var model:=packed.instantiate() as Node3D
  holder.add_child(model)
  var p:Array=item.get("position",[0,0,0]);var r:Array=item.get("rotation_deg",[0,0,0])
  model.position=Vector3(p[0],p[1],p[2]);model.rotation_degrees=Vector3(r[0],r[1],r[2])
  model.scale=Vector3.ONE*float(item.get("echelle",1.))
