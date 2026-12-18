extends DefenseWindow
## MovieWriter avance en temps simulé : recaler seulement le dessin, jamais press/resolve/judge.
var age := 0.0
var remaining := 0.0
var hidden_span := 0.0
var flash := 0.0
func _ready() -> void:
	super._ready()
	judged.connect(func(_r: Dictionary) -> void: flash=.26)
func open(anchors: Array[Vector2],seconds: float,hidden_s: float=0.0,ground: bool=false) -> void:
	age=0
	remaining=seconds
	hidden_span=hidden_s
	super.open(anchors,seconds,hidden_s,ground)
func retime(seconds: float) -> void:
	remaining=seconds
	super.retime(seconds)
func _process(delta: float) -> void:
	var now:=Time.get_ticks_usec()
	if _open:
		age+=delta
		remaining=maxf(0,remaining-delta)
		_opened_us=now-int(age*1000000)
		_impact_us=now+int(remaining*1000000)
		_ring_from_us=now+int(maxf(0,hidden_span-age)*1000000)
	elif flash>0:
		flash=maxf(0,flash-delta)
		_flash_until_us=now+int(flash*1000000)
	super._process(delta)
