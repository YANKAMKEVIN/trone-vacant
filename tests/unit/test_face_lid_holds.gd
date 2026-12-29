extends GutTest
const Holds := preload("res://game/characters/face_lid_holds.gd")

func test_releasing_the_older_take_keeps_the_newer_eyes_closed() -> void:
 var h:=Holds.new()
 var a:=RefCounted.new()
 var b:=RefCounted.new()
 assert_eq(h.claim(a,.35),.35)
 assert_eq(h.hold(.2,a,.35),.2)
 assert_eq(h.claim(b,.2),.2)
 assert_eq(h.hold(1.,b,.2),1.)
 assert_eq(h.release(a,1.),1.)
 assert_eq(h.release(b,1.),.35,"valeur originale, pas le 0,2 de la prise intermédiaire")

func test_releasing_the_newer_take_returns_to_the_live_older_value() -> void:
 var h:=Holds.new()
 var a:=RefCounted.new()
 var b:=RefCounted.new()
 h.claim(a,0.)
 h.hold(.2,a,0.)
 h.claim(b,.2)
 h.hold(1.,b,.2)
 assert_eq(h.hold(.6,a,1.),1.,"une prise inférieure ne remplace pas celle au premier plan")
 assert_eq(h.release(b,1.),.6)
 assert_eq(h.release(a,.6),0.)

func test_duplicate_claim_and_unknown_release_do_not_change_a_reused_face() -> void:
 var h:=Holds.new()
 var a:=RefCounted.new()
 var b:=RefCounted.new()
 h.claim(a,.1)
 h.hold(.7,a,.1)
 assert_eq(h.claim(a,.7),.1)
 assert_eq(h.release(a,.7),.1)
 assert_eq(h.release(b,.85),.85)

func test_a_destroyed_owner_cannot_leave_eyes_locked() -> void:
 var h:=Holds.new()
 var owner:=Node.new()
 h.claim(owner,.25)
 h.hold(1.,owner,.25)
 owner.free()
 assert_eq(h.read(1.),.25)
 assert_eq(h.read(.4),.4,"plus de verrou, les autres systèmes reprennent la main")
