extends SkeletonModifier3D
## Lecture dans le repère réellement déformé, après la posture et l'animation.
var face: FaceLife
var clock := 0.0
var samples := 0
var maximum_error := 0.0
var maximum_goal := 0.0

func _process_modification_with_delta(delta: float) -> void:
 clock+=delta
 if clock<.8 or not face._near or not face.target.is_finite():return
 var goal:=FaceLife.gaze_to(face.head_space()*face.target-Vector3(0,.07,0))+face._dart
 samples+=1
 maximum_error=maxf(maximum_error,face.gaze.distance_to(goal))
 maximum_goal=maxf(maximum_goal,goal.length())
