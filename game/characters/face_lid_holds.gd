extends RefCounted
## Une prise qui finit avant une autre ne rouvre pas les paupières encore tenues.
var _stack: Array[Dictionary]=[]
var _base:=0.

func claim(owner: Object, current: float) -> float:
 current=read(current)
 var id:=owner.get_instance_id()
 for entry in _stack:
  if int(entry.id)==id:return float(entry.start)
 if _stack.is_empty():_base=current
 _stack.append({"id":id,"ref":weakref(owner),"value":current,"start":current})
 return current

func hold(value: float, owner: Object, current: float) -> float:
 current=read(current)
 var id:=owner.get_instance_id()
 for entry in _stack:
  if int(entry.id)==id:entry.value=clampf(value,0.,1.);break
 return _value(current,false)

func release(owner: Object, current: float) -> float:
 current=read(current)
 var removed:=false
 for i in range(_stack.size()-1,-1,-1):
  if int(_stack[i].id)==owner.get_instance_id():
   _stack.remove_at(i)
   removed=true
 return _value(current,removed)

func read(current: float) -> float:
 var removed:=false
 for i in range(_stack.size()-1,-1,-1):
  if (_stack[i].ref as WeakRef).get_ref()==null:
   _stack.remove_at(i)
   removed=true
 return _value(current,removed)

func _value(current: float, changed: bool) -> float:
 if not _stack.is_empty():return float(_stack.back().value)
 return _base if changed else current
